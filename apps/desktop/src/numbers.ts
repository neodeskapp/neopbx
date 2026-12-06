/**
 * Numbers that come from outside the web caller: a tel: or callto: link
 * the system hands the app, and the text of the selection or the
 * clipboard when the shortcut is pressed.
 */

const NUMBER = /^\+?[0-9*#]{1,32}$/;

/** What people write numbers with goes; null when what is left is no number. */
export function cleanNumber(text: string): string | null {
	let t = text.trim();
	// "+49 (0)30 ...": the national prefix in parentheses is not dialled
	t = t.replace(/^(\+\d{1,3})\s*\(0\)/, '$1');
	t = t.replace(/[\s ()./-]/g, '');
	return NUMBER.test(t) ? t : null;
}

/** The number of a tel: or callto: link ("tel:+49-30-23125000", "callto://202"), or null. */
export function numberOfLink(link: string): string | null {
	const m = /^(tel|callto):(?:\/\/)?([^?;#]*)/i.exec(link.trim());
	if (!m) return null;
	let raw: string;
	try {
		raw = decodeURIComponent(m[2]!);
	} catch {
		return null;
	}
	return cleanNumber(raw);
}

/** The phone link among the arguments the system started the app with, or null. */
export function linkInArgs(argv: readonly string[]): string | null {
	return argv.find((a) => /^(tel|callto):/i.test(a)) ?? null;
}

/**
 * The number in a selected text: the whole selection when it is a number,
 * else the first run in it that reads as one (at least three digits).
 */
export function numberInText(text: string): string | null {
	const t = text.trim();
	if (!t || t.length > 200) return null;
	const whole = /^(tel|callto):/i.test(t) ? numberOfLink(t) : cleanNumber(t);
	if (whole) return whole;
	for (const m of t.matchAll(/\+?\(?\d[\d\s ()./-]{1,30}\d/g)) {
		const n = cleanNumber(m[0]);
		if (n && n.replace(/\D/g, '').length >= 3) return n;
	}
	return null;
}
