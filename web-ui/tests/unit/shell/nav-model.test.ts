import { describe, expect, test } from 'vitest';
import ownerNav from '../../fixtures/nav-owner.json';
import userNav from '../../fixtures/nav-user.json';
import type { NavSection } from '../../../src/lib/api/console.ts';
import {
	bottomItems,
	breadcrumb,
	buildNavModel,
	clampWidth,
	moreOpen,
	pageKey,
	parseWidth,
	readFlags,
	sectionOpen,
	searchPages,
	writeFlags,
	type NavRow
} from '../../../src/lib/shell/nav-model.ts';

const owner = ownerNav as NavSection[];
const user = userNav as NavSection[];

const texts = (rows: NavRow[]) => rows.map((r) => (r.kind === 'group' ? `# ${r.text}` : r.page.text));

describe('pageKey: the navigation page an address belongs to', () => {
	test.each([
		['/', '', 'home'],
		['/', '?x=1', 'home'],
		['/extensions', '', 'extensions'],
		['/extensions/201', '', 'extensions'],
		['/extensions/', '', 'extensions'],
		['/extensions-old', '', ''],
		['/settings', '', 'settings'],
		['/settings', '?tab=mail', 'settings-mail'],
		['/settings', '?tab=nope', 'settings'],
		['/calls', '?from=2026-12-01', 'calls'],
		['/no-such-page', '', '']
	])('%s%s is %s', (path, search, key) => {
		expect(pageKey(owner, path, search)).toBe(key);
	});

	test('an external page never matches, and the start page matches only itself', () => {
		expect(pageKey(owner, '/docs')).toBe('');
		expect(pageKey(owner, '/anything')).toBe('');
	});

	test('the longest address wins, whatever the order and the query values', () => {
		const page = (id: string, href: string) => ({
			page: id,
			href,
			text: id,
			group: '',
			core: true,
			keywords: '',
			external: false,
			icon: '',
			bottom: false
		});
		const nav: NavSection[] = [
			{
				id: 'calls',
				icon: '',
				text: 'Calls',
				pages: [page('log', '/calls?view=all'), page('live', '/calls/live'), page('calls', '/calls')]
			}
		];
		expect(pageKey(nav, '/calls/live/3', '?view=all')).toBe('live');
		expect(pageKey(nav, '/calls/livex', '?view=all')).toBe('log');
		expect(pageKey(nav, '/calls/7')).toBe('calls');
	});
});

describe('buildNavModel', () => {
	test('marks the current page and its section', () => {
		const m = buildNavModel(owner, pageKey(owner, '/settings', '?tab=mail'));
		expect(m.activePage?.href).toBe('/settings?tab=mail');
		expect(m.activeSection?.id).toBe('system');
		expect(m.sections.filter((s) => s.active)).toHaveLength(1);
	});

	test('a page that is not in the navigation marks nothing', () => {
		const m = buildNavModel(owner, pageKey(owner, '/no-such-page'));
		expect(m.activePage).toBeNull();
		expect(m.sections.some((s) => s.active || s.core.some((i) => i.active))).toBe(false);
	});

	test('core pages stay, the rest go under More in the server order, with a heading where the group changes', () => {
		const phone = buildNavModel(owner, 'calls').sections[0]!;
		expect(phone.core.map((i) => i.page.text)).toEqual(['Overview', 'Extensions', 'Ring groups']);
		expect(texts(phone.more)).toEqual(['# Lines', 'Trunks', 'Numbers', '# Records', 'Call log']);
		expect(phone.moreCount).toBe(3);
		expect(phone.moreActive).toBe(true);
	});

	test('a section with only one extra page shows everything, in order', () => {
		const system = buildNavModel(owner, 'home').sections.find((s) => s.id === 'system')!;
		expect(system.core.map((i) => i.page.text)).toEqual(['Settings', 'Mail', 'Documentation']);
		expect(system.more).toEqual([]);
		expect(system.moreCount).toBe(0);
	});

	test('sections and pages are exactly what the server sent; empty sections are left out', () => {
		const m = buildNavModel(user, 'home');
		const all = m.sections.flatMap((s) => [...s.core, ...s.more].filter((r) => r.kind === 'page'));
		expect(all).toHaveLength(user.flatMap((s) => s.pages).length);
		expect(m.sections.map((s) => s.id)).toEqual(['phone']);
	});
});

describe('breadcrumb', () => {
	test('section, then page', () => {
		expect(breadcrumb(buildNavModel(owner, 'extensions'))).toEqual(['Phone system', 'Extensions']);
	});
	test('a page title replaces the page; no section when the page is not in the navigation', () => {
		expect(breadcrumb(buildNavModel(owner, 'extensions'), 'Reception')).toEqual([
			'Phone system',
			'Reception'
		]);
		expect(breadcrumb(buildNavModel(owner, 'nowhere'), 'Profile')).toEqual(['Profile']);
	});
});

describe('bottomItems', () => {
	test('the pages the server marked for the bottom bar, in its order, with their icons', () => {
		expect(bottomItems(owner, 'home').map((b) => [b.id, b.icon, b.text])).toEqual([
			['home', 'home', 'Overview'],
			['extensions', 'person', 'Extensions'],
			['calls', 'history', 'Call log']
		]);
		expect(bottomItems(user, 'home').map((b) => b.id)).toEqual(['home', 'calls']);
	});
	test('marks the current one', () => {
		expect(
			bottomItems(owner, 'calls')
				.filter((b) => b.active)
				.map((b) => b.id)
		).toEqual(['calls']);
	});
});

describe('searchPages', () => {
	test('every page with its section and group', () => {
		const pages = searchPages(owner);
		expect(pages).toHaveLength(owner.flatMap((s) => s.pages).length);
		expect(pages.find((p) => p.href === '/numbers')).toMatchObject({
			section: 'Phone system',
			group: 'Lines',
			keywords: expect.stringContaining('did')
		});
	});
});

describe('remembered state', () => {
	test('the current section is open unless closed on this page; others follow this tab', () => {
		const here = new Set<string>();
		expect(sectionOpen({ id: 'devices', active: true }, {}, here)).toBe(true);
		expect(sectionOpen({ id: 'devices', active: true }, { devices: true }, here)).toBe(true);
		expect(sectionOpen({ id: 'devices', active: true }, {}, new Set(['devices']))).toBe(false);
		expect(sectionOpen({ id: 'support', active: false }, {}, here)).toBe(false);
		expect(sectionOpen({ id: 'support', active: false }, { support: false }, here)).toBe(true);
		expect(sectionOpen({ id: 'support', active: false }, { support: true }, here)).toBe(false);
	});

	test('More is open for the current page, a stored choice, or a choice made here', () => {
		expect(moreOpen({ id: 'devices', moreActive: false }, {}, {})).toBe(false);
		expect(moreOpen({ id: 'devices', moreActive: true }, {}, {})).toBe(true);
		expect(moreOpen({ id: 'devices', moreActive: false }, { devices: true }, {})).toBe(true);
		expect(moreOpen({ id: 'devices', moreActive: true }, {}, { devices: false })).toBe(false);
	});

	test('flags read and write JSON, ignore junk and survive blocked storage', () => {
		const store = new Map<string, string>();
		const storage = {
			getItem: (k: string) => store.get(k) ?? null,
			setItem: (k: string, v: string) => void store.set(k, v)
		};
		writeFlags(storage, 'neopbx_nav_more_open', { phone: true, system: false });
		expect(store.get('neopbx_nav_more_open')).toBe('{"phone":true,"system":false}');
		expect(readFlags(storage, 'neopbx_nav_more_open')).toEqual({ phone: true, system: false });
		store.set('x', '{"a":true,"b":"yes","c":1}');
		expect(readFlags(storage, 'x')).toEqual({ a: true });
		store.set('y', 'not json');
		expect(readFlags(storage, 'y')).toEqual({});
		store.set('z', '[true]');
		expect(readFlags(storage, 'z')).toEqual({});
		const blocked = {
			getItem: () => {
				throw new Error('blocked');
			},
			setItem: () => {
				throw new Error('blocked');
			}
		};
		expect(readFlags(blocked, 'k')).toEqual({});
		expect(() => writeFlags(blocked, 'k', { a: true })).not.toThrow();
	});

	test('width stays within 200 to 320 px', () => {
		expect(clampWidth(150)).toBe(200);
		expect(clampWidth(500)).toBe(320);
		expect(parseWidth('260')).toBe(260);
		expect(parseWidth('480')).toBe(320);
		expect(parseWidth('abc')).toBeNull();
		expect(parseWidth(null)).toBeNull();
	});
});
