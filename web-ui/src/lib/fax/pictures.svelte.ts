/**
 * The page pictures of the fax that is open, held in memory while it is
 * open. The server sends them with no-store, so the browser keeps no copy
 * for the next person on the computer; this store keeps each picture once
 * for as long as the fax is open, so moving through the pages fetches
 * nothing twice, and the reader asks for the neighbours of the page in
 * view ahead of time. Opening another fax lets go of the pictures of the
 * one before.
 */

import { pageURL } from '#lib/api/fax.ts';

/** The widths the server draws at (fax/pages.go): a width is asked at the next step up */
const STEPS = [160, 320, 640, 1200, 1728];

export function stepFor(px: number): number {
	return STEPS.find((s) => px <= s) ?? 1728;
}

class FaxPictures {
	/** Object URLs by fax, page and width */
	urls = $state<Record<string, string>>({});
	private faxId = '';
	private pending = new Map<string, Promise<void>>();
	/** The fetches on their way, stopped when their fax goes (a deleted fax has no pages to ask for) */
	private aborts = new Map<string, AbortController>();

	private key(id: string, page: number, width: number): string {
		return `${id}/${page}/${width}`;
	}

	/** The picture's address once it is here */
	url(id: string, page: number, width: number): string | undefined {
		return this.urls[this.key(id, page, stepFor(width))];
	}

	/** Fetches a picture once; another fax lets go of the one before */
	load(id: string, page: number, width: number): Promise<void> {
		if (id !== this.faxId) this.forget(id);
		const w = stepFor(width);
		const key = this.key(id, page, w);
		if (this.urls[key]) return Promise.resolve();
		const going = this.pending.get(key);
		if (going) return going;
		const abort = new AbortController();
		this.aborts.set(key, abort);
		const p = fetch(pageURL(id, page, w), {
			credentials: 'same-origin',
			headers: { 'X-NeoPBX-Background': '1' },
			signal: abort.signal
		})
			.then(async (res) => {
				if (!res.ok || id !== this.faxId) return;
				this.urls = { ...this.urls, [key]: URL.createObjectURL(await res.blob()) };
			})
			.catch(() => undefined)
			.finally(() => {
				this.pending.delete(key);
				this.aborts.delete(key);
			});
		this.pending.set(key, p);
		return p;
	}

	/** Lets go of every picture but those of a fax */
	forget(keep = ''): void {
		if (keep && keep === this.faxId) return;
		const kept: Record<string, string> = {};
		for (const [key, url] of Object.entries(this.urls)) {
			if (keep && key.startsWith(keep + '/')) kept[key] = url;
			else URL.revokeObjectURL(url);
		}
		this.urls = kept;
		this.faxId = keep;
		for (const [key, abort] of this.aborts) if (!keep || !key.startsWith(keep + '/')) abort.abort();
		this.pending.clear();
	}
}

export const faxPictures = new FaxPictures();
