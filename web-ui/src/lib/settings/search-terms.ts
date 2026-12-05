/**
 * Other words people type for a setting, in English and German, whatever
 * language the console shows. The search looks at them next to the
 * setting's label, section and hints in the console language
 * (search-index.ts). They are never shown, so they need no translation;
 * other languages find settings by their translated labels.
 *
 * Keyed by place (words for every setting on it) and by element id (words
 * for that setting).
 */

export const TAB_TERMS: Readonly<Record<string, string>> = {
	account: 'account profile my own konto profil mein eigenes'
};

export const TERMS: Readonly<Record<string, string>> = {};
