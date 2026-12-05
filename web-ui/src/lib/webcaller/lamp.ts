/**
 * The BLF lamp of a colleague: what the extension is doing, as a word and
 * a status tone, never by colour alone. A status the person set (do not
 * disturb, away) wins over an idle line.
 */

import type { PresenceEntry } from '#lib/api/presence.ts';

export type LampTone = 'good' | 'waiting' | 'neutral' | 'warning' | 'danger';

export interface Lamp {
	key: string;
	tone: LampTone;
	/** A call rings there now: a click picks it up */
	pickup: boolean;
}

export const LAMP_KEYS = {
	offline: 'webcaller.lamp.offline',
	free: 'webcaller.lamp.free',
	ringing: 'webcaller.lamp.ringing',
	busy: 'webcaller.lamp.busy',
	held: 'webcaller.lamp.held',
	dnd: 'webcaller.lamp.dnd',
	away: 'webcaller.lamp.away'
} as const;

export function lamp(e: Pick<PresenceEntry, 'line' | 'status' | 'ringing'>): Lamp {
	if (e.ringing || e.line === 'ringing') return { key: LAMP_KEYS.ringing, tone: 'warning', pickup: true };
	switch (e.line) {
		case 'in_call':
		case 'calling':
			return { key: LAMP_KEYS.busy, tone: 'danger', pickup: false };
		case 'on_hold':
			return { key: LAMP_KEYS.held, tone: 'danger', pickup: false };
		case 'offline':
			return { key: LAMP_KEYS.offline, tone: 'neutral', pickup: false };
	}
	if (e.status === 'dnd') return { key: LAMP_KEYS.dnd, tone: 'danger', pickup: false };
	if (e.status !== 'available') return { key: LAMP_KEYS.away, tone: 'waiting', pickup: false };
	return { key: LAMP_KEYS.free, tone: 'good', pickup: false };
}
