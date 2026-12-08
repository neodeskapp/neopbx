import { render, screen, cleanup, within } from '@testing-library/svelte';
import enStrings from '../../../../neopbx-server/console/static/files/lang/en.json';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import ownerNav from '../../fixtures/nav-owner.json';
import type { NavArea } from '../../../src/lib/api/console.ts';
import { searchPages } from '../../../src/lib/shell/nav-model.ts';
import {
	MAX_PAGES,
	MAX_RECORDS,
	groupResults,
	isSearchShortcut,
	norm,
	searchAll,
	searchGrouped,
	shortcutHint,
	type SearchRecord
} from '../../../src/lib/shell/search.ts';

vi.mock('$app/paths', () => ({ resolve: (p: string) => '/app' + (p || '/'), asset: (p: string) => '/' + p }));
const goto = vi.fn().mockResolvedValue(undefined);
vi.mock('$app/navigation', () => ({ goto: (...a: unknown[]) => goto(...a) }));
const runAction = vi.fn();
vi.mock('../../../src/lib/shell/run-action.ts', () => ({ runAction: (...a: unknown[]) => runAction(...a) }));
const searchRecords = vi.fn();
vi.mock('../../../src/lib/shell/api.ts', () => ({ searchRecords: (...a: unknown[]) => searchRecords(...a) }));
// A settings list for the test: the console starts with none of its own
vi.mock('#lib/settings/search-index.ts', () => ({
	SEARCH_INDEX: [
		['general', 'time-zone', 'test.time_zone', 'test.section_time', [], ''],
		['general', 'mail-host', 'test.mail_host', 'test.section_mail', ['test.mail_hint'], 'server.config'],
		['account', 'password', 'test.password', '', [], '']
	],
	TAB_IDS: {}
}));
vi.mock('#lib/settings/search-terms.ts', () => ({
	TAB_TERMS: {},
	TERMS: { 'time-zone': 'zeitzone' }
}));

const pages = searchPages(ownerNav as NavArea[]);
const record = (title: string, sub = ''): SearchRecord => ({
	title,
	sub,
	href: `/extensions/${title.length}`,
	icon: 'person'
});

describe('searchAll', () => {
	test('finds pages by their keywords', () => {
		const titles = (q: string) => searchAll(q, { pages }).map((r) => r.title);
		expect(titles('did')).toEqual(['Numbers']);
		expect(titles('cdr')).toContain('Call log');
		expect(titles('smtp')).toEqual(['Mail']);
	});

	test('every word must match somewhere; case and accents do not matter', () => {
		expect(searchAll('lines providers', { pages }).map((r) => r.title)).toEqual(['Providers']);
		expect(norm('Geräte')).toBe('gerate');
		expect(searchAll('EXTENSIONS', { pages }).map((r) => r.title)).toEqual(['Extensions']);
		expect(searchAll('settings nothing-like-this', { pages })).toEqual([]);
		expect(searchAll('   ', { pages })).toEqual([]);
	});

	test('titles that start with the first word come first, at most six pages', () => {
		const many = Array.from({ length: 9 }, (_, i) => ({ ...pages[0]!, text: `Set ${i}`, href: `/s${i}` }));
		expect(searchAll('set', { pages: many })).toHaveLength(MAX_PAGES);
		const s = searchAll('set', { pages }).map((x) => x.title);
		expect(s[0]).toBe('Settings');
	});

	test("the server's records come as they are, with the server's count", () => {
		const out = searchGrouped('erika', {
			pages: [],
			records: { items: [record('Erika Mustermann', 'Owner, extension 201')], total: 14 }
		});
		expect(out.results).toEqual([
			expect.objectContaining({
				kind: 'record',
				title: 'Erika Mustermann',
				sub: 'Owner, extension 201',
				href: '/extensions/16',
				icon: 'person'
			})
		]);
		expect(out.totals.record).toBe(14);
		const many = Array.from({ length: 12 }, (_, i) => record(`R${i}`));
		expect(searchGrouped('r', { pages: [], records: { items: many, total: 12 } }).results).toHaveLength(
			MAX_RECORDS
		);
	});

	test("a record's address outside the console opens the start page instead", () => {
		const items = ['https://evil.example/x', '//evil.example', 'javascript:alert(1)', '/\t/evil.example'].map(
			(href) => ({ ...record('Erika'), href })
		);
		const out = searchGrouped('erika', { pages: [], records: { items, total: items.length } });
		expect(out.results.map((r) => r.href)).toEqual(['/', '/', '/', '/']);
	});

	test('groups keep the order and the result index', () => {
		const r = searchAll('ext', { pages, records: { items: [record('Ext 1')], total: 1 } });
		const g = groupResults(r);
		expect(g.map((x) => x.kind)).toEqual(['page', 'record']);
		expect(g[1]!.items[0]!.index).toBe(g[0]!.items.length);
	});
});

describe('isSearchShortcut', () => {
	const input = document.createElement('input');
	const div = document.createElement('div');
	const key = (k: string, extra: Partial<KeyboardEvent> = {}, target: EventTarget = div) =>
		({ key: k, ctrlKey: false, metaKey: false, altKey: false, target, ...extra }) as KeyboardEvent;

	test('Ctrl+K and Cmd+K anywhere, also in a field', () => {
		expect(isSearchShortcut(key('k', { ctrlKey: true }))).toBe(true);
		expect(isSearchShortcut(key('K', { metaKey: true }, input))).toBe(true);
		expect(isSearchShortcut(key('k'))).toBe(false);
	});

	test('"/" only outside fields and without modifiers', () => {
		expect(isSearchShortcut(key('/'))).toBe(true);
		expect(isSearchShortcut(key('/', {}, input))).toBe(false);
		expect(isSearchShortcut(key('/', { altKey: true }))).toBe(false);
		const editable = document.createElement('div');
		editable.setAttribute('contenteditable', 'true');
		expect(isSearchShortcut(key('/', {}, editable))).toBe(false);
	});

	test('Turn off single-key shortcuts leaves only Ctrl+K (WCAG 2.1.4)', async () => {
		const { a11y, DEFAULTS } = await import('../../../src/lib/shell/a11y.svelte.ts');
		a11y.settings = { ...DEFAULTS, noSingleKeyShortcuts: true };
		try {
			expect(isSearchShortcut(key('/'))).toBe(false);
			expect(isSearchShortcut(key('k', { ctrlKey: true }))).toBe(true);
			expect(isSearchShortcut(key('K', { metaKey: true }, input))).toBe(true);
		} finally {
			a11y.settings = { ...DEFAULTS };
		}
		expect(isSearchShortcut(key('/'))).toBe(true);
	});
});

const user = (id: string, username: string) =>
	({
		id,
		username,
		display_name: '',
		role: 'owner',
		role_label: 'Owner',
		preferred_language: null,
		avatar_version: null,
		accessibility: null,
		time_zone: '',
		formats: '',
		clock: '',
		theme: ''
	}) as const;

describe('SearchDialog', () => {
	beforeEach(async () => {
		const { session } = await import('../../../src/lib/state/session.svelte.ts');
		const { i18n } = await import('../../../src/lib/i18n/i18n.svelte.ts');
		session.nav = ownerNav as NavArea[];
		session.permissions = ['server.config'];
		session.user = { ...user('u7', 'erika') };
		i18n.strings = {
			...enStrings,
			test: {
				time_zone: 'Time zone',
				section_time: 'Time',
				mail_host: 'Mail server',
				section_mail: 'Mail',
				mail_hint: 'The SMTP server mails go out through',
				password: 'Password'
			}
		};
		goto.mockClear();
		runAction.mockClear();
		searchRecords.mockReset();
		searchRecords.mockResolvedValue({ items: [], total: 0 });
		localStorage.clear();
		// jsdom has no layout
		Element.prototype.scrollIntoView = vi.fn();
	});
	afterEach(async () => {
		cleanup();
		const { session } = await import('../../../src/lib/state/session.svelte.ts');
		const { i18n } = await import('../../../src/lib/i18n/i18n.svelte.ts');
		session.user = null;
		i18n.strings = {};
	});

	async function setup() {
		const SearchDialog = (await import('../../../src/lib/shell/SearchDialog.svelte')).default;
		const opener = document.createElement('button');
		document.body.appendChild(opener);
		opener.focus();
		const view = render(SearchDialog, { open: true });
		const u = userEvent.setup();
		const box = await screen.findByRole('combobox');
		return { view, user: u, box, opener };
	}

	test('focus starts in the field; arrows move the highlighted result', async () => {
		const { user: u, box } = await setup();
		expect(document.activeElement).toBe(box);
		await u.keyboard('e');
		const options = screen.getAllByRole('option');
		expect(options.length).toBeGreaterThan(2);
		expect(box.getAttribute('aria-activedescendant')).toBe(options[0]!.id);
		expect(options[0]).toHaveAttribute('aria-selected', 'true');
		await u.keyboard('{ArrowDown}{ArrowDown}');
		expect(box.getAttribute('aria-activedescendant')).toBe(options[2]!.id);
		await u.keyboard('{ArrowUp}');
		expect(box.getAttribute('aria-activedescendant')).toBe(options[1]!.id);
		// Typing again starts at the first result
		await u.keyboard('x');
		expect(box.getAttribute('aria-activedescendant')).toBe(screen.getAllByRole('option')[0]!.id);
	});

	test('Enter opens a page inside the app; Escape closes and gives focus back', async () => {
		const { user: u } = await setup();
		await u.keyboard('ring groups');
		await u.keyboard('{Enter}');
		expect(goto).toHaveBeenCalledWith('/app/admin/incoming-calls/ring-groups');
		expect(screen.queryByRole('dialog')).toBeNull();

		const again = await setup();
		await again.user.keyboard('{Escape}');
		expect(screen.queryByRole('dialog')).toBeNull();
		expect(document.activeElement).toBe(again.opener);
	});

	test("the server's records arrive for the words typed, once typing stops", async () => {
		searchRecords.mockResolvedValue({
			items: [
				{ title: 'Erika Mustermann', sub: 'Owner, extension 201', href: '/extensions/201', icon: 'person' }
			],
			total: 3
		});
		const { user: u } = await setup();
		await u.keyboard('erika');
		const group = await screen.findByRole('group', { name: /^Results/ });
		expect(group).toHaveTextContent('1 of 3');
		expect(searchRecords).toHaveBeenCalledTimes(1);
		expect(searchRecords).toHaveBeenLastCalledWith('erika', MAX_RECORDS, expect.any(AbortSignal));
		await u.click(within(group).getByRole('option', { name: /Erika Mustermann/ }));
		expect(goto).toHaveBeenCalledWith('/app/extensions/201');
	});

	test('records found for older words are not shown, and one letter asks the server nothing', async () => {
		let answer: (v: unknown) => void = () => {};
		searchRecords.mockImplementation(() => new Promise((r) => (answer = r)));
		const { user: u } = await setup();
		await u.keyboard('e');
		await new Promise((r) => setTimeout(r, 300));
		expect(searchRecords).not.toHaveBeenCalled();
		await u.keyboard('ri');
		await vi.waitFor(() => expect(searchRecords).toHaveBeenCalledTimes(1));
		await u.keyboard('k');
		answer({ items: [{ title: 'Old answer', sub: '', href: '/x', icon: 'person' }], total: 1 });
		await new Promise((r) => setTimeout(r, 50));
		expect(screen.queryByText('Old answer')).toBeNull();
	});

	test('Tab moves on to Cancel and cycles inside the dialog', async () => {
		const { user: u, box } = await setup();
		const cancel = screen.getByRole('button', { name: 'Cancel' });
		await u.keyboard('{Tab}');
		expect(document.activeElement).toBe(cancel);
		await u.keyboard('{Tab}');
		expect(document.activeElement).toBe(box);
		await u.keyboard('{Shift>}{Tab}{/Shift}');
		expect(document.activeElement).toBe(cancel);
	});

	test('in the list, Home and End jump to the first and last result; in the field they move the caret', async () => {
		const { user: u, box } = await setup();
		await u.keyboard('e');
		const options = screen.getAllByRole('option');
		// Still typing: End is the end of the text
		await u.keyboard('{End}');
		expect(box.getAttribute('aria-activedescendant')).toBe(options[0]!.id);
		await u.keyboard('{ArrowDown}{End}');
		expect(box.getAttribute('aria-activedescendant')).toBe(options.at(-1)!.id);
		await u.keyboard('{Home}');
		expect(box.getAttribute('aria-activedescendant')).toBe(options[0]!.id);
	});

	test('Cancel next to the field closes it (phones have no Escape key)', async () => {
		const { user: u, opener } = await setup();
		await u.click(screen.getByRole('button', { name: 'Cancel', hidden: true }));
		expect(screen.queryByRole('dialog')).toBeNull();
		expect(document.activeElement).toBe(opener);
	});

	test('finds a setting by another word and opens it in its place', async () => {
		const { user: u } = await setup();
		await u.keyboard('zeitzone');
		const group = screen.getByRole('group', { name: /^Settings/ });
		const option = within(group).getByRole('option', { name: /Time zone/ });
		expect(option).toHaveTextContent('Settings, General, Time');
		await u.click(option);
		expect(goto).toHaveBeenCalledWith('/app/admin/settings/server#time-zone');
	});

	test('no setting the account cannot see', async () => {
		const { session } = await import('../../../src/lib/state/session.svelte.ts');
		session.permissions = [];
		const { user: u } = await setup();
		await u.keyboard('mail server');
		expect(screen.queryByRole('option', { name: /Mail server/ })).toBeNull();
		await u.clear(screen.getByRole('combobox'));
		await u.keyboard('password');
		expect(screen.getByRole('option', { name: /Password/ })).toBeInTheDocument();
	});

	test('things to do run from the list', async () => {
		const { user: u } = await setup();
		await u.keyboard('abmelden');
		await u.keyboard('{Enter}');
		expect(runAction).toHaveBeenCalledWith('sign-out');
		expect(screen.queryByRole('dialog')).toBeNull();
	});

	test('says how many results there are, or that nothing matched with what was typed', async () => {
		const { user: u } = await setup();
		expect(screen.getByRole('status')).toHaveTextContent('');
		await u.keyboard('zzqx');
		expect(screen.getByRole('status')).toHaveTextContent('zzqx');
	});

	test('Tab reaches Clear recent searches', async () => {
		const first = await setup();
		await first.user.keyboard('zeitzone{Enter}');
		cleanup();
		const { user: u, box } = await setup();
		await u.keyboard('{Tab}{Tab}');
		expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Clear recent searches' }));
		await u.keyboard('{Tab}');
		expect(document.activeElement).toBe(box);
	});

	test('recent searches show in an empty field, per account, and fill it again', async () => {
		const first = await setup();
		await first.user.keyboard('zeitzone{Enter}');
		cleanup();
		const again = await setup();
		const recent = screen.getByRole('group', { name: /Recent/ });
		expect(within(recent).getByRole('option', { name: /zeitzone/ })).toBeInTheDocument();
		await again.user.keyboard('{Enter}');
		expect(again.box).toHaveValue('zeitzone');
		cleanup();
		const { session } = await import('../../../src/lib/state/session.svelte.ts');
		session.user = { ...user('u8', 'other') };
		await setup();
		expect(screen.queryByRole('group', { name: /Recent/ })).toBeNull();
	});
});

test('the shortcut in the search field uses the key name of the console language', () => {
	expect(shortcutHint('en', false)).toBe('Ctrl K');
	expect(shortcutHint('de', false)).toBe('Strg K');
	expect(shortcutHint('de', true)).toBe('⌘ K');
});
