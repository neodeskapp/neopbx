/** What the fax window shows and sends back (pages/fax.ts and fax-service.ts). */

import type { FaxNumberSuggestion } from './fax-client.ts';

export type SystemFaxState = 'loading' | 'ready' | 'signed-out' | 'no-box' | 'offline';

export interface FaxSystemView {
	id: string;
	name: string;
	state: SystemFaxState;
	boxes: { id: string; name: string; fax_number: string }[];
	maxPages: number;
	maxBytes: number;
}

export interface FaxWindowView {
	printoutId: string;
	name: string;
	/** Previews of the pages, neopbx-app://pages/fax-pages/<token>.png */
	pages: string[];
	/** Printouts waiting behind this one */
	waiting: number;
	/** The next waiting printout's pages */
	waitingPages: number;
	systems: FaxSystemView[];
	systemId: string;
	boxId: string;
	recent: FaxNumberSuggestion[];
	/** The size of the fax in bytes, as it goes to the server */
	bytes: number;
}

export interface FaxSendRequest {
	printoutId: string;
	systemId: string;
	boxId: string;
	number: string;
	cover: string;
}

export type FaxSendResult =
	| { ok: true }
	| { ok: false; field?: 'number' | 'box' | 'system'; message: string; signIn?: boolean };

export const readSendRequest = (v: unknown): FaxSendRequest | null => {
	if (!v || typeof v !== 'object') return null;
	const o = v as Record<string, unknown>;
	const s = (k: string, max: number) => (typeof o[k] === 'string' && (o[k] as string).length <= max ? (o[k] as string) : null);
	const printoutId = s('printoutId', 64);
	const systemId = s('systemId', 64);
	const boxId = s('boxId', 20);
	const number = s('number', 200);
	const cover = s('cover', 4000);
	if (printoutId === null || systemId === null || boxId === null || number === null || cover === null) return null;
	return { printoutId, systemId, boxId, number, cover };
};

/**
 * The sentence of a ready printer. CUPS keeps printouts in its queue while
 * the app is closed; Windows writes each one into the same file, so there
 * a second printout made while the app is closed replaces the first.
 */
export const faxReadyKey = (platform: string): 'desktop.fax_state_ready' | 'desktop.fax_state_ready_open' =>
	/^win/i.test(platform) ? 'desktop.fax_state_ready_open' : 'desktop.fax_state_ready';

/** The printer's state, for the settings: one sentence and, where it helps, one action. */
export type FaxPrinterStatus =
	| { state: 'ready'; name: string }
	| { state: 'stuck'; name: string }
	| { state: 'missing' | 'needs-admin' | 'no-spooler' | 'signed-out' | 'off' | 'policy-off' | 'busy' }
	| { state: 'failed'; message: string };
