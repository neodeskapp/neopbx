/**
 * The prompt items of a component as rows the panel edits, and back: a
 * row is a kind (a prompt of the catalogue, a text for text to speech, a
 * recording) with its value, and for a prompt its placeholders written as
 * "name = expression" pairs separated by semicolons.
 */

export interface ItemRow {
	kind: 'prompt' | 'text' | 'recording';
	value: string;
	vars: string;
}

export interface Item {
	prompt?: string;
	vars?: Record<string, string>;
	text?: string;
	recording?: string;
}

/** Reads "key = '1'; count = tries + 1" into its pairs; a piece without = is left out */
export function parseVars(text: string): Record<string, string> {
	const out: Record<string, string> = {};
	let depth = 0;
	let quote = '';
	let piece = '';
	const flush = () => {
		const at = piece.indexOf('=');
		if (at > 0) {
			const name = piece.slice(0, at).trim();
			const expr = piece.slice(at + 1).trim();
			if (/^[a-z][a-z0-9_]*$/.test(name) && expr) out[name] = expr;
		}
		piece = '';
	};
	for (let i = 0; i < text.length; i++) {
		const c = text.charAt(i);
		if (quote) {
			if (c === '\\' && i + 1 < text.length) {
				piece += c + text[++i];
				continue;
			}
			if (c === quote) quote = '';
		} else if (c === "'" || c === '"') quote = c;
		else if (c === '(') depth++;
		else if (c === ')') depth = Math.max(0, depth - 1);
		else if (c === ';' && depth === 0) {
			flush();
			continue;
		}
		piece += c;
	}
	flush();
	return out;
}

/** Writes placeholders back as text, in name order */
export function varsText(vars: Record<string, string> | undefined): string {
	if (!vars) return '';
	return Object.keys(vars)
		.sort()
		.map((k) => `${k} = ${vars[k]}`)
		.join('; ');
}

/** The items of a component from the panel's rows */
export function itemsFromRows(rows: readonly ItemRow[]): Item[] {
	return rows.map((r) => {
		switch (r.kind) {
			case 'text':
				return { text: r.value };
			case 'recording':
				return { recording: r.value };
			default: {
				const vars = parseVars(r.vars);
				return Object.keys(vars).length ? { prompt: r.value, vars } : { prompt: r.value };
			}
		}
	});
}
