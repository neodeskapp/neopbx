/**
 * The NeoPBX desktop app's main process (docs/apps.md). It shows the
 * configured server's web caller (/phone) in a window and adds what a
 * browser tab cannot: a tray icon with the phone's state, one instance,
 * tel: and callto: links, a shortcut that calls the selected number,
 * starting at sign-in, and an incoming call window on top of everything.
 *
 * Security follows Electron's checklist: sandboxed renderers with context
 * isolation and no Node.js, the app's own pages from its own scheme with a
 * strict CSP, navigation and new windows held to the server's origin,
 * permissions only for the server's origin (the microphone for audio, no
 * camera), and no code but the server's own web app.
 */

import {
	app,
	BrowserWindow,
	clipboard,
	globalShortcut,
	ipcMain,
	Menu,
	nativeImage,
	Notification,
	protocol,
	safeStorage,
	screen,
	session,
	shell,
	Tray,
	type IpcMainEvent,
	type IpcMainInvokeEvent,
	type Session,
	type WebContents
} from 'electron';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import table from 'neopbx:strings';
import { autostartEntry, autostartFile } from './autostart.ts';
import {
	CHANNEL,
	deviceNameHint,
	readCallAction,
	readState,
	type DesktopState,
	type DialRequest
} from './bridge.ts';
import { callPageUrl, Config, readCallPage, type Settings } from './config.ts';
import { readHotkey } from './hotkey.ts';
import { isMiniRequest, MINI_FRAME, miniBounds } from './mini.ts';
import { linkInArgs, numberInText, numberOfLink } from './numbers.ts';
import {
	allowPermission,
	APP_SCHEME,
	checkPermission,
	decideNavigation,
	externalUrl,
	isAppPage,
	SSO_WINDOW_MS,
	startsSignIn
} from './policy.ts';
import { checkServer, serverOrigin } from './server.ts';
import { pickLanguage, RTL, translator, type T } from './strings.ts';
import { TRAY_STATUS_KEY, trayStatus } from './tray-model.ts';
import { NoUpdater, type Updater } from './updater.ts';

const argv = process.argv;
const arg = (name: string) => argv.find((a) => a.startsWith(`--${name}=`))?.slice(name.length + 3);

// --profile=DIR keeps the app's data in DIR (several profiles, the tests)
const profile = arg('profile');
if (profile) app.setPath('userData', path.resolve(profile));

protocol.registerSchemesAsPrivileged([{ scheme: APP_SCHEME, privileges: { standard: true, secure: true } }]);
app.enableSandbox();

const PAGES = path.join(__dirname, 'pages');
const CSP =
	"default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self'; connect-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'";
const TYPES: Record<string, string> = {
	html: 'text/html; charset=utf-8',
	js: 'text/javascript',
	css: 'text/css',
	png: 'image/png'
};

let config: Config;
let settings: Settings;
let t: T = translator(table, 'en');
let lang = 'en';
let main: BrowserWindow | null = null;
let mainLoaded = false;
let pendingDial: DialRequest[] = [];
let setup: BrowserWindow | null = null;
let incoming: BrowserWindow | null = null;
let tray: Tray | null = null;
let phone: DesktopState | null = null;
/** The calls whose page was opened, so each opens once */
const pageOpened = new Set<string>();
let ssoUntil = 0;
let quitting = false;
let lastChecked = '';
let serverSession: Session;
// Updates wait for signed releases (updater.ts)
const updater: Updater = new NoUpdater();
void updater;

/** The repository's version the build wrote; the packaged app's own version otherwise */
function version(): string {
	try {
		const v = (
			JSON.parse(fs.readFileSync(path.join(__dirname, 'version.json'), 'utf8')) as { version?: unknown }
		).version;
		if (typeof v === 'string' && v) return v;
	} catch {
		/* no build file */
	}
	return app.getVersion();
}

const appUrl = (page: string, query = '') => `${APP_SCHEME}://pages/${page}.html${query}`;
const icon = (size: 16 | 32 | 64) => nativeImage.createFromPath(path.join(PAGES, `app-icon-${size}.png`));

/** The app's own pages and their files, from the build's pages folder only. */
function serveAppPages(): void {
	protocol.handle(APP_SCHEME, (req) => {
		const u = new URL(req.url);
		const name = u.pathname.replace(/^\/+/, '');
		const ext = name.split('.').pop() ?? '';
		if (u.host !== 'pages' || !/^[a-z0-9-]+\.(html|js|css|png)$/.test(name))
			return new Response('Not found', { status: 404 });
		try {
			const body = fs.readFileSync(path.join(PAGES, name));
			return new Response(body, { headers: { 'Content-Type': TYPES[ext]!, 'Content-Security-Policy': CSP } });
		} catch {
			return new Response('Not found', { status: 404 });
		}
	});
}

/** The windows' rules: no webviews, no new windows, navigation held to the server (policy.ts). */
function hardenContents(contents: WebContents): void {
	contents.on('will-attach-webview', (e) => e.preventDefault());
	contents.setWindowOpenHandler(({ url, frameName }) => {
		// The web caller's mini window: a blank window of the page's own origin it draws the call into
		if (isMiniRequest(url, frameName, contents === main?.webContents)) {
			const b = miniBounds(
				settings.mini,
				screen.getAllDisplays().map((d) => d.workArea),
				screen.getPrimaryDisplay().workArea,
				RTL.has(lang)
			);
			return {
				action: 'allow',
				overrideBrowserWindowOptions: {
					...b,
					title: 'NeoPBX',
					icon: icon(64),
					alwaysOnTop: true,
					resizable: false,
					minimizable: false,
					maximizable: false,
					fullscreenable: false,
					skipTaskbar: true,
					autoHideMenuBar: true,
					webPreferences: {
						sandbox: true,
						contextIsolation: true,
						nodeIntegration: false,
						webSecurity: true,
						backgroundThrottling: false
					}
				}
			};
		}
		if (externalUrl(url)) void shell.openExternal(url);
		return { action: 'deny' };
	});
	const guard = (e: { preventDefault(): void }, url: string) => {
		const server = settings.server || null;
		const now = Date.now();
		if (startsSignIn(url, server)) ssoUntil = now + SSO_WINDOW_MS;
		const d = decideNavigation(url, server, ssoUntil, now);
		if (d === 'allow') {
			// Back on the server's pages: the sign-in is over
			if (
				server &&
				url.startsWith(server) &&
				!startsSignIn(url, server) &&
				!url.startsWith(`${server}/api/auth/oidc/`)
			)
				ssoUntil = 0;
			return;
		}
		e.preventDefault();
		if (d === 'external') void shell.openExternal(url);
	};
	contents.on('will-navigate', guard);
	contents.on('will-redirect', guard);
}

/** Permissions: only for the server's origin, only what a phone needs (policy.ts). */
function guardSessions(): void {
	serverSession = session.fromPartition('persist:neopbx');
	serverSession.setPermissionRequestHandler((_wc, permission, callback, details) => {
		const media = 'mediaTypes' in details ? (details.mediaTypes ?? []) : [];
		callback(allowPermission(permission, details.requestingUrl, settings.server || null, media));
	});
	serverSession.setPermissionCheckHandler((_wc, permission, origin, details) =>
		checkPermission(
			permission,
			origin,
			settings.server || null,
			(details as { mediaType?: string }).mediaType
		)
	);
	serverSession.setDevicePermissionHandler(() => false);
	serverSession.setDisplayMediaRequestHandler((_req, callback) => callback({}));
	// The app's own pages ask for nothing
	session.defaultSession.setPermissionRequestHandler((_wc, _p, callback) => callback(false));
	session.defaultSession.setPermissionCheckHandler(() => false);
}

function pageWindow(opts: Electron.BrowserWindowConstructorOptions): BrowserWindow {
	return new BrowserWindow({
		icon: icon(64),
		autoHideMenuBar: true,
		...opts,
		webPreferences: {
			preload: path.join(__dirname, 'pages-preload.cjs'),
			contextIsolation: true,
			sandbox: true,
			nodeIntegration: false,
			webSecurity: true,
			allowRunningInsecureContent: false,
			experimentalFeatures: false,
			webviewTag: false,
			navigateOnDragDrop: false,
			spellcheck: false
		}
	});
}

/** The first start, the settings, or the page that says the server does not answer. */
function openSetup(mode: 'first' | 'settings' | 'offline', address = ''): void {
	const query = `?mode=${mode}${address ? `&address=${encodeURIComponent(address)}` : ''}`;
	if (setup && !setup.isDestroyed()) {
		void setup.loadURL(appUrl('setup', query));
		setup.show();
		setup.focus();
		return;
	}
	setup = pageWindow({
		width: 520,
		height: 680,
		minWidth: 360,
		minHeight: 480,
		title: 'NeoPBX',
		show: false
	});
	setup.once('ready-to-show', () => setup?.show());
	setup.on('closed', () => {
		setup = null;
		if (!settings.server && !quitting) app.quit();
	});
	void setup.loadURL(appUrl('setup', query));
}

function openMain(show: boolean): void {
	main?.destroy();
	mainLoaded = false;
	const server = settings.server;
	main = new BrowserWindow({
		width: 420,
		height: 760,
		minWidth: 360,
		minHeight: 560,
		title: 'NeoPBX',
		icon: icon(64),
		show,
		autoHideMenuBar: true,
		webPreferences: {
			partition: 'persist:neopbx',
			preload: path.join(__dirname, 'preload.cjs'),
			// The computer's name names the app's device on the server
			// ("Desktop app on clara-laptop", docs/own-devices.md).
			additionalArguments: [
				`--neopbx-server=${server}`,
				`--neopbx-device-name=${deviceNameHint(os.hostname())}`
			],
			contextIsolation: true,
			sandbox: true,
			nodeIntegration: false,
			webSecurity: true,
			allowRunningInsecureContent: false,
			experimentalFeatures: false,
			webviewTag: false,
			navigateOnDragDrop: false,
			spellcheck: false,
			backgroundThrottling: false
		}
	});
	main.on('close', (e) => {
		// Closing the window keeps the phone in the tray, so calls still ring
		if (!quitting) {
			e.preventDefault();
			main?.hide();
		}
	});
	main.webContents.on('did-create-window', (win, details) => {
		if (details.frameName !== MINI_FRAME) return;
		hardenContents(win.webContents);
		win.setAlwaysOnTop(true, 'floating');
		win.setVisibleOnAllWorkspaces(true);
		// Remember where the person moved it, once the move is over
		let timer: ReturnType<typeof setTimeout> | undefined;
		win.on('move', () => {
			clearTimeout(timer);
			timer = setTimeout(() => {
				if (win.isDestroyed()) return;
				const [x, y] = win.getPosition();
				if (x === undefined || y === undefined) return;
				settings = { ...settings, mini: { x, y } };
				config.save(settings);
			}, 300);
		});
	});
	main.on('focus', updateIncoming);
	main.on('blur', updateIncoming);
	main.on('hide', updateIncoming);
	main.webContents.on('did-finish-load', () => {
		mainLoaded = true;
		for (const r of pendingDial.splice(0)) main?.webContents.send(CHANNEL.dial, r);
	});
	main.webContents.on('did-fail-load', (_e, code, _desc, _url, isMainFrame) => {
		// -3 is a load the page itself stopped
		if (isMainFrame && code !== -3) {
			main?.hide();
			openSetup('offline');
		}
	});
	void main.loadURL(`${server}/phone`);
}

function showMain(): void {
	if (!main) return;
	if (main.isMinimized()) main.restore();
	main.show();
	main.focus();
}

function dial(number: string, call: boolean): void {
	if (!main) return;
	showMain();
	const r: DialRequest = { number, call };
	if (mainLoaded) main.webContents.send(CHANNEL.dial, r);
	else pendingDial = [...pendingDial.slice(-2), r];
}

function handleLink(link: string): void {
	const n = numberOfLink(link);
	if (n && settings.server) dial(n, false);
}

async function onHotkey(): Promise<void> {
	// Linux has the selection itself; Windows and macOS have the clipboard
	const selected = process.platform === 'linux' ? await clipboard.selection.readText().catch(() => '') : '';
	const text = selected || (await clipboard.readText().catch(() => ''));
	const n = numberInText(text);
	if (n) dial(n, true);
	else new Notification({ title: 'NeoPBX', body: t('desktop.hotkey_no_number') }).show();
}

/** Registers the shortcut; answers whether the system gave it. */
function applyHotkey(hotkey: string): boolean {
	globalShortcut.unregisterAll();
	if (!hotkey) return true;
	try {
		return globalShortcut.register(hotkey, () => void onHotkey());
	} catch {
		return false;
	}
}

function applyProtocols(on: boolean): void {
	// A development run would register the Electron binary: only the installed app
	if (!app.isPackaged) return;
	for (const scheme of ['tel', 'callto']) {
		if (on) app.setAsDefaultProtocolClient(scheme);
		else app.removeAsDefaultProtocolClient(scheme);
	}
}

function applyLaunchAtLogin(on: boolean): void {
	if (!app.isPackaged) return;
	if (process.platform === 'linux') {
		const file = autostartFile(process.env, os.homedir());
		if (on) {
			fs.mkdirSync(path.dirname(file), { recursive: true });
			fs.writeFileSync(file, autostartEntry(process.env.APPIMAGE ?? process.execPath));
		} else fs.rmSync(file, { force: true });
	} else app.setLoginItemSettings({ openAtLogin: on, args: ['--hidden'] });
}

function updateTray(): void {
	if (!tray) return;
	const status = t(TRAY_STATUS_KEY[trayStatus(phone)]);
	tray.setToolTip(`NeoPBX: ${status}`);
	tray.setContextMenu(
		Menu.buildFromTemplate([
			{ label: status, enabled: false },
			{ type: 'separator' },
			{ label: t('desktop.tray_show'), click: showMain, enabled: !!main },
			{ label: t('desktop.tray_settings'), click: () => openSetup('settings') },
			{ type: 'separator' },
			{ label: t('desktop.tray_quit'), click: () => app.quit() }
		])
	);
}

/** The incoming call window: on top while a call rings and the main window is not in front. */
function updateIncoming(): void {
	const ringing = phone?.ringing ?? [];
	const mainInFront = !!main && main.isVisible() && main.isFocused();
	if (!ringing.length || mainInFront) {
		incoming?.hide();
		return;
	}
	if (!incoming || incoming.isDestroyed()) {
		const area = screen.getPrimaryDisplay().workArea;
		const width = 380;
		const height = 132;
		incoming = pageWindow({
			width,
			height,
			x: area.x + area.width - width - 16,
			y: area.y + area.height - height - 16,
			frame: false,
			resizable: false,
			minimizable: false,
			maximizable: false,
			fullscreenable: false,
			skipTaskbar: true,
			alwaysOnTop: true,
			show: false,
			title: t('desktop.incoming_title')
		});
		incoming.setAlwaysOnTop(true, 'floating');
		incoming.setVisibleOnAllWorkspaces(true);
		incoming.webContents.once('did-finish-load', () => {
			incoming?.webContents.send(CHANNEL.incomingShow, phone?.ringing ?? []);
			incoming?.showInactive();
		});
		void incoming.loadURL(appUrl('incoming'));
		return;
	}
	incoming.webContents.send(CHANNEL.incomingShow, ringing);
	incoming.showInactive();
}

/** Opens the configured page (a CRM, a ticket system) once for each call that starts ringing. */
function openCallPages(s: DesktopState): void {
	const ringing = new Set(s.ringing.map((r) => r.call_id));
	for (const id of [...pageOpened]) if (!ringing.has(id)) pageOpened.delete(id);
	if (!settings.callPage) return;
	for (const r of s.ringing) {
		if (pageOpened.has(r.call_id) || !r.number) continue;
		pageOpened.add(r.call_id);
		void shell.openExternal(callPageUrl(settings.callPage, r.number));
	}
}

/** Whether an IPC message comes from one of the app's own pages. */
const fromAppPage = (e: IpcMainInvokeEvent | IpcMainEvent) => isAppPage(e.senderFrame?.url ?? '');

function handleIpc(): void {
	const only =
		<A extends unknown[], R>(fn: (...a: A) => R) =>
		(e: IpcMainInvokeEvent, ...a: A): R => {
			if (!fromAppPage(e)) throw new Error('not an app page');
			return fn(...a);
		};
	ipcMain.handle(
		'neopbx:texts',
		only(() => ({ lang, dir: RTL.has(lang) ? 'rtl' : 'ltr', texts: { ...table.en, ...table[lang] } }))
	);
	ipcMain.handle(
		'neopbx:check',
		only(async (address: unknown) => {
			const r = await checkServer(String(address), (u, init) => serverSession.fetch(String(u), init));
			lastChecked = r.ok ? r.origin : '';
			return r;
		})
	);
	ipcMain.handle(
		'neopbx:connect',
		only((origin: unknown) => {
			if (typeof origin !== 'string' || origin !== lastChecked) return { ok: false };
			settings = { ...settings, server: origin };
			config.save(settings);
			applyProtocols(settings.protocols);
			openMain(true);
			setup?.destroy();
			updateTray();
			return { ok: true };
		})
	);
	ipcMain.handle(
		'neopbx:settings',
		only(() => ({
			server: settings.server,
			launchAtLogin: settings.launchAtLogin,
			protocols: settings.protocols,
			hotkey: settings.hotkey,
			callPage: settings.callPage,
			selection: process.platform === 'linux',
			version: version()
		}))
	);
	ipcMain.handle(
		'neopbx:save-settings',
		only((v: unknown) => {
			if (typeof v !== 'object' || v === null) return { ok: false, error: 'invalid' };
			const next = { ...settings };
			const o = v as Record<string, unknown>;
			if ('launchAtLogin' in o) {
				if (typeof o.launchAtLogin !== 'boolean') return { ok: false, error: 'invalid' };
				next.launchAtLogin = o.launchAtLogin;
				applyLaunchAtLogin(o.launchAtLogin);
			}
			if ('protocols' in o) {
				if (typeof o.protocols !== 'boolean') return { ok: false, error: 'invalid' };
				next.protocols = o.protocols;
				applyProtocols(o.protocols);
			}
			if ('hotkey' in o) {
				const raw = typeof o.hotkey === 'string' ? o.hotkey.trim() : null;
				const hotkey = raw === '' ? '' : raw === null ? null : readHotkey(raw);
				if (hotkey === null) return { ok: false, error: 'hotkey_invalid' };
				if (!applyHotkey(hotkey)) {
					applyHotkey(settings.hotkey);
					return { ok: false, error: 'hotkey_taken' };
				}
				next.hotkey = hotkey;
			}
			if ('callPage' in o) {
				const page = typeof o.callPage === 'string' ? readCallPage(o.callPage) : null;
				if (page === null) return { ok: false, error: 'call_page_invalid' };
				next.callPage = page;
			}
			settings = next;
			config.save(settings);
			return { ok: true, hotkey: settings.hotkey, callPage: settings.callPage };
		})
	);
	ipcMain.on(CHANNEL.state, (e, v: unknown) => {
		// Only the web caller of the configured server reports the phone's state
		if (!main || e.sender !== main.webContents) return;
		const origin = (() => {
			try {
				return new URL(e.senderFrame?.url ?? '').origin;
			} catch {
				return '';
			}
		})();
		if (origin !== settings.server) return;
		const s = readState(v);
		if (!s) return;
		phone = s;
		openCallPages(s);
		updateTray();
		updateIncoming();
	});
	ipcMain.on(CHANNEL.incomingAction, (e, v: unknown) => {
		if (!incoming || e.sender !== incoming.webContents) return;
		const a = readCallAction(v);
		if (!a || !phone?.ringing.some((r) => r.call_id === a.call_id)) return;
		main?.webContents.send(CHANNEL.callAction, a);
		incoming.hide();
		if (a.action === 'answer') showMain();
	});
}

function start(): void {
	app.on('second-instance', (_e, args) => {
		const link = linkInArgs(args);
		if (link) handleLink(link);
		else if (main) showMain();
		else setup?.focus();
	});
	// macOS hands links over with open-url
	app.on('open-url', (e, url) => {
		e.preventDefault();
		handleLink(url);
	});
	app.on('web-contents-created', (_e, contents) => hardenContents(contents));
	app.on('before-quit', () => {
		quitting = true;
	});
	app.on('will-quit', () => globalShortcut.unregisterAll());
	// The phone lives in the tray: closing the last window does not quit
	app.on('window-all-closed', () => undefined);
	app.on('activate', () => (main ? showMain() : openSetup(settings.server ? 'settings' : 'first')));

	void app.whenReady().then(() => {
		app.setAppUserModelId('org.neopbx.desktop');
		lang = pickLanguage(table, app.getPreferredSystemLanguages());
		t = translator(table, lang);
		config = new Config(app.getPath('userData'), safeStorage);
		settings = config.load();
		serveAppPages();
		guardSessions();
		handleIpc();
		if (process.platform === 'darwin')
			Menu.setApplicationMenu(
				Menu.buildFromTemplate([{ role: 'appMenu' }, { role: 'editMenu' }, { role: 'windowMenu' }])
			);
		else Menu.setApplicationMenu(null);
		tray = new Tray(icon(process.platform === 'win32' ? 16 : 32));
		tray.on('click', () => (main ? showMain() : openSetup('first')));
		updateTray();
		applyHotkey(settings.hotkey);
		const preset = serverOrigin(arg('server') ?? '');
		if (!settings.server) openSetup('first', preset ?? '');
		else {
			applyProtocols(settings.protocols);
			openMain(!argv.includes('--hidden'));
		}
		const link = linkInArgs(argv);
		if (link) handleLink(link);
	});
}

if (!app.requestSingleInstanceLock()) app.quit();
else start();
