/**
 * The one list of settings: every setting with the element that shows it.
 * The search on the Settings page and the search in the top bar (Ctrl K)
 * both read it; other words for a setting are in search-terms.ts. Add a
 * row here when a page of settings gains a setting, so the search finds it.
 *
 * Each entry: place (a tab or page of tabs.ts), element id it jumps to,
 * label key, section key, up to two hint keys (searched too), and what a
 * person needs to see it: '' for everyone who may open the place, a
 * permission, or 'owner'.
 */

export type IndexRow = readonly [
	place: string,
	id: string,
	label: string,
	section: string,
	hints: readonly string[],
	need: string
];

export const SEARCH_INDEX: readonly IndexRow[] = [];

/**
 * Element ids of a place that are no settings of their own (forms, section
 * headings), by place, space separated: links to them find the place too.
 */
export const TAB_IDS: Readonly<Record<string, string>> = {};
