/**
 * Pure navigation helpers for the Rail shell, built solely from the areas,
 * entries and tabs the server sent in bootstrap `nav`. Tested without a DOM.
 *
 * The shell never adds or hides pages: what the server sent is what the
 * signed-in account may open.
 */

import type { NavArea, NavEntry, NavTab } from '#lib/api/console.ts';

/** An address split into its clean pathname and any query parameters it names */
function splitHref(href: string): { path: string; query: URLSearchParams } {
	const cut = href.search(/[?#]/);
	const path = (cut === -1 ? href : href.slice(0, cut)).replace(/\/+$/, '') || '/';
	const rest = cut === -1 ? '' : href.slice(cut);
	const q = rest.startsWith('?') ? rest.slice(1).split('#')[0] : '';
	return { path, query: new URLSearchParams(q) };
}

/** Paths that only match themselves, never child folders */
const EXACT_ONLY = new Set(['/', '/admin']);

function matchScore(href: string, here: string, q: { get(name: string): string | null }): number {
	const t = splitHref(href);
	const under = EXACT_ONLY.has(t.path) ? here === t.path : here === t.path || here.startsWith(t.path + '/');
	if (!under) return -1;
	let named = 0;
	for (const [k, v] of t.query) {
		named++;
		if (q.get(k) !== v) return -1;
	}
	return t.path.length * 100 + named;
}

export interface NavMatch {
	area: NavArea | null;
	entry: NavEntry | null;
	tab: NavTab | null;
}

/**
 * Find the active area, entry and tab for the current address.
 * The longest matching address wins across all entries and tabs so
 * "/admin/people/extensions/12" selects People -> Extensions rather than
 * People -> Users ("/admin/people"), and "/phone/meetings" selects
 * Meetings rather than Phone ("/phone").
 */
export function findNavMatch(
	nav: readonly NavArea[],
	path: string,
	search: { get(name: string): string | null } | string = ''
): NavMatch {
	const q = typeof search === 'string' ? new URLSearchParams(search) : search;
	const here = path.replace(/\/+$/, '') || '/';
	let best: { area: NavArea; entry: NavEntry; tab: NavTab | null; score: number } | null = null;

	for (const area of nav) {
		for (const entry of area.entries) {
			let tabHit: { tab: NavTab; score: number } | null = null;
			for (const tab of entry.tabs) {
				const s = matchScore(tab.href, here, q);
				if (s >= 0 && (!tabHit || s > tabHit.score)) {
					tabHit = { tab, score: s };
				}
			}
			const entryScore = matchScore(entry.href, here, q);
			const chosenScore = tabHit ? Math.max(tabHit.score, entryScore) : entryScore;
			if (chosenScore < 0) continue;
			const resolvedTab = tabHit?.tab ?? entry.tabs[0] ?? null;
			// Prefer a real tab match over an entry-only prefix on ties
			const tieBreak = tabHit ? 1 : 0;
			const total = chosenScore * 2 + tieBreak;
			if (!best || total > best.score) {
				best = { area, entry, tab: resolvedTab, score: total };
			}
		}
	}

	if (!best) return { area: null, entry: null, tab: null };
	return { area: best.area, entry: best.entry, tab: best.tab };
}

/** Hide the area rail altogether when the signed-in account has only one area */
export function hasRail(nav: readonly NavArea[]): boolean {
	return nav.length > 1;
}

/** The start page for this account: Admin, else Supervisor, else Phone */
export function defaultHref(nav: readonly NavArea[]): string {
	for (const id of ['admin', 'supervisor', 'phone']) {
		const a = nav.find((x) => x.id === id && x.href);
		if (a) return a.href;
	}
	return nav[0]?.href ?? '/phone';
}

/**
 * The start page for this account and its name, for "Go to Home": the
 * entry of its area that the area opens on, else the area itself
 */
export function defaultPage(nav: readonly NavArea[]): { href: string; text: string } {
	const href = defaultHref(nav);
	for (const a of nav) {
		const e = a.entries.find((x) => x.href === href);
		if (e) return { href, text: e.text };
		if (a.href === href) return { href, text: a.text };
	}
	return { href, text: '' };
}

/**
 * The area whose flat entry list should show beside the rail: the matched area,
 * or the user's highest-priority area when viewing a neutral page like /account.
 */
export function activeAreaFor(nav: readonly NavArea[], match: NavMatch): NavArea | null {
	if (match.area) return match.area;
	for (const id of ['admin', 'supervisor', 'phone']) {
		const a = nav.find((x) => x.id === id);
		if (a) return a;
	}
	return nav[0] ?? null;
}

/** Look up one entry by area and entry id */
export function findEntry(nav: readonly NavArea[], areaId: string, entryId: string): NavEntry | null {
	return nav.find((a) => a.id === areaId)?.entries.find((e) => e.id === entryId) ?? null;
}

/** Heading for a tabbed entry: entry name when tabs show, tab name when only one tab is visible */
export function entryTitle(
	nav: readonly NavArea[],
	areaId: string,
	entryId: string,
	tabTitle: string
): string {
	const entry = findEntry(nav, areaId, entryId);
	if (!entry) return tabTitle;
	return entry.tabs.length > 1 ? entry.text : tabTitle;
}

/** Personal pages under the Phone area beyond the Quiet web caller itself */
export function phoneMoreEntries(nav: readonly NavArea[]): NavEntry[] {
	const phone = nav.find((a) => a.id === 'phone');
	if (!phone) return [];
	return phone.entries.filter((e) => e.id !== 'phone-caller' && e.id !== 'phone' && e.href !== '/phone');
}

/** Whether the account's navigation contains a specific address (entry or tab) */
export function navHasHref(nav: readonly NavArea[], href: string): boolean {
	const target = splitHref(href).path;
	for (const area of nav) {
		for (const entry of area.entries) {
			if (splitHref(entry.href).path === target) return true;
			for (const tab of entry.tabs) {
				if (splitHref(tab.href).path === target) return true;
			}
		}
	}
	return false;
}

/** Breadcrumb trail for the document title and assistive labels */
export function breadcrumb(match: NavMatch, title?: string | null): string[] {
	const out: string[] = [];
	if (match.area) out.push(match.area.text);
	if (match.entry && out.at(-1) !== match.entry.text) out.push(match.entry.text);
	const leaf = title || match.tab?.text;
	if (leaf && out.at(-1) !== leaf) out.push(leaf);
	return out;
}

/** Every entry and tab with its area and entry context, for global search (Ctrl+K) */
export interface SearchPage {
	text: string;
	href: string;
	section: string;
	group: string;
	keywords: string;
	external: boolean;
}

export function searchPages(nav: readonly NavArea[]): SearchPage[] {
	const out: SearchPage[] = [];
	const seen = new Set<string>();
	for (const area of nav) {
		for (const entry of area.entries) {
			// Index the entry itself when it has no tabs, or when its title differs from its landing tab
			const landingTab = entry.tabs.find((tb) => tb.href === entry.href);
			if (!landingTab || landingTab.text !== entry.text) {
				const k = `${entry.href}\0${entry.text}`;
				if (!seen.has(k)) {
					seen.add(k);
					out.push({
						text: entry.text,
						href: entry.href,
						section: area.text,
						group: '',
						keywords: entry.keywords,
						external: false
					});
				}
			}
			for (const tab of entry.tabs) {
				const k = `${tab.href}\0${tab.text}`;
				if (seen.has(k)) continue;
				seen.add(k);
				out.push({
					text: tab.text,
					href: tab.href,
					section: area.text,
					group: tab.text === entry.text ? '' : entry.text,
					keywords: [tab.keywords, entry.keywords].filter(Boolean).join(' '),
					external: false
				});
			}
		}
	}
	return out;
}
