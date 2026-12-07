/**
 * Small helpers for how the caller shows people: initials in a hairline
 * circle and the presence mark of a colleague.
 */

import type { PresenceEntry } from '#lib/api/presence.ts';
import { lamp, LAMP_KEYS } from '#lib/webcaller/lamp.ts';

/**
 * Up to two initials: the first letters of the first two words that start
 * with a letter, titles with a dot ("Dr.") left out. "Lea Brandt" gives
 * "LB", "Praxis Dr. Albrecht" "PA", "+49 30 23125 417" nothing.
 */
export function initials(name: string): string {
	const words = name
		.trim()
		.split(/\s+/)
		.filter((w) => /^\p{L}/u.test(w) && !w.endsWith('.'));
	return words
		.slice(0, 2)
		.map((w) => [...w][0]?.toLocaleUpperCase() ?? '')
		.join('');
}

/**
 * The mark next to a colleague: lime only for available; the shape carries
 * the rest (a filled ink dot on a call, a ring when away, a ring with a
 * bar for do not disturb, a faint ring when offline).
 */
export type PresenceMarkKind = 'available' | 'busy' | 'away' | 'dnd' | 'offline';

export function presenceOf(e: Pick<PresenceEntry, 'line' | 'status' | 'ringing'>): {
	mark: PresenceMarkKind;
	key: string;
} {
	const l = lamp(e);
	switch (l.key) {
		case LAMP_KEYS.free:
			return { mark: 'available', key: l.key };
		case LAMP_KEYS.dnd:
			return { mark: 'dnd', key: l.key };
		case LAMP_KEYS.away:
			return { mark: 'away', key: l.key };
		case LAMP_KEYS.offline:
			return { mark: 'offline', key: l.key };
		default:
			return { mark: 'busy', key: l.key };
	}
}

/** The mark of one's own status as the status picker shows it */
export function statusMark(status: string): PresenceMarkKind {
	if (status === 'available') return 'available';
	if (status === 'dnd') return 'dnd';
	return 'away';
}
