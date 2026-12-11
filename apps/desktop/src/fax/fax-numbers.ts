/**
 * The checks of a fax number before it goes to the server, the same the
 * server makes first (neopbx-server/fax/send.go, normalDial and Submit):
 * digits, * and #, a + only in front, the separators people type (spaces,
 * - ( ) / .), and between 2 and 32 characters left. Whether the number may
 * be dialled (emergency numbers, outbound rules, barring) only the server
 * knows; its answer is shown as it comes.
 */

/** The number as the server dials it, "" when it has a character the server refuses. */
export function normalDial(input: string): string {
	let out = '';
	const s = input.trim();
	for (let i = 0; i < s.length; i++) {
		const c = s[i]!;
		if ((c >= '0' && c <= '9') || c === '*' || c === '#') out += c;
		else if (c === '+' && i === 0) out += c;
		else if (c === ' ' || c === '-' || c === '(' || c === ')' || c === '/' || c === '.') continue;
		else return '';
	}
	return out;
}

export type NumberCheck = { ok: true; number: string } | { ok: false; reason: 'empty' | 'characters' | 'length' };

/** The sentence of each refusal, named literally for the language check. */
export const NUMBER_ERROR_KEY = {
	empty: 'desktop.fax_number_empty',
	characters: 'desktop.fax_number_characters',
	length: 'desktop.fax_number_length'
} as const;

/** Checks a typed or pasted number. */
export function checkFaxNumber(input: string): NumberCheck {
	if (!input.trim()) return { ok: false, reason: 'empty' };
	const n = normalDial(input);
	if (!n) return { ok: false, reason: 'characters' };
	if (n.length < 2 || n.length > 32) return { ok: false, reason: 'length' };
	return { ok: true, number: n };
}

/** The pasted text's number: tel: and fax: links and "Fax: +49 30 ..." lines give their number. */
export function numberFromPaste(text: string): string {
	const t = text.trim().slice(0, 200);
	const link = /^(?:tel|fax|callto):(\S+)$/i.exec(t);
	if (link) return decodeURIComponent(link[1]!).split(/[;?]/)[0]!.trim();
	const m = /\+?\(?\d[\d\s\-()/.]{1,40}\d/.exec(t);
	return m ? m[0].trim() : t;
}
