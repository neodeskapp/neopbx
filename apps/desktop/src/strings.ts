/**
 * The app's texts: keys desktop.* and apps.* of the server's language
 * files, built into the app (build.ts), in the system's language.
 * German says du.
 */

export type Table = Record<string, Record<string, string>>;

/** The first of the system's languages the table has: "de-AT" finds "de". */
export function pickLanguage(table: Table, wanted: readonly string[]): string {
	for (const w of wanted) {
		if (table[w]) return w;
		const base = w.split(/[-_]/)[0]!;
		if (table[base]) return base;
	}
	return 'en';
}

export type T = (key: string, vars?: Record<string, string | number>) => string;

export function translator(table: Table, lang: string): T {
	return (key, vars) => {
		let text = table[lang]?.[key] ?? table.en?.[key] ?? key;
		for (const [k, v] of Object.entries(vars ?? {})) text = text.split(`{${k}}`).join(String(v));
		return text;
	};
}

/** Languages written right to left. */
export const RTL = new Set(['ar']);
