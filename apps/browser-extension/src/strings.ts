/**
 * The extension's texts. They live in the server's language files
 * (neopbx-server/console/static/files/lang, keys extension.* and apps.*);
 * the build puts them into the extension, so it shows the browser's
 * language before it knows any server. German says du.
 */

/** Texts by language, then by key. */
export type Table = Record<string, Record<string, string>>;

/** The first of the browser's languages the table has: "de-AT" finds "de", "zh-TW" finds "zh-TW". */
export function pickLanguage(table: Table, wanted: readonly string[]): string {
	for (const w of wanted) {
		if (table[w]) return w;
		const base = w.split('-')[0]!;
		if (table[base]) return base;
	}
	return 'en';
}

export type T = (key: string, vars?: Record<string, string | number>) => string;

/** A translator for one language, with English and then the key itself as the fallback. */
export function translator(table: Table, lang: string): T {
	return (key, vars) => {
		let text = table[lang]?.[key] ?? table.en?.[key] ?? key;
		for (const [k, v] of Object.entries(vars ?? {})) text = text.split(`{${k}}`).join(String(v));
		return text;
	};
}

/** Fills the elements of a page that name a key: data-t for the text, data-t-label for aria-label, data-t-placeholder. */
export function applyTexts(root: ParentNode, t: T): void {
	for (const el of root.querySelectorAll<HTMLElement>('[data-t]')) el.textContent = t(el.dataset.t!);
	for (const el of root.querySelectorAll<HTMLElement>('[data-t-label]'))
		el.setAttribute('aria-label', t(el.dataset.tLabel!));
	for (const el of root.querySelectorAll<HTMLInputElement>('[data-t-placeholder]'))
		el.placeholder = t(el.dataset.tPlaceholder!);
}
