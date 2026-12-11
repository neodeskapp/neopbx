/**
 * The person's faxes for the Fax tab: the boxes they read
 * (GET /api/fax/boxes), received and sent in one list per box, newest
 * first, with the unread count for the tab. Opening a received fax marks
 * it read; the opened fax, the search and the box filter live here, so the
 * list, the reader and the sender share them.
 *
 * Builds with the component kit take `?fax=a|b|c` (the three concepts of
 * the page) and draw live progress from fixed example data
 * (fax-demo.ts); other builds show concept a and the server's states.
 */

import { ApiError } from '#lib/api/client.ts';
import {
	cancelFax,
	deleteFax,
	listBoxes,
	listFaxes,
	markRead,
	markUnread,
	retryFax,
	type Fax,
	type FaxBox
} from '#lib/api/fax.ts';
import { formatNumber, formatPhone, formatTime } from '#lib/i18n/format.ts';
import { t } from '#lib/i18n/i18n.svelte.ts';
import { caller } from '#lib/webcaller/caller.svelte.ts';

export type FaxConcept = 'a' | 'b' | 'c';

/**
 * Where a fax that goes out or comes in stands. The server does not
 * report these yet; until it does, only the example data of kit builds
 * sets them.
 */
export interface FaxProgress {
	phase: 'waiting' | 'dialling' | 'connected' | 'pages' | 'retry' | 'done' | 'failed';
	/** The page being sent or received, 1 for the first */
	page: number;
	/** All pages; 0 while a received fax's count is not known */
	pages: number;
	rateBps: number;
	/** A retry: when, which try and how many */
	retryAt: string | null;
	attempt: number;
	attempts: number;
	/** The reason of a retry or a failure: a code of fax.error */
	reason: string;
}

/** What a fax to send starts with: a number and a name, from a contact or a fax being answered */
export interface FaxDraft {
	number: string;
	name: string;
	boxId: string;
}

class CallerFax {
	boxes = $state.raw<FaxBox[]>([]);
	items = $state.raw<Fax[]>([]);
	state = $state<'loading' | 'ready' | 'error' | 'none'>('loading');
	error = $state('');
	/** The box shown; empty for all the person reads */
	box = $state('');
	query = $state('');
	openId = $state<string | null>(null);
	/** The sender is open with this start */
	draft = $state<FaxDraft | null>(null);
	concept = $state<FaxConcept>('a');
	/** Progress by fax id, from the example data until the server reports it */
	progress = $state.raw<Record<string, FaxProgress>>({});
	/** Faxes of the example data that the server does not have */
	extra = $state.raw<Fax[]>([]);
	private gen = 0;
	private loadedBoxes = false;

	/** The person reads at least one box: the tab is there */
	get available(): boolean {
		return this.boxes.length > 0;
	}

	/** Received faxes nobody opened, in the boxes the person reads */
	get unread(): number {
		if (this.state !== 'ready') return this.boxes.reduce((n, b) => n + b.unread, 0);
		return this.all.filter((f) => f.direction === 'in' && f.status === 'received' && !f.read_at).length;
	}

	/** Every fax, the example data's first, newest first */
	get all(): Fax[] {
		if (!this.extra.length) return this.items;
		return [...this.extra, ...this.items].sort((a, b) => b.created_at.localeCompare(a.created_at));
	}

	/** The faxes the list shows: the chosen box and the search */
	get shown(): Fax[] {
		const q = this.query.trim().toLowerCase();
		const digits = q.replace(/[^\d+]/g, '');
		return this.all.filter((f) => {
			if (this.box && f.box_id !== this.box) return false;
			if (!q) return true;
			if (nameOf(f).toLowerCase().includes(q)) return true;
			if (f.subject.toLowerCase().includes(q) || f.box_name.toLowerCase().includes(q)) return true;
			const n = f.remote_number.replace(/[^\d+]/g, '');
			return digits.length >= 3 && (n.includes(digits) || n.replace(/^\+49/, '0').includes(digits));
		});
	}

	get opened(): Fax | null {
		return this.all.find((f) => f.id === this.openId) ?? null;
	}

	async loadBoxes(): Promise<void> {
		try {
			this.boxes = (await listBoxes({ limit: 100, offset: 0 })).items;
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
			const page = await listFaxes({ limit: 200, offset: 0 });
			if (my !== this.gen) return;
			const mine = new Set(this.boxes.map((b) => b.id));
			this.items = page.items.filter((f) => mine.has(f.box_id));
			this.state = 'ready';
		} catch (err) {
			if (my !== this.gen) return;
			this.error = err instanceof ApiError && err.message ? err.message : t('caller.fax.load_failed');
			this.state = 'error';
		}
	}

	replace(f: Fax): void {
		this.items = this.items.map((x) => (x.id === f.id ? f : x));
		this.extra = this.extra.map((x) => (x.id === f.id ? f : x));
	}

	add(f: Fax): void {
		this.items = [f, ...this.items.filter((x) => x.id !== f.id)];
	}

	/** Opens a fax; a received one that was unread is read from now on, unless it opened by itself */
	open(f: Fax | null, read = true): void {
		this.openId = f?.id ?? null;
		this.draft = null;
		if (read && f && f.direction === 'in' && f.status === 'received' && !f.read_at && !isExample(f)) {
			this.replace({ ...f, read_at: new Date().toISOString() });
			markRead(f.id)
				.then((x) => this.replace(x))
				.catch(() => undefined);
		}
	}

	compose(draft: Partial<FaxDraft> = {}): void {
		this.draft = {
			number: draft.number ?? '',
			name: draft.name ?? '',
			boxId: draft.boxId || this.box || this.boxes[0]?.id || ''
		};
	}

	async unreadAgain(f: Fax): Promise<void> {
		this.replace({ ...f, read_at: null });
		if (this.openId === f.id) this.openId = null;
		if (!isExample(f)) this.replace(await markUnread(f.id));
	}

	async remove(f: Fax): Promise<void> {
		if (!isExample(f)) await deleteFax(f.id);
		this.items = this.items.filter((x) => x.id !== f.id);
		this.extra = this.extra.filter((x) => x.id !== f.id);
		if (this.openId === f.id) this.openId = null;
	}

	async retry(f: Fax): Promise<void> {
		this.replace(isExample(f) ? { ...f, status: 'queued' } : await retryFax(f.id));
	}

	async cancel(f: Fax): Promise<void> {
		this.replace(isExample(f) ? { ...f, status: 'cancelled' } : await cancelFax(f.id));
		const { [f.id]: _gone, ...rest } = this.progress;
		this.progress = rest;
	}
}

export const callerFax = new CallerFax();

/** A fax of the example data, which the server does not know */
export function isExample(f: Fax): boolean {
	return f.id.startsWith('example-');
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
	if (f.remote_name) return f.remote_name;
	const known = f.remote_number ? caller.nameOf(f.remote_number, '') : '';
	if (known) return known;
	return f.remote_number ? formatPhone(f.remote_number) : t('fax.unknown_number');
}

/** A number in one form, so faxes to 030 23125 993 and from +49 30 23125993 group together */
export function numberKey(n: string): string {
	const d = n.replace(/[^\d+]/g, '');
	if (d.startsWith('+49')) return '0' + d.slice(3);
	if (d.startsWith('0049')) return '0' + d.slice(4);
	return d;
}

/** The fax is going out or coming in right now, or waits for its turn */
export function isLive(f: Fax, p: FaxProgress | undefined): boolean {
	if (p) return p.phase !== 'done' && p.phase !== 'failed';
	return f.status === 'queued' || f.status === 'sending' || f.status === 'receiving';
}

function kbit(bps: number): string {
	return formatNumber(bps / 1000, { maximumFractionDigits: 1 });
}

/** The one line that says where a fax stands, in plain words */
export function stateText(f: Fax, p: FaxProgress | undefined): string {
	if (p) {
		switch (p.phase) {
			case 'waiting':
				return t('caller.fax.progress.waiting');
			case 'dialling':
				return t('caller.fax.progress.dialling');
			case 'connected':
				return t('caller.fax.progress.connected');
			case 'pages':
				return p.pages
					? t(f.direction === 'in' ? 'caller.fax.progress.receiving_of' : 'caller.fax.progress.sending_of', {
							page: p.page,
							pages: p.pages,
							speed: kbit(p.rateBps)
						})
					: t('caller.fax.progress.receiving', { page: p.page, speed: kbit(p.rateBps) });
			case 'retry':
				return t('caller.fax.progress.retry', {
					reason: t(`caller.fax.reason.${p.reason}`),
					time: p.retryAt ? formatTime(p.retryAt) : '',
					attempt: p.attempt,
					attempts: p.attempts
				});
			case 'done':
				return t(f.direction === 'in' ? 'fax.status_received' : 'fax.status_sent');
			case 'failed':
				return t('caller.fax.progress.failed', { reason: t(`fax.error.${p.reason}`) });
		}
	}
	switch (f.status) {
		case 'queued':
			if (f.attempts > 0 && f.next_attempt_at)
				return t('caller.fax.progress.retry', {
					reason: t(`caller.fax.reason.${f.error || 'failed'}`),
					time: formatTime(f.next_attempt_at),
					attempt: f.attempts + 1,
					attempts: f.max_attempts
				});
			return t('caller.fax.progress.waiting');
		case 'sending':
			return t('fax.status_sending');
		case 'receiving':
			return t('fax.status_receiving');
		case 'failed':
			return t('caller.fax.progress.failed', { reason: t(`fax.error.${f.error || 'failed'}`) });
		case 'cancelled':
			return t('fax.status_cancelled');
		default:
			if (f.error === 'incomplete') return t('fax.error.incomplete');
			return '';
	}
}

/** How far the fax is, 0 to 1, for the meter of a live fax; null when nothing moves */
export function share(f: Fax, p: FaxProgress | undefined): number | null {
	if (!p || !isLive(f, p)) return null;
	if (p.phase === 'pages') return p.pages ? (p.page - 0.5) / p.pages : null;
	if (p.phase === 'connected') return 0.02;
	if (p.phase === 'dialling') return 0;
	return null;
}
