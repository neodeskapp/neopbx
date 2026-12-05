/**
 * The live calls page's logic without a DOM: applying the console's live
 * events (docs/live-events.md) to the list of calls up now, the order of
 * the list, the words of a call's state, and who may end a call.
 *
 * A message of type call.* carries the whole call; call.ended removes
 * it, every other call.* adds or replaces it. "resync" means messages
 * were left out: the page loads GET /api/calls/live again.
 */

import * as v from 'valibot';
import { LiveCall } from '#lib/api/calls.ts';

export type CallMap = ReadonlyMap<string, LiveCall>;

/** What a live event does to the list */
export type Applied =
	{ kind: 'changed'; calls: Map<string, LiveCall> } | { kind: 'resync' } | { kind: 'none' };

const CALL_TYPES = new Set([
	'call.started',
	'call.ringing',
	'call.answered',
	'call.held',
	'call.resumed',
	'call.changed',
	'call.transferred',
	'call.ended'
]);

/** Whether a console event is about the live calls (a call, the link, a resync) */
export function isCallEvent(event: { type: string }): boolean {
	return CALL_TYPES.has(event.type) || event.type === 'resync' || event.type === 'pbx.link';
}

/**
 * Apply one console event to the calls. A message whose call does not
 * read is ignored; the next resync or load puts the list right.
 */
export function applyEvent(calls: CallMap, event: Record<string, unknown> & { type: string }): Applied {
	if (event.type === 'resync' || event.type === 'pbx.link') return { kind: 'resync' };
	if (!CALL_TYPES.has(event.type)) return { kind: 'none' };
	const parsed = v.safeParse(LiveCall, event.call);
	if (!parsed.success) return { kind: 'none' };
	const call = parsed.output;
	const next = new Map(calls);
	if (event.type === 'call.ended' || call.state === 'ended') {
		if (!next.delete(call.id)) return { kind: 'none' };
	} else {
		next.set(call.id, call);
	}
	return { kind: 'changed', calls: next };
}

/** The calls, oldest first, as the list shows them */
export function ordered(calls: CallMap): LiveCall[] {
	return [...calls.values()].sort(
		(a, b) => a.started_at.localeCompare(b.started_at) || a.id.localeCompare(b.id)
	);
}

export function mapOf(list: readonly LiveCall[]): Map<string, LiveCall> {
	return new Map(list.map((c) => [c.id, c]));
}

/** A live call's state as a Status: its key and tone */
export function stateOf(c: LiveCall): { key: string; tone: string } {
	if (c.state === 'talking' && c.on_hold) return { key: 'live_calls.state_on_hold', tone: 'waiting' };
	switch (c.state) {
		case 'talking':
			return { key: 'live_calls.state_talking', tone: 'good' };
		case 'ringing':
			return { key: 'live_calls.state_ringing', tone: 'waiting' };
		case 'routing':
			return { key: 'live_calls.state_routing', tone: 'neutral' };
	}
	return { key: 'live_calls.state_ended', tone: 'neutral' };
}

/** The seconds a call has been up: since its answer when it was answered, else since its start */
export function runningSeconds(c: LiveCall, now: number): number {
	const since = Date.parse(c.answered_at ?? c.started_at);
	if (Number.isNaN(since)) return 0;
	return Math.max(0, Math.floor((now - since) / 1000));
}

/** One side as people read it: "Mira Novak (300)", or the number */
export function sideText(p: { name: string; extension: string; number: string }): {
	name: string;
	detail: string;
} {
	const name = p.name.trim();
	const ext = p.extension.trim();
	const number = p.number.trim();
	if (name) return { name, detail: ext || number };
	return { name: ext || number, detail: '' };
}

/**
 * Whether the person may end a call: one of their own (their extension
 * takes part), or any call of a department where they hold call.control.
 * The server decides; this only hides the action that would fail.
 */
export function mayHangUp(
	c: LiveCall,
	ownExtension: string,
	hasControlIn: (department: string) => boolean
): boolean {
	const own =
		ownExtension !== '' &&
		[c.from.extension_id, c.to.extension_id, c.answered_by?.extension_id ?? ''].includes(ownExtension);
	return own || hasControlIn(c.department_id);
}
