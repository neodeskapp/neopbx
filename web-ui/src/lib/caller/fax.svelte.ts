/**
 * The person's faxes for the Fax tab: the boxes they read themselves
 * (GET /api/fax/boxes?mine=true), received and sent in one list, newest
 * first, with the unread count for the tab. The opened fax, the search,
 * the box filter and the sender's start live here, so the list, the
 * reader and the sender share them. A fax.changed event of the console's
 * socket loads the list again, and a fax that arrived is told in the page
 * and, while the tab is hidden, by the browser.
 */

import { ApiError } from '#lib/api/client.ts';
import {
	cancelFax,
	deleteFax,
	getFax,
	getLimits,
	listBoxes,
	listFaxes,
	markRead,
	markUnread,
	retryFax,
	type Fax,
	type FaxBox
} from '#lib/api/fax.ts';
import { tn, t } from '#lib/i18n/i18n.svelte.ts';
import { goto } from '$app/navigation';
import { link } from '#lib/nav.ts';
import { caller } from '#lib/webcaller/caller.svelte.ts';
import { notificationsAllowed } from '#lib/webcaller/notify.ts';
import { isUnread, matches, nameOf as nameOfWith, type FaxProgress } from './fax.ts';
import { ui } from './ui.svelte.ts';

export { isFailed, isLive, isUnread, share, stateText, type FaxProgress } from './fax.ts';

/** What a fax to send starts with: a number and a name, from a contact or a fax being answered */
export interface FaxDraft {
	number: string;
	name: string;
	boxId: string;
}

/** A fax.changed event of the console's socket */
interface FaxEvent {
	id: string;
	box_id: string;
	event: string;
}

class CallerFax {
	boxes = $state.raw<FaxBox[]>([]);
	/** The boxes the person may send from, read when the sender opens */
	sendable = $state.raw<FaxBox[]>([]);
	items = $state.raw<Fax[]>([]);
	state = $state<'loading' | 'ready' | 'error' | 'none'>('loading');
	error = $state('');
	/** The box shown; empty for all the person reads */
	box = $state('');
	query = $state('');
	openId = $state<string | null>(null);
	/** The sender is open with this start */
	draft = $state<FaxDraft | null>(null);
	/** Live progress by fax id, once the server sends it */
	progress = $state.raw<Record<string, FaxProgress>>({});
	/** The server draws the pages of a fax (poppler-utils): false shows a line to download the PDF instead */
	drawsPages = $state(true);
	/** Forwarding by mail as the server allows it: any address, listed domains only, or off */
	forward = $state<'any' | 'domains' | 'off'>('any');
	forwardDomains = $state<string[]>([]);
	private gen = 0;
	private loadedBoxes = false;
	private known = new Set<string>();

	/** The person reads at least one box: the tab is there */
	get available(): boolean {
		return this.boxes.length > 0;
	}

	/** The person has a fax box of their own: a call can be taken as a fax into it */
	get hasOwnBox(): boolean {
		const own = caller.profile?.extension?.id;
		return !!own && this.boxes.some((b) => b.kind === 'user' && b.extension_id === own);
	}

	/** Received faxes nobody opened, in the boxes the person reads */
	get unread(): number {
		if (this.state !== 'ready') return this.boxes.reduce((n, b) => n + b.unread, 0);
		return this.items.filter(isUnread).length;
	}

	/** The faxes the list shows: the chosen box and the search */
	get shown(): Fax[] {
		return this.items.filter(
			(f) => (!this.box || f.box_id === this.box) && matches(f, nameOf(f), boxNameOf(f), this.query)
		);
	}

	get opened(): Fax | null {
		return this.items.find((f) => f.id === this.openId) ?? null;
	}

	async loadBoxes(): Promise<void> {
		try {
			this.boxes = (await listBoxes({ limit: 100, offset: 0, mine: true })).items;
			this.loadedBoxes = true;
		} catch {
			// The tab stays away until the boxes load
		}
	}

	async load(): Promise<void> {
		const my = ++this.gen;
		if (!this.items.length) this.state = 'loading';
		try {
			if (!this.loadedBoxes) await this.loadBoxes();
			if (!this.boxes.length) {
				this.state = 'none';
				return;
			}
			const [page, limits] = await Promise.all([
				listFaxes({ mine: true, limit: 200, offset: 0 }),
				getLimits().catch(() => null)
			]);
			if (limits) {
				this.drawsPages = limits.pdf;
				this.forward = limits.forward ?? 'any';
				this.forwardDomains = limits.forward_domains ?? [];
			}
			if (my !== this.gen) return;
			this.items = page.items;
			for (const f of page.items) this.known.add(f.id);
			this.state = 'ready';
		} catch (err) {
			if (my !== this.gen) return;
			this.error = err instanceof ApiError && err.message ? err.message : t('caller.fax.load_failed');
			this.state = 'error';
		}
	}

	/** A fax.changed event: the count and the list again; a fax that arrived is told */
	async changed(ev: FaxEvent): Promise<void> {
		// Decided before anything loads: another event of the same moment may load the list first
		const arrived = ev.event === 'received' && !this.known.has(ev.id);
		if (arrived) this.known.add(ev.id);
		await this.loadBoxes();
		if (!this.available) return;
		if (this.state === 'ready' || arrived) await this.load();
		if (!arrived) return;
		// A later event's load may have replaced this one's: then the fax is read by itself
		const f = this.items.find((x) => x.id === ev.id) ?? (await getFax(ev.id).catch(() => null));
		if (f) tellArrived(f);
	}

	replace(f: Fax): void {
		this.items = this.items.map((x) => (x.id === f.id ? f : x));
	}

	add(f: Fax): void {
		this.known.add(f.id);
		this.items = [f, ...this.items.filter((x) => x.id !== f.id)];
	}

	/** Opens a fax; a received one that was unread is read from now on, unless it opened by itself */
	open(f: Fax | null, read = true): void {
		this.openId = f?.id ?? null;
		if (read && f && isUnread(f)) {
			this.replace({ ...f, read_at: new Date().toISOString() });
			markRead(f.id)
				.then((x) => this.replace(x))
				.catch(() => undefined);
		}
	}

	/** Opens the sender; the boxes one may send from are read now */
	compose(draft: Partial<FaxDraft> = {}): void {
		this.draft = { number: draft.number ?? '', name: draft.name ?? '', boxId: draft.boxId ?? '' };
		void listBoxes({ limit: 100, offset: 0, sendable: true })
			.then((p) => (this.sendable = p.items))
			.catch(() => undefined);
	}

	async unreadAgain(f: Fax): Promise<void> {
		this.replace({ ...f, read_at: null });
		if (this.openId === f.id) this.openId = null;
		this.replace(await markUnread(f.id));
	}

	async remove(f: Fax): Promise<void> {
		await deleteFax(f.id);
		this.items = this.items.filter((x) => x.id !== f.id);
		if (this.openId === f.id) this.openId = null;
	}

	async retry(f: Fax): Promise<void> {
		this.replace(await retryFax(f.id));
	}

	async cancel(f: Fax): Promise<void> {
		this.replace(await cancelFax(f.id));
	}
}

export const callerFax = new CallerFax();

/** The box a fax goes out from by default: the person's own, else the first */
export function defaultBox(boxes: FaxBox[]): FaxBox | null {
	const own = caller.profile?.extension?.id;
	return boxes.find((b) => b.kind === 'user' && b.extension_id === own) ?? boxes[0] ?? null;
}

/** A box's name as the person reads it: their own box is "Personal" */
export function boxName(b: { kind: string; extension_id: string | null; name: string }): string {
	return b.kind === 'user' && caller.profile?.extension?.id === b.extension_id
		? t('caller.fax.my_box')
		: b.name;
}

/** The name of a fax's box as the person reads it */
export function boxNameOf(f: Fax): string {
	const b = callerFax.boxes.find((x) => x.id === f.box_id);
	return b ? boxName(b) : f.box_name;
}

/** Who is on the other side: the name the fax carries, the phonebook's, or the number */
export function nameOf(f: Fax): string {
	return nameOfWith(f, (n) => caller.nameOf(n, ''));
}

/** Tells about a fax that arrived: a line in the page, and the browser's notification while the tab is hidden */
function tellArrived(f: Fax): void {
	const text = tn('caller.fax.arrived_one', 'caller.fax.arrived_other', f.pages, { name: nameOf(f) });
	ui.say(text);
	if (typeof document === 'undefined' || !document.hidden || !notificationsAllowed()) return;
	try {
		const n = new Notification(t('caller.fax.arrived_title'), {
			body: text,
			tag: 'neopbx-fax-' + f.id,
			icon: link('/img/brand/favicon.svg')
		});
		n.onclick = () => {
			window.focus();
			callerFax.open(f);
			// eslint-disable-next-line svelte/no-navigation-without-resolve
			void goto(link('/phone/fax'));
			n.close();
		};
	} catch {
		// Some browsers allow notifications only from a service worker; the line in the page still tells
	}
}
