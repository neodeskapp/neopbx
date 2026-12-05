/**
 * Sign in as (read-only): an admin views the console as an account with
 * fewer rights. The server decides who may view whom, refuses every write
 * and every read of a secret while it lasts, and ends it after 15 minutes
 * (30 once made longer).
 *
 * The browser keeps the admin's own session; the impersonation is a second
 * cookie. Starting and stopping reload the console, and the other tabs of
 * the browser load again too (they share the cookies). The shell needs
 * only the end of it: the banner's Extend and Stop.
 */

import * as v from 'valibot';
import { api, wrapped, Ok, TimeMsOr0 } from './client.ts';

export const ImpersonationStatus = v.object({
	active: v.boolean(),
	username: v.string(),
	admin_username: v.string(),
	reason: v.string(),
	started_at: TimeMsOr0,
	expires_at: TimeMsOr0,
	can_extend: v.boolean()
});
export type ImpersonationStatus = v.InferOutput<typeof ImpersonationStatus>;

/**
 * Starts viewing the console as the account (account.impersonate, an
 * account the admin may manage, a reason). Needs a step-up: the caller
 * wraps it in withStepUp.
 */
export function startImpersonation(userId: string, reason: string): Promise<ImpersonationStatus> {
	return api(wrapped(ImpersonationStatus), '/api/impersonation/start', {
		method: 'POST',
		body: { user_id: userId, reason }
	});
}

/** 15 minutes more, once */
export function extendImpersonation(): Promise<ImpersonationStatus> {
	return api(wrapped(ImpersonationStatus), '/api/impersonation/extend', { method: 'POST' });
}

/** Back to the admin's own session */
export function stopImpersonation(): Promise<unknown> {
	return api(Ok, '/api/impersonation/stop', { method: 'POST' });
}

/* ── The other tabs of the browser share the cookies: they load again ── */

const CHANNEL = 'neopbx-impersonation';

/**
 * This tab's id: a channel also delivers to the other channel objects of
 * the same tab, and the tab that started or stopped goes to its own page
 * instead of loading the old one again
 */
const TAB = Math.random().toString(36).slice(2);

/** Tell the other tabs that this browser started or stopped viewing as someone */
export function announceImpersonationChange(): void {
	try {
		const ch = new BroadcastChannel(CHANNEL);
		ch.postMessage({ type: 'changed', tab: TAB });
		ch.close();
	} catch {
		/* no BroadcastChannel: the other tabs find out at their next request */
	}
}

/** Load again when another tab started or stopped; returns the stop function */
export function onImpersonationChange(reload: () => void): () => void {
	try {
		const ch = new BroadcastChannel(CHANNEL);
		ch.onmessage = (e: MessageEvent<{ tab?: string }>) => {
			if (e.data?.tab !== TAB) reload();
		};
		return () => ch.close();
	} catch {
		return () => {};
	}
}
