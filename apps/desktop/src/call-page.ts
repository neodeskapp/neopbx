/**
 * Decides when to open the configured call page (a CRM or ticket URL with
 * {number}): either when a call starts ringing or once it is answered (#528).
 * Tracks opened call ids per phone system so each call opens at most once.
 */

import type { RingingCall } from './bridge.ts';
import { safeCallPageUrl, type CallPageTrigger } from './config.ts';

export interface CallPageState {
	in_call: boolean;
	ringing: readonly RingingCall[];
	active_calls?: readonly RingingCall[];
}

interface TrackedCall {
	call_id: string;
	number: string;
}

export class CallPageTracker {
	private readonly opened = new Set<string>();
	private readonly lastRinging = new Map<string, Map<string, TrackedCall>>();
	private readonly wasInCall = new Map<string, boolean>();
	private readonly answeredFromDesktop = new Map<string, TrackedCall>();

	private key(systemId: string, callId: string): string {
		return `${systemId}:${callId}`;
	}

	/** Records that the user clicked Answer in the desktop UI for a ringing call. */
	markDesktopAnswered(systemId: string, callId: string): void {
		const call = this.lastRinging.get(systemId)?.get(callId);
		if (call) this.answeredFromDesktop.set(this.key(systemId, callId), call);
	}

	/** Removes all tracking state for a removed phone system. */
	clearSystem(systemId: string): void {
		const prefix = `${systemId}:`;
		for (const k of [...this.opened]) if (k.startsWith(prefix)) this.opened.delete(k);
		for (const k of [...this.answeredFromDesktop.keys()])
			if (k.startsWith(prefix)) this.answeredFromDesktop.delete(k);
		this.lastRinging.delete(systemId);
		this.wasInCall.delete(systemId);
	}

	/**
	 * Processes a validated state report from one phone system and returns the
	 * validated URLs to open in the default browser.
	 */
	urlsToOpen(
		systemId: string,
		state: CallPageState,
		template: string,
		trigger: CallPageTrigger
	): string[] {
		const activeCalls = state.active_calls ?? [];
		const currentRinging = new Map<string, TrackedCall>();
		for (const r of state.ringing) currentRinging.set(r.call_id, { call_id: r.call_id, number: r.number });

		const prevRinging = this.lastRinging.get(systemId) ?? new Map<string, TrackedCall>();
		const prevInCall = this.wasInCall.get(systemId) ?? false;

		const liveIds = new Set<string>();
		for (const r of state.ringing) liveIds.add(this.key(systemId, r.call_id));
		for (const a of activeCalls) liveIds.add(this.key(systemId, a.call_id));

		const toOpen: string[] = [];
		const tryOpen = (callId: string, number: string) => {
			if (!template || !number) return;
			const k = this.key(systemId, callId);
			if (this.opened.has(k)) return;
			const url = safeCallPageUrl(template, number);
			if (!url) return;
			this.opened.add(k);
			toOpen.push(url);
		};

		if (trigger === 'ringing') {
			for (const r of state.ringing) tryOpen(r.call_id, r.number);
		} else if (state.active_calls !== undefined) {
			// Explicit answered calls from the web caller bridge
			for (const a of activeCalls) tryOpen(a.call_id, a.number);
		} else if (state.in_call) {
			// Fallback for callers that report ringing + in_call without active_calls
			for (const [k, call] of [...this.answeredFromDesktop.entries()]) {
				if (k.startsWith(`${systemId}:`)) {
					tryOpen(call.call_id, call.number);
					this.answeredFromDesktop.delete(k);
				}
			}
			if (!prevInCall && prevRinging.size === 1) {
				const [sole] = prevRinging.values();
				if (sole && !currentRinging.has(sole.call_id)) tryOpen(sole.call_id, sole.number);
			}
		}

		// Clean up ids that are no longer live
		const prefix = `${systemId}:`;
		for (const k of [...this.opened]) {
			if (!k.startsWith(prefix)) continue;
			if (state.active_calls !== undefined || trigger === 'ringing') {
				if (!liveIds.has(k)) this.opened.delete(k);
			} else if (!state.in_call && !liveIds.has(k)) {
				this.opened.delete(k);
			}
		}
		if (!state.in_call && currentRinging.size === 0) {
			for (const k of [...this.answeredFromDesktop.keys()]) {
				if (k.startsWith(prefix)) this.answeredFromDesktop.delete(k);
			}
		}

		this.lastRinging.set(systemId, currentRinging);
		this.wasInCall.set(systemId, state.in_call);
		return toOpen;
	}
}
