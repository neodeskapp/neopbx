/**
 * Print to fax in the Electron app (docs/desktop-fax.md): the window and
 * the notifications. The printer itself is the program neopbx-fax-printer
 * (fax-printer-link.ts): it takes the printouts, holds them and their
 * pages, and puts the printer into the system when the app asks. The app
 * asks for it while the setting is on, the administrator's policy allows
 * it, and at least one phone system has the person signed in with a fax
 * box to send from; when every system says signed out or no box, the app
 * asks for it to go. A system that cannot be reached changes nothing.
 *
 * What a native app must provide to take this over: start the program and
 * read its first line, follow its events, show the window (the pages from
 * the channel, the number, the system and box, the cover note, Send and
 * Cancel), send the TIFF from the channel through the person's session
 * (POST /api/faxes) and then drop the printout, and say how the fax went.
 */

import { BrowserWindow, ipcMain, Notification, screen, type IpcMainInvokeEvent } from 'electron';
import fs from 'node:fs';
import path from 'node:path';
import type { T } from '../strings.ts';
import { FaxApiError, FaxClient, faxDone, type Fetch, type SentFax } from './fax-client.ts';
import { checkFaxNumber, NUMBER_ERROR_KEY } from './fax-numbers.ts';
import { PrinterLink, type PrinterEvent, type PrinterStatus, type PrintoutView } from './fax-printer-link.ts';
import { readSendRequest, type FaxPrinterStatus, type FaxSendResult, type FaxSystemView, type FaxWindowView } from './fax-view.ts';

export type { FaxPrinterStatus };

export const PRINTER_NAME = 'NeoPBX Fax';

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
	program: string;
	/** The printer program's arguments after its folder: --manage=false, --media=letter, --icons=DIR */
	programArgs: string[];
	tr: () => T;
	systems: () => FaxSystem[];
	fetchFor: (systemId: string) => Fetch | null;
	offline: (systemId: string) => boolean;
	showSystem: (systemId: string, path: string) => void;
	openSettings: () => void;
	pageWindow: (opts: Electron.BrowserWindowConstructorOptions) => BrowserWindow;
	appUrl: (page: string) => string;
	isTrackedAppPage: (e: IpcMainInvokeEvent) => boolean;
	icon: () => Electron.NativeImage;
	info: (event: string, detail?: string) => void;
	warn: (event: string, detail?: string) => void;
	settingOn: () => boolean;
	policyAllows: () => boolean;
	quiet: () => boolean;
	/** The secret of the printer's address, kept in the system's key store (else a file of the account's only) */
	secret: { load: () => string; save: (secret: string) => void };
}

interface Tracked {
	systemId: string;
	faxId: string;
	number: string;
	boxId: string;
	pages: number;
	since: number;
}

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
	private readonly link: PrinterLink;
	private list: PrintoutView[] = [];
	private win: BrowserWindow | null = null;
	private eligible = new Map<string, 'yes' | 'no' | 'unknown'>();
	private viewSystems = new Map<string, FaxSystemView>();
	private status: FaxPrinterStatus = { state: 'off' };
	private tracked: Tracked[] = [];
	private trackTimer: NodeJS.Timeout | null = null;
	private refreshTimer: NodeJS.Timeout | null = null;
	private busy = false;
	private toldNeedsAdmin = false;
	private toldStuck = false;
	/** Whether this run already looked for a printer left in the system from before */
	private outChecked = false;
	private last = { systemId: '', boxId: '' };
	/** What waited in the print queue at the printer program's start, offered and never sent by itself */
	private backlog: { count: number; since: string } | null = null;
	private readonly notes = new Set<Notification>();

	constructor(d: FaxDeps) {
		this.d = d;
		this.link = new PrinterLink(d.program, path.join(d.dataDir, 'fax-printer'), d.programArgs, (e) => this.onEvent(e), d.info, () => d.secret.load());
		try {
			const v = JSON.parse(fs.readFileSync(path.join(d.dataDir, 'fax-window.json'), 'utf8')) as { systemId?: unknown; boxId?: unknown };
			if (typeof v.systemId === 'string' && typeof v.boxId === 'string') this.last = { systemId: v.systemId.slice(0, 64), boxId: v.boxId.slice(0, 20) };
		} catch {
			/* first start */
		}
	}

	async start(): Promise<void> {
		this.handleIpc();
		this.refreshTimer = setInterval(() => void this.refresh(), 10 * 60_000);
		this.refreshTimer.unref();
		await this.refresh();
	}

	stop(): void {
		if (this.refreshTimer) clearInterval(this.refreshTimer);
		if (this.trackTimer) clearInterval(this.trackTimer);
		this.link.stop();
	}

	printerStatus(): FaxPrinterStatus {
		return this.status;
	}

	/** A page of the printout on screen, for the app's protocol. */
	page(printoutId: string, n: number): Promise<Buffer | null> {
		return this.link.page(printoutId, n).catch(() => null);
	}

	/** Asks every system whether the person may send faxes there, then has the printer put in or taken out. */
	async refresh(removeAsAdmin = false): Promise<void> {
		if (this.busy) return;
		this.busy = true;
		try {
			const next = new Map<string, 'yes' | 'no' | 'unknown'>();
			await Promise.all(
				this.d.systems().map(async (s) => {
					const v = await this.loadSystem(s);
					next.set(s.id, v.state === 'ready' ? 'yes' : v.state === 'offline' || v.state === 'loading' ? 'unknown' : 'no');
				})
			);
			this.eligible = next;
			await this.apply(false, removeAsAdmin);
		} catch (e) {
			this.d.warn('fax.refresh_failed', String((e as Error).message).slice(0, 200));
		} finally {
			this.busy = false;
		}
	}

	/** Reads one system: signed in, the boxes, the limits. */
	private async loadSystem(s: FaxSystem): Promise<FaxSystemView> {
		const view: FaxSystemView = { id: s.id, name: s.name, state: 'loading', boxes: [], maxPages: 50, maxBytes: 20 * 1024 * 1024 };
		const fetch = this.d.fetchFor(s.id);
		if (!fetch || this.d.offline(s.id)) view.state = 'offline';
		else {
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

	/** A printout leaves the window (sent or cancelled). */
	private async dropPrintout(id: string): Promise<void> {
		if (this.backlog && this.backlog.count > 0) this.backlog.count--;
		await this.link.drop(id);
	}

	/** Keeps the secret of the printer's address when the program made a new one or dropped it. */
	private keepSecret(st: PrinterStatus): void {
		if (st.secret_changed) this.d.secret.save(st.secret ?? '');
	}

	/**
	 * Brings the printer to what the settings and the systems say; admin is
	 * the settings' one action, and removeAsAdmin turning the printer off,
	 * which asks for the admin prompt only when the account may not take it out.
	 */
	private async apply(admin: boolean, removeAsAdmin = false): Promise<void> {
		const v = [...this.eligible.values()];
		const allNo = v.length === 0 || v.every((x) => x === 'no');
		const any = v.includes('yes');
		if (!this.d.policyAllows() || !this.d.settingOn() || (!any && allNo)) {
			// A printer left in the system from an earlier run goes too
			if (!this.link.running && !this.outChecked && (await this.link.start()) && !this.link.registered) this.link.stop();
			this.outChecked = true;
			// Signed out of every system: a printer an administrator added for the account stays,
			// and what is printed waits in the print queue; turned off, it goes
			const signedOut = this.d.policyAllows() && this.d.settingOn();
			if (this.link.running) {
				const st = await this.link.apply(false, admin || removeAsAdmin, signedOut).catch((e: Error): PrinterStatus => ({ state: 'stuck', message: e.message }));
				this.keepSecret(st);
				if (st.state === 'kept') {
					this.toldStuck = false;
					this.link.stop();
					this.list = [];
					this.status = { state: 'kept', name: st.name ?? PRINTER_NAME };
					return;
				}
				if (st.state === 'stuck') {
					// Never quietly: the printer is still there, and Settings has the one action that removes it
					const name = st.name ?? PRINTER_NAME;
					this.status = { state: 'stuck', name };
					this.d.warn('fax.printer_stuck', (st.message ?? '').slice(0, 300));
					if (!this.toldStuck) {
						this.toldStuck = true;
						this.notify(this.d.tr()('desktop.fax_settings_title'), this.d.tr()('desktop.fax_state_stuck', { name }), () => this.d.openSettings());
					}
					return;
				}
			}
			this.toldStuck = false;
			this.link.stop();
			this.list = [];
			this.status = { state: !this.d.policyAllows() ? 'policy-off' : !this.d.settingOn() ? 'off' : 'signed-out' };
			return;
		}
		// Only systems that cannot be reached: keep what is there
		if (!any && !this.link.running) {
			this.status = { state: 'signed-out' };
			return;
		}
		if (!(await this.link.start())) {
			this.status = { state: 'failed', message: 'the printer program did not start' };
			return;
		}
		const st: PrinterStatus = await this.link.apply(true, admin).catch((e: Error) => ({ state: 'failed' as const, message: e.message, name: undefined }));
		this.keepSecret(st);
		this.offerWaiting();
		this.status =
			st.state === 'ready'
				? { state: 'ready', name: st.name ?? PRINTER_NAME }
				: st.state === 'failed'
					? { state: 'failed', message: st.message ?? '' }
					: st.state === 'needs-admin' || st.state === 'no-spooler'
						? { state: st.state }
						: { state: 'missing' };
		if (st.state === 'needs-admin' && !admin && !this.toldNeedsAdmin) {
			this.toldNeedsAdmin = true;
			this.notify(this.d.tr()('desktop.fax_settings_title'), this.d.tr()('desktop.fax_state_needs_admin'), () => this.d.openSettings());
		}
		this.d.info('fax.printer', `state=${st.state}${st.message ? ` message=${st.message.slice(0, 300)}` : ''}`);
	}

	/** What waited in the print queue at the program's start: said once, and offered in the window. */
	private offerWaiting(): void {
		const w = this.link.waiting;
		if (!w || this.backlog) return;
		this.backlog = { count: w.count, since: w.since };
		const text = this.waitedText();
		if (text) this.notify(this.d.tr()('desktop.fax_settings_title'), text, () => undefined);
	}

	private waitedText(): string | undefined {
		const b = this.backlog;
		if (!b || b.count <= 0) return undefined;
		const date = new Date(b.since).toLocaleString(undefined, { dateStyle: 'medium', timeStyle: 'short' });
		return b.count === 1 ? this.d.tr()('desktop.fax_waited_one', { date }) : this.d.tr()('desktop.fax_waited_other', { count: b.count, date });
	}

	/** The settings' one action: the system's admin prompt. */
	async installAsAdmin(): Promise<FaxPrinterStatus> {
		await this.apply(true);
		return this.status;
	}

	/** The setting changed, or a system signed in or out; turned off, the printer goes, with the admin prompt if need be. */
	async settingsChanged(): Promise<FaxPrinterStatus> {
		await this.refresh(!this.d.settingOn());
		return this.status;
	}

	// ---- printouts

	private onEvent(e: PrinterEvent): void {
		const tr = this.d.tr();
		this.d.info('fax.event', `${e.type}${e.reason ? ` ${e.reason}` : ''}`);
		if (e.type === 'refused') {
			this.notify(
				PRINTER_NAME,
				e.reason === 'too_many_pages'
					? tr('desktop.fax_printout_too_many', { max: e.max ?? 200 })
					: e.reason === 'full'
						? tr('desktop.fax_refused_full')
						: tr('desktop.fax_unreadable')
			);
			return;
		}
		void this.link
			.printouts()
			.then((list) => {
				this.list = list;
				if (list.length && (!this.win || this.win.isDestroyed())) this.showWindow();
				else if (this.win) void this.pushView();
			})
			.catch((err: Error) => this.d.warn('fax.printouts_failed', err.message.slice(0, 200)));
	}

	private async view(): Promise<FaxWindowView | null> {
		const cur = this.list[0];
		if (!cur) return null;
		const systems = this.d.systems();
		const views = systems.map((s) => this.viewSystems.get(s.id) ?? { id: s.id, name: s.name, state: 'loading' as const, boxes: [], maxPages: 50, maxBytes: 0 });
		const sys = views.find((v) => v.id === this.last.systemId && v.state === 'ready') ?? views.find((v) => v.state === 'ready') ?? views[0];
		const box = sys?.boxes.find((b) => b.id === this.last.boxId) ?? sys?.boxes[0];
		let recent: FaxWindowView['recent'] = [];
		const fetch = sys ? this.d.fetchFor(sys.id) : null;
		const origin = systems.find((s) => s.id === sys?.id)?.origin;
		if (sys?.state === 'ready' && fetch && origin) recent = await new FaxClient(origin, fetch).recentNumbers().catch(() => []);
		const base = this.d.appUrl('fax').replace(/fax\.html$/, '');
		return {
			printoutId: cur.id,
			name: cur.name,
			pages: Array.from({ length: cur.pages }, (_, i) => `${base}fax-pages/${cur.id}-${i + 1}.png`),
			waiting: this.list.length - 1,
			waitingPages: this.list[1]?.pages ?? 0,
			systems: views.map((v) => ({ ...v, name: systems.find((s) => s.id === v.id)?.name ?? v.name })),
			systemId: sys?.id ?? '',
			boxId: box?.id ?? '',
			recent,
			bytes: cur.bytes,
			waited: this.waitedText()
		};
	}

	private async pushView(): Promise<void> {
		const v = await this.view();
		const win = this.win;
		if (!win || win.isDestroyed()) {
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
		// Large enough to read the pages, within the screen
		const area = screen.getPrimaryDisplay().workAreaSize;
		const win = this.d.pageWindow({
			width: Math.min(1180, area.width - 40),
			height: Math.min(860, area.height - 40),
			minWidth: 420,
			minHeight: 480,
			title: this.d.tr()('desktop.fax_title'),
			show: false
		});
		this.win = win;
		win.webContents.once('did-finish-load', () => {
			void (async () => {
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
			const cur = this.list[0];
			if (cur) void this.dropPrintout(cur.id).catch(() => undefined);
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
			only(async (id: unknown) => {
				if (typeof id !== 'string') return { ok: false };
				await this.dropPrintout(id).catch(() => undefined);
				return { ok: true };
			})
		);
		ipcMain.handle(
			FAX_CHANNEL.join,
			only(async (systemId: unknown) => {
				const sys = typeof systemId === 'string' ? this.viewSystems.get(systemId) : undefined;
				const max = sys?.maxPages || 200;
				const cur = this.list[0];
				if (!cur) return { ok: false };
				const r = await this.link.join(cur.id, max).catch(() => 'nothing_to_join' as const);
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
		const tr = this.d.tr();
		const req = readSendRequest(v);
		const cur = this.list[0];
		if (!req || !cur || cur.id !== req.printoutId) return { ok: false, message: tr('desktop.fax_gone') };
		const sys = this.d.systems().find((s) => s.id === req.systemId);
		const fetch = sys ? this.d.fetchFor(sys.id) : null;
		if (!sys || !fetch) return { ok: false, field: 'system', message: tr('desktop.fax_offline', { system: sys?.name ?? '' }) };
		const number = checkFaxNumber(req.number);
		if (!number.ok) return { ok: false, field: 'number', message: tr(NUMBER_ERROR_KEY[number.reason]) };
		const client = new FaxClient(sys.origin, fetch);
		let csrf = '';
		try {
			const auth = await client.authState();
			if (!auth.signedIn) return { ok: false, signIn: true, message: tr('desktop.fax_signed_out', { system: sys.name }) };
			csrf = auth.csrf;
		} catch {
			return { ok: false, field: 'system', message: tr('desktop.fax_offline', { system: sys.name }) };
		}
		const view = this.viewSystems.get(sys.id);
		if (view && cur.pages > view.maxPages)
			return { ok: false, message: tr('desktop.fax_too_many_pages', { pages: cur.pages, system: sys.name, max: view.maxPages }) };
		const tiff = await this.link.tiff(cur.id).catch(() => null);
		if (!tiff) return { ok: false, message: tr('desktop.fax_gone') };
		if (view && view.maxBytes > 0 && tiff.length > view.maxBytes) return { ok: false, message: tr('desktop.fax_too_large', { system: sys.name }) };
		let sent: SentFax;
		try {
			sent = await client.send({ csrf, boxId: req.boxId, number: number.number, cover: req.cover, tiff, fileName: 'printout.tif' });
		} catch (e) {
			if (e instanceof FaxApiError) {
				if (e.status === 401) return { ok: false, signIn: true, message: tr('desktop.fax_signed_out', { system: sys.name }) };
				const field = e.code === 'fax_recipient_invalid' || e.code === 'fax_number_invalid' ? 'number' : e.code === 'fax_box_not_found' ? 'box' : undefined;
				return { ok: false, ...(field ? { field } : {}), message: e.message || tr('desktop.fax_send_failed') };
			}
			return { ok: false, message: tr('desktop.fax_offline', { system: sys.name }) };
		}
		this.last = { systemId: sys.id, boxId: req.boxId };
		try {
			fs.writeFileSync(path.join(this.d.dataDir, 'fax-window.json'), JSON.stringify(this.last), { mode: 0o600 });
		} catch {
			/* only a convenience */
		}
		this.d.info('fax.sent_to_server', `pages=${cur.pages}`);
		await this.dropPrintout(cur.id).catch(() => undefined);
		this.follow({ systemId: sys.id, faxId: sent.id, number: sent.remote_number || number.number, boxId: sent.box_id || req.boxId, pages: cur.pages, since: Date.now() }, sent);
		return { ok: true };
	}

	// ---- following a fax

	private follow(item: Tracked, first: SentFax): void {
		this.noteFax(item, first);
		if (faxDone(first)) return;
		this.tracked.push(item);
		if (!this.trackTimer) {
			this.trackTimer = setInterval(() => void this.poll(), 10_000);
			this.trackTimer.unref();
		}
	}

	private async poll(): Promise<void> {
		for (const item of [...this.tracked]) {
			const sys = this.d.systems().find((s) => s.id === item.systemId);
			const fetch = sys ? this.d.fetchFor(sys.id) : null;
			// Followed for a day at most: a fax that waits that long is in the list
			if (!sys || !fetch || Date.now() - item.since > 24 * 3600_000) {
				this.tracked = this.tracked.filter((x) => x !== item);
				continue;
			}
			try {
				const f = await new FaxClient(sys.origin, fetch).fax(item.faxId);
				if (faxDone(f)) {
					this.tracked = this.tracked.filter((x) => x !== item);
					this.noteFax(item, f);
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
	private noteFax(item: Tracked, f: SentFax): void {
		const tr = this.d.tr();
		const title = tr('desktop.fax_note_title', { number: item.number });
		let body: string;
		if (f.status === 'sent') {
			const pages = f.pages || item.pages;
			body = pages === 1 ? tr('desktop.fax_note_sent_one') : tr('desktop.fax_note_sent', { pages });
		} else if (f.status === 'cancelled') body = tr('desktop.fax_note_cancelled');
		else if (f.status === 'failed') {
			const key = `fax.error.${f.error || 'failed'}`;
			const reason = tr(key) === key ? tr('fax.error.failed') : tr(key);
			const fix = FIX[f.error] ? tr(FIX[f.error]!) : '';
			body = [reason, fix].filter(Boolean).join(' ');
		} else body = tr('desktop.fax_note_queued');
		this.notify(title, body, () => this.d.showSystem(item.systemId, `/phone/fax?tab=sent&box=${encodeURIComponent(item.boxId)}`));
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
