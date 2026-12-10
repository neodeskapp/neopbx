/**
 * The printouts waiting to go out as faxes, in memory only. The window
 * shows one at a time. A printout that arrives while the window is open
 * waits behind it, because two printouts are usually two faxes (two
 * letters, two recipients); the window says so and offers to add its pages
 * to the fax on screen, for a document printed in parts. Sent and cancelled
 * printouts are gone, and nothing is written to disk.
 */

import type { FaxPage } from './fax-page.ts';

export interface Printout {
	id: string;
	/** The document's name as the program printed it */
	name: string;
	pages: FaxPage[];
	receivedAt: number;
}

/** At most this many pages wait in all, so a runaway program cannot fill the memory. */
export const MAX_WAITING_PAGES = 1000;

export class FaxQueue {
	current: Printout | null = null;
	readonly waiting: Printout[] = [];

	/** All pages held. */
	pageCount(): number {
		return (this.current?.pages.length ?? 0) + this.waiting.reduce((n, p) => n + p.pages.length, 0);
	}

	/** Takes a printout: shown at once when nothing is on screen, else it waits. Refused when the pages would pass the limit. */
	add(p: Printout): 'shown' | 'waiting' | 'refused' {
		if (this.pageCount() + p.pages.length > MAX_WAITING_PAGES) return 'refused';
		if (!this.current) {
			this.current = p;
			return 'shown';
		}
		this.waiting.push(p);
		return 'waiting';
	}

	/** Adds the next waiting printout's pages to the one on screen. maxPages is the most a fax may have. */
	joinNext(maxPages: number): 'joined' | 'none' | 'too_many_pages' {
		const next = this.waiting[0];
		if (!this.current || !next) return 'none';
		if (this.current.pages.length + next.pages.length > maxPages) return 'too_many_pages';
		this.waiting.shift();
		this.current = { ...this.current, pages: [...this.current.pages, ...next.pages] };
		return 'joined';
	}

	/** The printout on screen is sent or cancelled: the next one comes up. */
	finishCurrent(id: string): Printout | null {
		if (this.current?.id !== id) return this.current;
		this.current = this.waiting.shift() ?? null;
		return this.current;
	}

	/** Drops everything, as when the printer is turned off. */
	clear(): void {
		this.current = null;
		this.waiting.length = 0;
	}
}
