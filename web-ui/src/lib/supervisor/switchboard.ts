/**
 * The switchboard's logic without DOM: which extensions a search keeps,
 * how a call reads on an extension's row, and what dropping a call on an
 * extension does (a waiting call is diverted, a call an extension talks in
 * is transferred).
 */

import type { SwitchboardCall, SwitchboardExtension, SwitchboardWaiting } from '#lib/api/supervisor.ts';

/** The extensions a search keeps: name or number contain it */
export function filterExtensions(
	list: readonly SwitchboardExtension[],
	query: string
): SwitchboardExtension[] {
	const q = query.trim().toLowerCase();
	const sorted = [...list].sort(
		(a, b) => a.number.length - b.number.length || a.number.localeCompare(b.number)
	);
	if (!q) return sorted;
	return sorted.filter((x) => x.name.toLowerCase().includes(q) || x.number.includes(q));
}

/** How long since a time, in whole seconds, never below zero */
export function secondsSince(at: string, now: number): number {
	const t = Date.parse(at);
	return Number.isNaN(t) ? 0 : Math.max(0, Math.floor((now - t) / 1000));
}

/** Who a party is in words: the name, else the number */
export function who(p: { name: string; number: string }): string {
	return p.name || p.number;
}

/** A call on an extension's row as a sentence key and its values */
export function callLine(
	c: SwitchboardCall,
	now: number
): { key: string; values: { name: string; seconds: number } } {
	const values = { name: who(c.peer), seconds: secondsSince(c.since, now) };
	if (c.on_hold) return { key: 'switchboard.call_held', values };
	if (c.state === 'ringing' || c.state === 'routing') return { key: 'switchboard.call_ringing', values };
	return { key: 'switchboard.call_talking', values };
}

/** A call a person picked up with the mouse or the keyboard, to drop on an extension */
export type Picked =
	| { kind: 'waiting'; callId: string; label: string }
	| { kind: 'talking'; callId: string; label: string; partyExtensionId: string };

/** What dropping a picked call on an extension does */
export type Drop =
	| { action: 'divert'; callId: string; number: string }
	| { action: 'transfer'; callId: string; extensionId: string; number: string }
	| { action: 'none' };

export function dropOn(picked: Picked | null, target: SwitchboardExtension): Drop {
	if (!picked) return { action: 'none' };
	if (picked.kind === 'waiting') return { action: 'divert', callId: picked.callId, number: target.number };
	if (picked.partyExtensionId === target.extension_id) return { action: 'none' };
	return {
		action: 'transfer',
		callId: picked.callId,
		extensionId: picked.partyExtensionId,
		number: target.number
	};
}

/** The picked call of a waiting call */
export function pickWaiting(w: SwitchboardWaiting): Picked {
	return { kind: 'waiting', callId: w.call_id, label: who(w.from) };
}

/** The picked call of a call an extension talks in */
export function pickTalking(x: SwitchboardExtension, c: SwitchboardCall): Picked {
	return { kind: 'talking', callId: c.call_id, label: who(c.peer), partyExtensionId: x.extension_id };
}

/** The drag data type the switchboard uses, so other drops are ignored */
export const DRAG_TYPE = 'application/x-neopbx-call';

export function encodePicked(p: Picked): string {
	return JSON.stringify(p);
}

export function decodePicked(s: string): Picked | null {
	try {
		const p = JSON.parse(s) as Picked;
		if (p && (p.kind === 'waiting' || p.kind === 'talking') && typeof p.callId === 'string') return p;
	} catch {
		// not ours
	}
	return null;
}
