/**
 * A printout goes to the web caller's fax sender (docs/desktop-fax.md): the
 * page of the phone system on screen listens through the bridge
 * (onFaxPrintout), the app brings its window up and hands it the printout's
 * pages as one TIFF of fax pages; the person adds waiting printouts
 * (takeFaxPrintout) and the page says when the sender sent them or closed
 * (faxPrintoutDone), and the next waiting printout comes. A page that does
 * not listen (a web caller from before the hook) gets nothing: the app's own
 * fax window takes the printout as before.
 */

import type { PrintoutView } from './fax-printer-link.ts';

/** What the page gets: the printout's pages as the receiver gets them */
export interface PrintoutForPage {
	id: string;
	name: string;
	pages: number;
	/** fax.tif of the printer program: image/tiff, what POST /api/faxes takes */
	file: Uint8Array;
	/** Printouts waiting behind the ones in the sender */
	waiting: number;
}

export interface HandoffDeps {
	printouts: () => Promise<PrintoutView[]>;
	tiff: (id: string) => Promise<Buffer>;
	drop: (id: string) => Promise<void>;
	/** The phone system whose window is on screen, '' for none */
	activeSystem: () => string;
	/** Shows that system's window, also from the tray, without reloading it */
	bringUp: (systemId: string) => void;
	toPage: (systemId: string, p: PrintoutForPage) => void;
	/** The sender sent them: follow the fax and say how it went */
	sent: (systemId: string, faxId: string, pages: number) => void;
}

export type Handed = 'page' | 'window' | 'none';

const ID_RE = /^[A-Za-z0-9_-]{1,64}$/;

/** The ids and the result faxPrintoutDone sends, checked; null for anything else */
export function readPrintoutDone(ids: unknown, result: unknown): { ids: string[]; sent: boolean; faxId: string } | null {
	if (!Array.isArray(ids) || ids.length === 0 || ids.length > 50 || !ids.every((x) => typeof x === 'string' && ID_RE.test(x))) return null;
	if (!result || typeof result !== 'object') return null;
	const r = result as Record<string, unknown>;
	if (typeof r.sent !== 'boolean') return null;
	const faxId = typeof r.faxId === 'string' && /^\d{1,20}$/.test(r.faxId) ? r.faxId : '';
	return { ids: ids as string[], sent: r.sent, faxId };
}

export class PrintoutHandoff {
	private readonly d: HandoffDeps;
	private readonly listening = new Set<string>();
	private handed: { systemId: string; ids: string[]; pages: number } | null = null;

	constructor(d: HandoffDeps) {
		this.d = d;
	}

	/** A page holds printouts now */
	get busy(): boolean {
		return this.handed !== null;
	}

	listens(systemId: string): boolean {
		return this.listening.has(systemId);
	}

	/**
	 * The page of a system listens (it loaded, or loaded again): it gets the
	 * printout it held, or the first waiting one when it is the system on
	 * screen.
	 */
	async listen(systemId: string): Promise<PrintoutForPage | null> {
		this.listening.add(systemId);
		if (this.handed) {
			if (this.handed.systemId !== systemId) return null;
			const list = await this.d.printouts();
			const first = list.find((p) => p.id === this.handed!.ids[0]);
			if (!first) {
				this.handed = null;
				return null;
			}
			return this.payload(first, list);
		}
		if (this.d.activeSystem() !== systemId) return null;
		const list = await this.d.printouts();
		const first = list[0];
		if (!first) return null;
		this.handed = { systemId, ids: [first.id], pages: first.pages };
		this.d.bringUp(systemId);
		return this.payload(first, list);
	}

	/** The page went away (it navigates or closed): it listens again when it is back */
	unlisten(systemId: string): void {
		this.listening.delete(systemId);
	}

	/**
	 * The printer's list changed: a new printout goes to the page on screen
	 * when it listens; 'window' asks for the app's own fax window.
	 */
	async changed(list: PrintoutView[]): Promise<Handed> {
		if (this.handed) {
			const held = this.handed;
			// A printout the printer let go (refused, removed) leaves the sender's list
			held.ids = held.ids.filter((id) => list.some((p) => p.id === id));
			if (!held.ids.length) this.handed = null;
			else return 'page';
		}
		const first = list[0];
		if (!first) return 'none';
		const systemId = this.d.activeSystem();
		if (!systemId || !this.listening.has(systemId)) return 'window';
		this.handed = { systemId, ids: [first.id], pages: first.pages };
		this.d.bringUp(systemId);
		this.d.toPage(systemId, await this.payload(first, list));
		return 'page';
	}

	/** "Add its pages to this fax": the next waiting printout joins the sender */
	async take(systemId: string): Promise<PrintoutForPage | null> {
		if (!this.handed || this.handed.systemId !== systemId) return null;
		const list = await this.d.printouts();
		const next = list.find((p) => !this.handed!.ids.includes(p.id));
		if (!next) return null;
		this.handed.ids.push(next.id);
		this.handed.pages += next.pages;
		return this.payload(next, list);
	}

	/** The sender sent the printouts or was closed: they go, and the next one comes */
	async done(systemId: string, ids: string[], sent: boolean, faxId: string): Promise<boolean> {
		const held = this.handed;
		if (!held || held.systemId !== systemId || !ids.every((id) => held.ids.includes(id))) return false;
		this.handed = null;
		for (const id of held.ids) await this.d.drop(id).catch(() => undefined);
		if (sent && faxId) this.d.sent(systemId, faxId, held.pages);
		await this.changed(await this.d.printouts());
		return true;
	}

	private async payload(p: PrintoutView, list: PrintoutView[]): Promise<PrintoutForPage> {
		const held = this.handed?.ids ?? [];
		return {
			id: p.id,
			name: p.name,
			pages: p.pages,
			file: new Uint8Array(await this.d.tiff(p.id)),
			waiting: list.filter((x) => !held.includes(x.id)).length
		};
	}
}
