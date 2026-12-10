/**
 * Print to fax (docs/desktop-fax.md): runs the printer "NeoPBX Fax" while it
 * is on, puts it into the system and takes it out again, turns each
 * printout into fax pages, shows the fax window and sends the fax through
 * the phone system the person picks, then follows the fax to its end and
 * says how it went in a notification.
 *
 * The printer is there while the setting is on (on by default), the
 * administrator's policy allows it, and at least one phone system has a
 * signed-in person who may send faxes. When every system says the person is
 * signed out or has no fax box, the printer goes; a system that cannot be
 * reached changes nothing.
 */

import { BrowserWindow, ipcMain, nativeImage, Notification, type IpcMainInvokeEvent } from 'electron';
import crypto from 'node:crypto';
import os from 'node:os';
import path from 'node:path';
import { Worker } from 'node:worker_threads';
import type { T } from '../strings.ts';
import { FaxApiError, FaxClient, faxDone, type Fetch, type SentFax } from './fax-client.ts';
import type { ConvertAnswer, ConvertRequest } from './fax-convert.ts';
import { checkFaxNumber, NUMBER_ERROR_KEY } from './fax-numbers.ts';
import { writeTiff, type FaxPage } from './fax-page.ts';
import { FaxQueue, type Printout } from './fax-queue.ts';
import { FaxStore, randomPort, type FaxPrinterFile } from './fax-store.ts';
import { readSendRequest, type FaxPrinterStatus, type FaxSendResult, type FaxSystemView, type FaxWindowView } from './fax-view.ts';

export type { FaxPrinterStatus };
import { FaxPrinter, type MediaName, type ReceivedJob } from './ipp-printer.ts';
import { FaxPrinterServer } from './ipp-server.ts';
import { RASTER_LIMITS } from './raster.ts';
import { PRINTER_NAME, setupFor, windowsSid, type PrinterRegistration, type PrinterSetup, type SetupResult } from './printer-setup.ts';

export const FAX_CHANNEL = {
	show: 'neopbx:fax-show',
	send: 'neopbx:fax-send',
	cancel: 'neopbx:fax-cancel',
	join: 'neopbx:fax-join',
	signIn: 'neopbx:fax-sign-in',
	contacts: 'neopbx:fax-contacts',
	system: 'neopbx:fax-system',
	view: 'neopbx:fax-view'
} as const;

export interface FaxSystem {
	id: string;
	name: string;
	origin: string;
}

export interface FaxDeps {
	dataDir: string;
	tr: () => T;
	systems: () => FaxSystem[];
	/** The system's session fetch, null when the system has no window */
	fetchFor: (systemId: string) => Fetch | null;
	offline: (systemId: string) => boolean;
	/** Shows a system's window at a path of the web app */
	showSystem: (systemId: string, path: string) => void;
	openSettings: () => void;
	/** A tracked app-page window */
	pageWindow: (opts: Electron.BrowserWindowConstructorOptions) => BrowserWindow;
	appUrl: (page: string) => string;
	isTrackedAppPage: (e: IpcMainInvokeEvent) => boolean;
	icon: () => Electron.NativeImage;
	icons: Map<number, Buffer>;
	workerPath: string;
	info: (event: string, detail?: string) => void;
	warn: (event: string, detail?: string) => void;
	/** The setting of the person, and the administrator's policy (false turns it off) */
	settingOn: () => boolean;
	policyAllows: () => boolean;
	countryCode: () => string;
	quiet: () => boolean;
	/** Whether the app may change the system's printers: off for --profile runs that are not tests */
	manageSystemPrinter: boolean;
	setup?: PrinterSetup;
}

interface Tracked {
	systemId: string;
	faxId: string;
	number: string;
	boxId: string;
	pages: number;
	since: number;
}

/** Countries that print on Letter. */
const LETTER = new Set(['US', 'CA', 'MX', 'PH', 'CL', 'CO', 'VE', 'GT', 'CR', 'PA', 'DO', 'PR', 'SV', 'NI', 'HN', 'BZ']);

/** Fax errors and the line that says how to go on (the reasons are the server's texts, fax.error.*). */
const FIX: Record<string, string> = {
	busy: 'desktop.fax_fix_later',
	no_answer: 'desktop.fax_fix_later',
	unavailable: 'desktop.fax_fix_later',
	hung_up: 'desktop.fax_fix_later',
	timeout: 'desktop.fax_fix_later',
	fax_failed: 'desktop.fax_fix_not_fax',
	unknown_number: 'desktop.fax_fix_number',
	recipient_invalid: 'desktop.fax_fix_number',
	barred: 'desktop.fax_fix_admin',
	blocked: 'desktop.fax_fix_admin',
	refused: 'desktop.fax_fix_admin',
	no_route: 'desktop.fax_fix_admin',
	no_extension: 'desktop.fax_fix_admin',
	trunks_failed: 'desktop.fax_fix_lines',
	failed: 'desktop.fax_fix_lines'
};

export class FaxService {
	private readonly d: FaxDeps;
	private readonly setup: PrinterSetup;
	private readonly store: FaxStore;
	private file!: FaxPrinterFile;
	private printer: FaxPrinter | null = null;
	private server: FaxPrinterServer | null = null;
	private worker: Worker | null = null;
	private readonly converting = new Map<number, (a: ConvertAnswer) => void>();
	private convertSeq = 1;
	readonly queue = new FaxQueue();
	private win: BrowserWindow | null = null;
	private readonly previews = new Map<string, Buffer>();
	private readonly previewsOf = new Map<string, string[]>();
	private eligible = new Map<string, 'yes' | 'no' | 'unknown'>();
	private viewSystems = new Map<string, FaxSystemView>();
	private status: FaxPrinterStatus = { state: 'off' };
	private tracked: Tracked[] = [];
	private trackTimer: NodeJS.Timeout | null = null;
	private refreshTimer: NodeJS.Timeout | null = null;
	private busy = false;
	private registration: PrinterRegistration | null = null;
	private toldNeedsAdmin = false;
	private readonly notes = new Set<Notification>();

	constructor(d: FaxDeps) {
		this.d = d;
		this.setup = d.setup ?? setupFor(process.platform);
		this.store = new FaxStore(d.dataDir);
	}

	// ---- life

	async start(): Promise<void> {
		this.file = this.store.load();
		this.handleIpc();
		this.refreshTimer = setInterval(() => void this.refresh(), 10 * 60_000);
		this.refreshTimer.unref();
		await this.refresh();
	}

	stop(): void {
		if (this.refreshTimer) clearInterval(this.refreshTimer);
		if (this.trackTimer) clearInterval(this.trackTimer);
		void this.server?.stop();
		void this.worker?.terminate();
		this.worker = null;
		this.queue.clear();
		this.previews.clear();
	}

	/** The page previews the app's protocol serves to the fax window. */
	preview(token: string): Buffer | undefined {
		return this.previews.get(token);
	}

	printerStatus(): FaxPrinterStatus {
		return this.status;
	}

	private async registrationFor(): Promise<PrinterRegistration> {
		if (this.registration && this.registration.port === this.file.port && this.registration.secret === this.file.secret)
			return this.registration;
		const user = os.userInfo().username;
		const sid = process.platform === 'win32' ? await windowsSid() : '';
		this.registration = { user, sid, port: this.file.port, secret: this.file.secret };
		return this.registration;
	}

	/** Asks every system whether the person may send faxes there, then puts the printer in or takes it out. */
	async refresh(): Promise<void> {
		if (this.busy) return;
		this.busy = true;
		try {
			await this.checkSystems();
			await this.apply();
		} catch (e) {
			this.d.warn('fax.refresh_failed', String((e as Error).message).slice(0, 200));
		} finally {
			this.busy = false;
		}
	}

	private async checkSystems(): Promise<void> {
		const next = new Map<string, 'yes' | 'no' | 'unknown'>();
		await Promise.all(
			this.d.systems().map(async (s) => {
				const view = await this.loadSystem(s);
				next.set(s.id, view.state === 'ready' ? 'yes' : view.state === 'offline' || view.state === 'loading' ? 'unknown' : 'no');
			})
		);
		this.eligible = next;
	}

	/** Reads one system: signed in, the boxes, the limits. */
	private async loadSystem(s: FaxSystem): Promise<FaxSystemView> {
		const view: FaxSystemView = { id: s.id, name: s.name, state: 'loading', boxes: [], maxPages: 50, maxBytes: 20 * 1024 * 1024 };
		const fetch = this.d.fetchFor(s.id);
		if (!fetch || this.d.offline(s.id)) {
			view.state = 'offline';
		} else {
			const c = new FaxClient(s.origin, fetch);
			try {
				const auth = await c.authState();
				if (!auth.signedIn) view.state = 'signed-out';
				else {
					const [boxes, limits] = await Promise.all([c.boxes(), c.limits()]);
					view.boxes = boxes;
					view.maxPages = limits.max_pages;
					view.maxBytes = limits.max_upload_bytes;
					view.state = boxes.length ? 'ready' : 'no-box';
				}
			} catch (e) {
				view.state = e instanceof FaxApiError && e.status === 401 ? 'signed-out' : 'offline';
			}
		}
		this.viewSystems.set(s.id, view);
		return view;
	}

	private wanted(): boolean {
		return this.d.settingOn() && this.d.policyAllows();
	}

	private anyEligible(): boolean {
		return [...this.eligible.values()].includes('yes');
	}

	private allSaidNo(): boolean {
		const v = [...this.eligible.values()];
		return v.length === 0 || v.every((x) => x === 'no');
	}

	/** Brings the printer to what the settings and the systems say. */
	private async apply(): Promise<void> {
		if (!this.d.policyAllows() || !this.d.settingOn()) {
			await this.takeOut();
			this.status = { state: this.d.policyAllows() ? 'off' : 'policy-off' };
			return;
		}
		if (!this.anyEligible()) {
			// Every system said no: signed out everywhere, or no box to send from
			if (this.allSaidNo()) {
				await this.takeOut();
				this.status = { state: 'signed-out' };
				return;
			}
			// A system that cannot be reached changes nothing: a printer that is there keeps taking printouts
			if (this.file.registered) await this.ensureServer();
			else this.status = { state: 'signed-out' };
			return;
		}
		await this.ensureServer();
		await this.ensureInSystem(false);
	}

	private async ensureServer(): Promise<void> {
		if (this.server) return;
		this.printer = new FaxPrinter({
			info: PRINTER_NAME,
			uuid: this.file.uuid,
			maxBytes: 512 * 1024 * 1024,
			defaultMedia: this.defaultMedia(),
			iconUri: (size) => `http://127.0.0.1:${this.server?.port ?? this.file.port}/icon-${size}.png`,
			onJob: (job) => void this.onJob(job),
			onIdentify: () => this.win?.flashFrame(true)
		});
		for (let attempt = 0; attempt < 5; attempt++) {
			const server = new FaxPrinterServer({
				printer: this.printer,
				secret: this.file.secret,
				user: os.userInfo().username,
				port: this.file.port,
				maxBody: 520 * 1024 * 1024,
				icons: this.d.icons
			});
			try {
				await server.start();
				this.server = server;
				this.d.info('fax.printer_listening');
				return;
			} catch (e) {
				if ((e as NodeJS.ErrnoException).code !== 'EADDRINUSE') throw e;
				// Another program took the port: the printer moves, and the system learns the new address
				this.file = { ...this.file, port: randomPort(), registered: false };
				this.store.save(this.file);
				this.d.warn('fax.port_taken');
			}
		}
		throw new Error('no free port for the printer');
	}

	/** Puts the printer into the system; with admin, through the system's admin prompt. */
	private async ensureInSystem(admin: boolean): Promise<SetupResult> {
		if (!this.d.manageSystemPrinter) {
			this.status = { state: 'ready', name: PRINTER_NAME };
			return { ok: true };
		}
		const reg = await this.registrationFor();
		let state = await this.setup.state(reg).catch(() => 'missing' as const);
		if (state === 'ready') {
			if (!this.file.registered) this.saveFile({ registered: true });
			this.status = { state: 'ready', name: await this.setup.displayName(reg).catch(() => PRINTER_NAME) };
			return { ok: true };
		}
		if (state === 'no-spooler') {
			this.status = { state: 'no-spooler' };
			return { ok: false, reason: 'no-spooler', message: '' };
		}
		const res = admin ? await this.setup.addAsAdmin(reg) : await this.setup.add(reg);
		if (res.ok) {
			this.saveFile({ registered: true });
			this.status = { state: 'ready', name: await this.setup.displayName(reg).catch(() => PRINTER_NAME) };
			this.d.info('fax.printer_added', admin ? 'admin' : 'own');
			return res;
		}
		state = res.reason === 'needs-admin' ? 'needs-admin' : 'missing';
		if (res.reason === 'failed') this.status = { state: 'failed', message: res.message };
		else if (res.reason === 'no-spooler') this.status = { state: 'no-spooler' };
		else this.status = { state };
		if (state === 'needs-admin' && !this.toldNeedsAdmin && !admin) {
			this.toldNeedsAdmin = true;
			this.notify(this.d.tr()('desktop.fax_settings_title'), this.d.tr()('desktop.fax_state_needs_admin'), () => this.d.openSettings());
		}
		this.d.warn('fax.printer_add_failed', `${res.reason} ${res.message}`.slice(0, 200));
		return res;
	}

	/** The settings' one action. */
	async installAsAdmin(): Promise<FaxPrinterStatus> {
		if (!this.wanted()) return this.status;
		await this.ensureServer();
		await this.ensureInSystem(true);
		return this.status;
	}

	/** Takes the printer out of the system and stops it. */
	private async takeOut(): Promise<void> {
		if (this.file.registered && this.d.manageSystemPrinter) {
			const reg = await this.registrationFor();
			const res = await this.setup.remove(reg).catch((e: Error) => ({ ok: false as const, reason: 'failed' as const, message: e.message }));
			if (res.ok) {
				this.saveFile({ registered: false });
				this.d.info('fax.printer_removed');
			} else this.d.warn('fax.printer_remove_failed', `${res.reason} ${res.message}`.slice(0, 200));
		}
		if (this.server) {
			await this.server.stop();
			this.server = null;
			this.printer = null;
		}
	}

	/** For the uninstaller (--fax-printer-remove): takes the printer out and nothing else. */
	async removeForUninstall(): Promise<boolean> {
		this.file = this.store.load();
		const reg = await this.registrationFor();
		const res = await this.setup.remove(reg).catch(() => ({ ok: false }));
		if (res.ok) this.saveFile({ registered: false });
		return res.ok;
	}

	/** The setting changed, or a system signed in or out. */
	async settingsChanged(): Promise<FaxPrinterStatus> {
		await this.refresh();
		return this.status;
	}

	private saveFile(patch: Partial<FaxPrinterFile>): void {
		this.file = { ...this.file, ...patch };
		this.store.save(this.file);
	}

	private defaultMedia(): MediaName {
		return LETTER.has(this.d.countryCode().toUpperCase()) ? 'na_letter_8.5x11in' : 'iso_a4_210x297mm';
	}

	// ---- printouts

	private convert(request: ConvertRequest): Promise<ConvertAnswer> {
		if (!this.worker) {
			const w = new Worker(this.d.workerPath);
			w.on('message', (m: { id: number; answer: ConvertAnswer }) => {
				const done = this.converting.get(m.id);
				this.converting.delete(m.id);
				done?.(m.answer);
			});
			w.on('error', (e) => {
				this.d.warn('fax.worker_failed', String(e.message).slice(0, 200));
				for (const done of this.converting.values()) done({ ok: false, error: 'unreadable' });
				this.converting.clear();
				this.worker = null;
			});
			w.unref();
			this.worker = w;
		}
		const id = this.convertSeq++;
		return new Promise((resolve) => {
			this.converting.set(id, resolve);
			this.worker!.postMessage({ id, request }, [request.data.buffer as ArrayBuffer]);
		});
	}

	private async onJob(job: ReceivedJob): Promise<void> {
		const t = this.d.tr();
		this.d.info('fax.printout', `format=${job.format} bytes=${job.data.length}`);
		const data = new Uint8Array(job.data.byteLength);
		data.set(job.data);
		const request: ConvertRequest = { format: job.format, data, maxPages: RASTER_LIMITS.pages };
		if (job.format === 'image/jpeg') {
			const img = nativeImage.createFromBuffer(Buffer.from(data));
			if (img.isEmpty()) {
				this.notify(PRINTER_NAME, t('desktop.fax_unreadable'));
				return;
			}
			const size = img.getSize();
			request.picture = { width: size.width, height: size.height, rgba: new Uint8Array(img.toBitmap()), bgra: true };
			request.data = new Uint8Array(0);
		}
		const answer = await this.convert(request);
		if (!answer.ok) {
			this.notify(
				PRINTER_NAME,
				answer.error === 'too_many_pages' ? t('desktop.fax_printout_too_many', { max: RASTER_LIMITS.pages }) : t('desktop.fax_unreadable')
			);
			return;
		}
		const pages: FaxPage[] = answer.pages.map((p) => ({ ...p, mh: new Uint8Array(p.mh), preview: Buffer.from(p.preview) }));
		const printout: Printout = { id: crypto.randomBytes(8).toString('hex'), name: job.name, pages, receivedAt: Date.now() };
		const added = this.queue.add(printout);
		if (added === 'refused') {
			this.notify(PRINTER_NAME, t('desktop.fax_refused_full'));
			return;
		}
		this.keepPreviews(printout);
		this.showWindow();
	}

	private keepPreviews(p: Printout): void {
		const tokens = p.pages.map((page) => {
			const token = crypto.randomBytes(16).toString('hex');
			this.previews.set(token, page.preview);
			return token;
		});
		this.previewsOf.set(p.id, tokens);
	}

	private dropPreviews(id: string): void {
		for (const token of this.previewsOf.get(id) ?? []) this.previews.delete(token);
		this.previewsOf.delete(id);
	}

	private async view(): Promise<FaxWindowView | null> {
		const cur = this.queue.current;
		if (!cur) return null;
		const systems = this.d.systems();
		const views = systems.map(
			(s) => this.viewSystems.get(s.id) ?? { id: s.id, name: s.name, state: 'loading' as const, boxes: [], maxPages: 50, maxBytes: 0 }
		);
		const sys = views.find((v) => v.id === this.file.lastSystemId && v.state === 'ready') ?? views.find((v) => v.state === 'ready') ?? views[0];
		const box = sys?.boxes.find((b) => b.id === this.file.lastBoxId) ?? sys?.boxes[0];
		let recent: FaxWindowView['recent'] = [];
		const fetch = sys ? this.d.fetchFor(sys.id) : null;
		const origin = systems.find((s) => s.id === sys?.id)?.origin;
		if (sys?.state === 'ready' && fetch && origin) recent = await new FaxClient(origin, fetch).recentNumbers().catch(() => []);
		return {
			printoutId: cur.id,
			name: cur.name,
			pages: (this.previewsOf.get(cur.id) ?? []).map((tk) => `${this.d.appUrl('fax').replace(/fax\.html$/, '')}fax-pages/${tk}.png`),
			waiting: this.queue.waiting.length,
			waitingPages: this.queue.waiting[0]?.pages.length ?? 0,
			systems: views.map((v) => ({ ...v, name: systems.find((s) => s.id === v.id)?.name ?? v.name })),
			systemId: sys?.id ?? '',
			boxId: box?.id ?? '',
			recent,
			bytes: cur.pages.reduce((n, p) => n + p.mh.length + 300, 8)
		};
	}

	private async pushView(): Promise<void> {
		const v = await this.view();
		const win = this.win;
		if (!win || win.isDestroyed()) {
			// A printout that came while the window was closing gets a window of its own
			if (v) this.showWindow();
			return;
		}
		if (!v) {
			// Let go of the window before it closes, so a printout arriving now opens a new one
			this.win = null;
			win.close();
			return;
		}
		win.webContents.send(FAX_CHANNEL.show, v);
	}

	private showWindow(): void {
		if (this.win && !this.win.isDestroyed()) {
			void this.pushView();
			this.win.show();
			this.win.focus();
			return;
		}
		const win = this.d.pageWindow({ width: 820, height: 720, minWidth: 420, minHeight: 480, title: this.d.tr()('desktop.fax_title'), show: false });
		this.win = win;
		win.webContents.once('did-finish-load', () => {
			void (async () => {
				// Fresh boxes and sign-in states for the window
				await Promise.all(this.d.systems().map((s) => this.loadSystem(s)));
				await this.pushView();
				if (!win.isDestroyed()) {
					win.show();
					win.focus();
				}
			})();
		});
		win.on('closed', () => {
			if (this.win !== win) return;
			// Closed by the person: that is Cancel for the printout on screen; the next one comes up
			this.win = null;
			const cur = this.queue.current;
			if (cur) {
				this.dropPreviews(cur.id);
				this.queue.finishCurrent(cur.id);
				if (this.queue.current) this.showWindow();
			}
		});
		void win.loadURL(this.d.appUrl('fax'));
	}

	// ---- the window's requests

	private handleIpc(): void {
		const only =
			<A extends unknown[], R>(fn: (...a: A) => R) =>
			(e: IpcMainInvokeEvent, ...a: A): R => {
				if (!this.win || e.sender !== this.win.webContents || !this.d.isTrackedAppPage(e)) throw new Error('not the fax window');
				return fn(...a);
			};
		ipcMain.handle(FAX_CHANNEL.view, only(() => this.view()));
		ipcMain.handle(FAX_CHANNEL.send, only((v: unknown) => this.send(v)));
		ipcMain.handle(
			FAX_CHANNEL.cancel,
			only((id: unknown) => {
				if (typeof id !== 'string') return { ok: false };
				this.dropPreviews(id);
				this.queue.finishCurrent(id);
				void this.pushView();
				return { ok: true };
			})
		);
		ipcMain.handle(
			FAX_CHANNEL.join,
			only((systemId: unknown) => {
				const max = (typeof systemId === 'string' && this.viewSystems.get(systemId)?.maxPages) || RASTER_LIMITS.pages;
				const next = this.queue.waiting[0];
				const r = this.queue.joinNext(max);
				if (r === 'joined' && next && this.queue.current) {
					const tokens = [...(this.previewsOf.get(this.queue.current.id) ?? []), ...(this.previewsOf.get(next.id) ?? [])];
					this.previewsOf.set(this.queue.current.id, tokens);
					this.previewsOf.delete(next.id);
				}
				void this.pushView();
				const sys = typeof systemId === 'string' ? this.viewSystems.get(systemId) : undefined;
				return r === 'too_many_pages'
					? { ok: false, message: this.d.tr()('desktop.fax_join_too_many', { system: sys?.name ?? '', max }) }
					: { ok: r === 'joined' };
			})
		);
		ipcMain.handle(
			FAX_CHANNEL.signIn,
			only((systemId: unknown) => {
				if (typeof systemId === 'string' && this.d.systems().some((s) => s.id === systemId)) this.d.showSystem(systemId, '/phone');
				return { ok: true };
			})
		);
		ipcMain.handle(
			FAX_CHANNEL.system,
			only(async (systemId: unknown) => {
				const s = this.d.systems().find((x) => x.id === systemId);
				if (!s) return null;
				const view = await this.loadSystem(s);
				const fetch = this.d.fetchFor(s.id);
				const recent = view.state === 'ready' && fetch ? await new FaxClient(s.origin, fetch).recentNumbers().catch(() => []) : [];
				return { system: view, recent };
			})
		);
		ipcMain.handle(
			FAX_CHANNEL.contacts,
			only(async (systemId: unknown, q: unknown) => {
				const s = this.d.systems().find((x) => x.id === systemId);
				const fetch = s ? this.d.fetchFor(s.id) : null;
				if (!s || !fetch || typeof q !== 'string') return [];
				return new FaxClient(s.origin, fetch).contacts(q).catch(() => []);
			})
		);
	}

	private async send(v: unknown): Promise<FaxSendResult> {
		const t = this.d.tr();
		const req = readSendRequest(v);
		const cur = this.queue.current;
		if (!req || !cur || cur.id !== req.printoutId) return { ok: false, message: t('desktop.fax_gone') };
		const sys = this.d.systems().find((s) => s.id === req.systemId);
		const fetch = sys ? this.d.fetchFor(sys.id) : null;
		if (!sys || !fetch) return { ok: false, field: 'system', message: t('desktop.fax_offline', { system: sys?.name ?? '' }) };
		const number = checkFaxNumber(req.number);
		if (!number.ok) return { ok: false, field: 'number', message: t(NUMBER_ERROR_KEY[number.reason]) };
		const client = new FaxClient(sys.origin, fetch);
		let csrf = '';
		try {
			const auth = await client.authState();
			if (!auth.signedIn) return { ok: false, signIn: true, message: t('desktop.fax_signed_out', { system: sys.name }) };
			csrf = auth.csrf;
		} catch {
			return { ok: false, field: 'system', message: t('desktop.fax_offline', { system: sys.name }) };
		}
		const view = this.viewSystems.get(sys.id);
		if (view && cur.pages.length > view.maxPages)
			return { ok: false, message: t('desktop.fax_too_many_pages', { pages: cur.pages.length, system: sys.name, max: view.maxPages }) };
		const tiff = writeTiff(cur.pages);
		if (view && view.maxBytes > 0 && tiff.length > view.maxBytes)
			return { ok: false, message: t('desktop.fax_too_large', { system: sys.name }) };
		let sent: SentFax;
		try {
			sent = await client.send({ csrf, boxId: req.boxId, number: number.number, cover: req.cover, tiff, fileName: 'printout.tif' });
		} catch (e) {
			if (e instanceof FaxApiError) {
				if (e.status === 401) return { ok: false, signIn: true, message: t('desktop.fax_signed_out', { system: sys.name }) };
				const field = e.code === 'fax_recipient_invalid' || e.code === 'fax_number_invalid' ? 'number' : e.code === 'fax_box_not_found' ? 'box' : undefined;
				return { ok: false, ...(field ? { field } : {}), message: e.message || t('desktop.fax_send_failed') };
			}
			return { ok: false, message: t('desktop.fax_offline', { system: sys.name }) };
		}
		this.saveFile({ lastSystemId: sys.id, lastBoxId: req.boxId });
		this.d.info('fax.sent_to_server', `pages=${cur.pages.length}`);
		this.dropPreviews(cur.id);
		this.queue.finishCurrent(cur.id);
		void this.pushView();
		this.follow({ systemId: sys.id, faxId: sent.id, number: sent.remote_number || number.number, boxId: sent.box_id || req.boxId, pages: cur.pages.length, since: Date.now() }, sent);
		return { ok: true };
	}

	// ---- following a fax

	private follow(tr: Tracked, first: SentFax): void {
		this.noteFax(tr, first);
		if (faxDone(first)) return;
		this.tracked.push(tr);
		if (!this.trackTimer) {
			this.trackTimer = setInterval(() => void this.poll(), 10_000);
			this.trackTimer.unref();
		}
	}

	private async poll(): Promise<void> {
		for (const tr of [...this.tracked]) {
			const sys = this.d.systems().find((s) => s.id === tr.systemId);
			const fetch = sys ? this.d.fetchFor(sys.id) : null;
			// Followed for a day at most: a fax that waits that long is in the list
			if (!sys || !fetch || Date.now() - tr.since > 24 * 3600_000) {
				this.tracked = this.tracked.filter((x) => x !== tr);
				continue;
			}
			try {
				const f = await new FaxClient(sys.origin, fetch).fax(tr.faxId);
				if (faxDone(f)) {
					this.tracked = this.tracked.filter((x) => x !== tr);
					this.noteFax(tr, f);
				}
			} catch {
				/* the next round tries again */
			}
		}
		if (!this.tracked.length && this.trackTimer) {
			clearInterval(this.trackTimer);
			this.trackTimer = null;
		}
	}

	/** The notification of a fax's state; a click opens the sent faxes of its box in the app. */
	private noteFax(tr: Tracked, f: SentFax): void {
		const t = this.d.tr();
		const title = t('desktop.fax_note_title', { number: tr.number });
		let body: string;
		if (f.status === 'sent') {
			const pages = f.pages || tr.pages;
			body = pages === 1 ? t('desktop.fax_note_sent_one') : t('desktop.fax_note_sent', { pages });
		}
		else if (f.status === 'cancelled') body = t('desktop.fax_note_cancelled');
		else if (f.status === 'failed') {
			const reason = f.error ? t(`fax.error.${f.error}`) : t('fax.error.failed');
			const fix = FIX[f.error] ? t(FIX[f.error]!) : '';
			body = [reason === `fax.error.${f.error}` ? t('fax.error.failed') : reason, fix].filter(Boolean).join(' ');
		} else body = t('desktop.fax_note_queued');
		this.notify(title, body, () => this.d.showSystem(tr.systemId, `/phone/fax?tab=sent&box=${encodeURIComponent(tr.boxId)}`));
		this.d.info('fax.state', `status=${f.status}${f.error ? ` error=${f.error}` : ''}`);
	}

	private notify(title: string, body: string, onClick?: () => void): void {
		if (!Notification.isSupported()) return;
		const n = new Notification({ title, body, silent: this.d.quiet(), icon: this.d.icon() });
		this.notes.add(n);
		n.on('click', () => onClick?.());
		n.on('close', () => this.notes.delete(n));
		n.show();
	}

}

export const workerFile = (dir: string) => path.join(dir, 'fax-worker.cjs');
