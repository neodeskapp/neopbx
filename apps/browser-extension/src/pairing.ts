/**
 * The pairing as the options page runs it (docs/apps.md): a random poll
 * secret, the server's code shown to the person, the approval page opened,
 * then polls until the person decided or the code ran out.
 */

import { pollPairing, startPairing, type Fetch, type Polled } from './api.ts';

export interface PairingDeps {
	fetch: Fetch;
	/** Random bytes (crypto.getRandomValues) */
	random(n: number): Uint8Array;
	/** Waits; resolves early when the signal aborts */
	sleep(ms: number, signal?: AbortSignal): Promise<void>;
	now(): number;
	/** The code is known: show it and open the approval page at url */
	onCode(code: string, url: string): void;
}

export type PairingResult =
	| { status: 'paired'; token: string; token_id: string; account: { username: string; name: string } }
	| { status: 'denied' | 'expired' | 'stopped' };

/** A poll secret: 32 random bytes as base64url (43 characters). */
export function pollSecret(random: (n: number) => Uint8Array): string {
	const bytes = random(32);
	let bin = '';
	for (const b of bytes) bin += String.fromCharCode(b);
	return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

/** The browser's name for the server's approval page: "Firefox (Linux)", "Edge (Windows)", else "Browser". */
export function clientName(userAgent: string): string {
	const browser = /Edg\//.test(userAgent)
		? 'Edge'
		: /Firefox\//.test(userAgent)
			? 'Firefox'
			: /OPR\//.test(userAgent)
				? 'Opera'
				: /Chrome\//.test(userAgent)
					? 'Chrome'
					: 'Browser';
	const os = /Windows/.test(userAgent)
		? 'Windows'
		: /Mac OS X/.test(userAgent)
			? 'macOS'
			: /Android/.test(userAgent)
				? 'Android'
				: /Linux/.test(userAgent)
					? 'Linux'
					: '';
	return os ? `${browser} (${os})` : browser;
}

/** Runs a pairing to its end. Errors of the server come through as ApiError. */
export async function pair(
	server: string,
	name: string,
	deps: PairingDeps,
	signal?: AbortSignal
): Promise<PairingResult> {
	const secret = pollSecret(deps.random);
	const started = await startPairing(deps.fetch, server, secret, name);
	deps.onCode(started.code, server + started.verification_path);
	const ends = Date.parse(started.expires_at);
	const every = Math.max(1, started.interval_seconds) * 1000;
	for (;;) {
		if (signal?.aborted) return { status: 'stopped' };
		await deps.sleep(every, signal);
		if (signal?.aborted) return { status: 'stopped' };
		const p: Polled = await pollPairing(deps.fetch, server, started.id, secret);
		if (p.status === 'delivered' && p.token && p.token_id && p.account)
			return { status: 'paired', token: p.token, token_id: p.token_id, account: p.account };
		if (p.status === 'denied' || p.status === 'expired') return { status: p.status };
		if (deps.now() > ends + every) return { status: 'expired' };
	}
}
