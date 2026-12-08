/**
 * Add a person without DOM: the username the sheet suggests.
 */

/** Letters and digits of a word, without accents, lower case */
function plain(word: string): string {
	return word
		.normalize('NFKD')
		.replace(/[̀-ͯ]/g, '')
		.toLowerCase()
		.replace(/ß/g, 'ss')
		.replace(/[^a-z0-9]+/g, '');
}

/**
 * The username for a new person: the part of the address before @, else
 * first.last from the name, in plain letters; '' when there is neither.
 */
export function suggestUsername(email: string, first: string, last: string): string {
	const local = email.trim().split('@')[0] ?? '';
	if (email.includes('@') && local) {
		const cleaned = local.toLowerCase().replace(/[^a-z0-9._-]+/g, '');
		if (cleaned) return cleaned.slice(0, 64);
	}
	const parts = [first, last].map(plain).filter(Boolean);
	return parts.join('.').slice(0, 64);
}
