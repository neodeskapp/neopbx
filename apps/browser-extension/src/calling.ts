/**
 * Placing a call from wherever the person asked (a link on a page, the
 * context menu, the popup), with the sentence that says what happened.
 */

import { ApiError, placeCall, UNREACHABLE, type Fetch } from './api.ts';
import { load, save, type Stored } from './storage.ts';
import type { T } from './strings.ts';

export interface CallOutcome {
	ok: boolean;
	text: string;
}

/** The sentence for a failed request: the server's own, or why the server could not be asked. */
export function failureText(err: unknown, t: T): string {
	if (err instanceof ApiError) {
		if (err.code === UNREACHABLE) return t('apps.err_unreachable');
		if (err.message) return err.message;
	}
	return t('extension.call_failed');
}

export async function callNumber(
	number: string,
	t: T,
	f: Fetch = fetch,
	read: () => Promise<Stored> = load,
	write: (v: Partial<Stored>) => Promise<void> = save
): Promise<CallOutcome> {
	const s = await read();
	if (!s.server || !s.token) return { ok: false, text: t('extension.not_paired') };
	try {
		await placeCall(f, s.server, s.token, number, s.device_id);
		return { ok: true, text: t('extension.calling', { number }) };
	} catch (err) {
		if (err instanceof ApiError && err.status === 401) {
			await write({ token_ended: true });
			return { ok: false, text: t('extension.token_ended') };
		}
		return { ok: false, text: failureText(err, t) };
	}
}
