/**
 * What the dial pad offers while people type: up to three matches from the
 * colleagues, the phonebooks (searched on the server) and the recent calls,
 * the best first; Enter calls the best one. Digits match numbers,
 * extensions and names spelled on the keys (T9: "5327" finds Lea); letters
 * typed on a keyboard match names. A person found in several places counts
 * once, by number.
 */

import type { PhonebookEntry } from '#lib/api/phonebook.ts';
import type { PresenceEntry } from '#lib/api/presence.ts';
import { matchDigits } from '#lib/webcaller/dial.ts';

export interface RecentParty {
	name: string;
	number: string;
}

export interface DialMatch {
	key: string;
	name: string;
	/** What a call dials */
	number: string;
	/** The colleague, for the presence mark */
	colleague: PresenceEntry | null;
	score: number;
}

const T9: Record<string, string> = {};
for (const [digit, letters] of Object.entries({
	'2': 'abcäà',
	'3': 'defé',
	'4': 'ghi',
	'5': 'jkl',
	'6': 'mnoö',
	'7': 'pqrsß',
	'8': 'tuvü',
	'9': 'wxyz'
}))
	for (const l of letters) T9[l] = digit;

/** A word as its keys on the pad: "Lea" is "532" */
export function t9(word: string): string {
	return [...word.toLowerCase()].map((c) => T9[c] ?? '').join('');
}

function nameScore(name: string, q: string): number {
	const n = name.toLowerCase();
	if (n.startsWith(q)) return 90;
	if (n.split(/\s+/).some((w) => w.startsWith(q))) return 80;
	if (q.length > 1 && n.includes(q)) return 50;
	return 0;
}

function numberScore(number: string, typed: string, extension: boolean): number {
	const raw = typed.replace(/[^0-9]/g, '');
	const d = matchDigits(typed);
	if (!raw) return 0;
	const n = number.replace(/[^0-9]/g, '');
	const nat = matchDigits(number);
	if (n === raw || (d.length > 4 && nat === d)) return 100;
	if (extension && n.startsWith(raw)) return 85;
	if (d.length > 1 && nat.startsWith(d)) return 70;
	if (raw.length > 2 && nat.includes(d)) return 40;
	return 0;
}

function t9Score(name: string, typed: string): number {
	if (!/^[0-9]{2,}$/.test(typed)) return 0;
	return name.split(/\s+/).some((w) => t9(w).startsWith(typed)) ? 60 : 0;
}

/** The matches of what was typed, best first, at most `limit` */
export function dialMatches(
	typed: string,
	sources: {
		colleagues: readonly PresenceEntry[];
		entries: readonly PhonebookEntry[];
		recents: readonly RecentParty[];
	},
	limit = 3
): DialMatch[] {
	const q = typed.trim().toLowerCase();
	if (!q) return [];
	const letters = /\p{L}/u.test(q);
	const recentBonus = (number: string) => {
		const i = sources.recents.findIndex((r) => r.number && matchDigits(r.number) === matchDigits(number));
		return i < 0 ? 0 : Math.max(0, 6 - i * 0.5);
	};
	const score = (name: string, number: string, extension: boolean) => {
		if (letters) return nameScore(name, q);
		return Math.max(numberScore(number, q, extension), t9Score(name, q));
	};
	const found = new Map<string, DialMatch>();
	const add = (m: DialMatch) => {
		const id = matchDigits(m.number) || m.key;
		const had = found.get(id);
		if (!had || had.score < m.score) found.set(id, m);
	};
	for (const c of sources.colleagues) {
		const s = score(c.name, c.number, true);
		if (s)
			add({
				key: 'x' + c.extension_id,
				name: c.name,
				number: c.number,
				colleague: c,
				score: s + recentBonus(c.number)
			});
	}
	for (const e of sources.entries) {
		for (const n of e.numbers.filter((x) => x.kind !== 'fax')) {
			const s = Math.max(score(e.display_name, n.number, false), letters ? nameScore(e.company, q) : 0);
			if (s)
				add({
					key: `p${e.id}-${n.kind}`,
					name: e.display_name || e.company,
					number: n.number,
					colleague: null,
					score: s + recentBonus(n.number) - 1
				});
		}
	}
	for (const [i, r] of sources.recents.entries()) {
		if (!r.name || !r.number) continue;
		const s = score(r.name, r.number, false);
		if (s)
			add({
				key: `r${i}`,
				name: r.name,
				number: r.number,
				colleague: null,
				score: s + recentBonus(r.number) - 2
			});
	}
	return [...found.values()]
		.sort((a, b) => b.score - a.score || a.name.localeCompare(b.name))
		.slice(0, limit);
}
