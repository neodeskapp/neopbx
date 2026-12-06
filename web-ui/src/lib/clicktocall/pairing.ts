/**
 * The click to call page's logic without DOM: the code people type, and
 * which API tokens are paired browser extensions.
 */

import type { Token } from '#lib/api/tokens.ts';
import { tokenState } from '#lib/people/people.ts';

/** The letters a code is made of (the server's alphabet: no vowels, no look-alikes). */
export const CODE_LETTERS = 'BCDFGHJKLMNPQRSTVWXZ';

/**
 * The code field's value as people type it: capitals, the letters of
 * the alphabet only, a dash after the fourth, at most eight letters.
 */
export function typedCode(raw: string): string {
	const letters = [...raw.toUpperCase()].filter((c) => CODE_LETTERS.includes(c)).slice(0, 8);
	const text = letters.join('');
	return text.length > 4 ? `${text.slice(0, 4)}-${text.slice(4)}` : text;
}

/** Whether the field holds a whole code. */
export function isWholeCode(value: string): boolean {
	return /^[BCDFGHJKLMNPQRSTVWXZ]{4}-[BCDFGHJKLMNPQRSTVWXZ]{4}$/.test(value);
}

/** The browser extensions of a list of one's own tokens that still work. */
export function pairedBrowsers(tokens: readonly Token[], now: number): Token[] {
	return tokens.filter((t) => t.purpose === 'click_to_call' && tokenState(t, now) === 'active');
}

/** The browser's name in a token's name: "Click to call: Firefox on Linux" gives "Firefox on Linux". */
export function browserName(token: Pick<Token, 'name'>): string {
	const i = token.name.indexOf(': ');
	return i >= 0 ? token.name.slice(i + 2) : token.name;
}
