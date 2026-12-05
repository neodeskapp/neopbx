/**
 * The places settings live in, and the rules for their URLs (no DOM, unit
 * tested).
 *
 * A place is a tab of the Settings page (/settings?tab=<name>, General
 * without a tab) or a page of its own (Your account). The settings list
 * (search-index.ts), both searches and the links into settings go by
 * place. #<element-id> in an address points at one setting.
 *
 * The console starts with General and Your account; a feature that adds a
 * tab or a page of settings adds it here.
 */

import { SEARCH_INDEX, TAB_IDS } from './search-index.ts';

export const TABS = ['general', 'appearance', 'network', 'signin'] as const;
export type TabId = (typeof TABS)[number];

/** Tabs only people with server.config may open */
export const ADMIN_TABS: readonly TabId[] = ['general', 'appearance', 'network', 'signin'];

/** The tab's name: page title, breadcrumb and search results */
export const TAB_TITLE: Readonly<Record<TabId, string>> = {
	general: 'settings.tab_general',
	appearance: 'settings.tab_appearance',
	network: 'settings.tab_network',
	signin: 'settings.tab_signin'
};

const TAB_DESC: Readonly<Record<TabId, string>> = {
	general: 'settings.page.general_desc',
	appearance: 'settings.page.appearance_desc',
	network: 'settings.page.network_desc',
	signin: 'settings.page.signin_desc'
};

/**
 * Pages of settings outside Settings: where they are, their name, the
 * section of the sidebar they are in ('' for none, as Your account, which
 * the account menu opens) and what they need: '' for every account, a
 * permission, or 'owner'
 */
export const PAGES = {
	account: { href: '/account', title: 'account.title', section: '', need: '' }
} as const satisfies Record<string, { href: string; title: string; section: string; need: string }>;
export type PageId = keyof typeof PAGES;

export type PlaceId = TabId | PageId;

/** The sentence under the title */
export function tabDescKey(tab: TabId): string {
	return TAB_DESC[tab];
}

export function isTab(name: string | null | undefined): name is TabId {
	return !!name && (TABS as readonly string[]).includes(name);
}

export function isPage(name: string | null | undefined): name is PageId {
	return !!name && Object.hasOwn(PAGES, name);
}

export function isPlace(name: string | null | undefined): name is PlaceId {
	return isTab(name) || isPage(name);
}

/** ?tab= value to a tab: case does not matter, anything else is General */
export function parseTab(raw: string | null | undefined): TabId {
	const name = String(raw ?? '').toLowerCase();
	return isTab(name) ? name : 'general';
}

export function tabAllowed(tab: TabId, canServerConfig: boolean): boolean {
	return canServerConfig || !ADMIN_TABS.includes(tab);
}

/**
 * Whether a person may open a place: a tab by tabAllowed, a page by what
 * it needs (nothing, a permission, or the owner)
 */
export function placeAllowed(place: PlaceId, can: (permission: string) => boolean, owner = false): boolean {
	if (!isPage(place)) return tabAllowed(place, can('server.config'));
	const need: string = PAGES[place].need;
	if (need === '') return true;
	if (need === 'owner') return owner;
	return can(need);
}

/** The place's name: the tab title or the page title */
export function placeTitle(place: PlaceId): string {
	return isPage(place) ? PAGES[place].title : TAB_TITLE[place];
}

/** "#mail-host" → "mail-host" (decoded; a broken escape stays as it is) */
export function decodeHash(hash: string): string {
	const raw = hash.replace(/^#/, '');
	try {
		return decodeURIComponent(raw);
	} catch {
		return raw;
	}
}

let idPlace: Map<string, PlaceId> | null = null;

/** The tab or page that holds an element id, or null when none has it */
export function placeOfId(id: string): PlaceId | null {
	if (!idPlace) {
		idPlace = new Map();
		for (const [place, ids] of Object.entries(TAB_IDS)) {
			if (!isPlace(place)) continue;
			for (const one of ids.split(' ')) if (one) idPlace.set(one, place);
		}
		for (const row of SEARCH_INDEX) if (isPlace(row[0]) && !idPlace.has(row[1])) idPlace.set(row[1], row[0]);
	}
	return idPlace.get(id) ?? null;
}

/** The query string for a tab: General has none */
export function tabSearch(tab: TabId, rest?: URLSearchParams): string {
	const q = new URLSearchParams(rest);
	if (tab === 'general') q.delete('tab');
	else q.set('tab', tab);
	const s = q.toString();
	return s ? `?${s}` : '';
}

/** The address of a place, with #<id> when given (without the base) */
export function placeHref(place: PlaceId, id?: string): string {
	const hash = id ? `#${encodeURIComponent(id)}` : '';
	return isPage(place) ? `${PAGES[place].href}${hash}` : `/settings${tabSearch(place)}${hash}`;
}
