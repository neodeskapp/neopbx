import { describe, expect, test } from 'vitest';
import ownerNav from '../../fixtures/nav-owner.json';
import supervisorNav from '../../fixtures/nav-supervisor.json';
import userNav from '../../fixtures/nav-user.json';
import type { NavArea } from '../../../src/lib/api/console.ts';
import {
	activeAreaFor,
	breadcrumb,
	defaultHref,
	defaultPage,
	entryTitle,
	findEntry,
	findNavMatch,
	hasRail,
	navHasHref,
	phoneMoreEntries,
	searchPages
} from '../../../src/lib/shell/nav-model.ts';

const owner = ownerNav as NavArea[];
const supervisor = supervisorNav as NavArea[];
const user = userNav as NavArea[];

describe('hasRail and defaultHref', () => {
	test('the rail hides when an account has only one area, and shows for two or three', () => {
		expect(hasRail(user)).toBe(false);
		expect(hasRail(supervisor)).toBe(true);
		expect(hasRail(owner)).toBe(true);
		expect(hasRail([])).toBe(false);
	});

	test('defaultHref lands on Admin, else Supervisor, else Phone', () => {
		expect(defaultHref(owner)).toBe('/admin');
		expect(defaultHref(supervisor)).toBe('/supervisor/live');
		expect(defaultHref(user)).toBe('/phone');
		expect(defaultHref([])).toBe('/phone');
	});

	test('defaultPage names the start page by its entry', () => {
		expect(defaultPage(owner)).toEqual({ href: '/admin', text: 'Home' });
		expect(defaultPage(supervisor)).toEqual({ href: '/supervisor/live', text: 'Live' });
		expect(defaultPage(user)).toEqual({ href: '/phone', text: 'Phone' });
		expect(defaultPage([])).toEqual({ href: '/phone', text: '' });
	});
});

describe('findNavMatch', () => {
	test.each([
		['/admin', '', 'admin', 'home', null],
		['/admin/', '', 'admin', 'home', null],
		['/admin/people', '', 'admin', 'people', 'users'],
		['/admin/people/users/12', '', 'admin', 'people', 'users'],
		['/admin/people/extensions', '', 'admin', 'people', 'extensions'],
		['/admin/people/extensions/201', '', 'admin', 'people', 'extensions'],
		['/admin/people/extensions/plan', '', 'admin', 'people', 'extensions'],
		['/admin/people/departments/3', '', 'admin', 'people', 'departments'],
		['/admin/people/roles/supervisor', '', 'admin', 'people', 'roles'],
		['/admin/incoming-calls', '', 'admin', 'incoming-calls', 'numbers'],
		['/admin/incoming-calls/menus/4', '', 'admin', 'incoming-calls', 'menus'],
		['/admin/lines/providers/2', '', 'admin', 'lines', 'providers'],
		['/admin/lines/emergency', '', 'admin', 'lines', 'emergency'],
		['/admin/devices/phones/7', '', 'admin', 'devices', 'phones'],
		['/admin/devices/7/keys', '', 'admin', 'devices', 'phones'],
		['/admin/messaging/sms', '', 'admin', 'messaging', 'sms'],
		['/admin/settings', '', 'admin', 'settings', 'server'],
		['/admin/settings/network/phone-engine', '', 'admin', 'settings', 'network'],
		['/admin/settings/mail', '', 'admin', 'settings', 'mail'],
		['/supervisor/live', '', 'supervisor', 'live', null],
		['/supervisor/live/statuses/9', '', 'supervisor', 'live', null],
		['/supervisor/wallboard/2', '', 'supervisor', 'wallboard', null],
		['/supervisor/calls/seed0101', '', 'supervisor', 'calls', 'log'],
		['/supervisor/calls/faxes', '', 'supervisor', 'calls', 'faxes'],
		['/supervisor/reports', '?schedule=1', 'supervisor', 'reports', null],
		['/phone', '', 'phone', 'phone', null],
		['/phone/recent', '', 'phone', 'phone', null],
		['/phone/meetings', '', 'phone', 'meetings', null],
		['/phone/voicemail/manage', '', 'phone', 'voicemail', null]
	])('%s%s -> %s / %s / %s', (path, search, areaId, entryId, tabId) => {
		const m = findNavMatch(owner, path, search);
		expect(m.area?.id ?? null).toBe(areaId);
		expect(m.entry?.id ?? null).toBe(entryId);
		expect(m.tab?.id ?? null).toBe(tabId);
	});

	test('/admin matches only itself, never unknown /admin/* pages', () => {
		expect(findNavMatch(owner, '/admin/no-such-page')).toEqual({ area: null, entry: null, tab: null });
		expect(findNavMatch(owner, '/account')).toEqual({ area: null, entry: null, tab: null });
	});

	test('segment boundaries prevent partial prefix matches', () => {
		expect(findNavMatch(owner, '/admin/people-old')).toEqual({ area: null, entry: null, tab: null });
		expect(findNavMatch(owner, '/phonebook')).toEqual({ area: null, entry: null, tab: null });
	});
});

describe('activeAreaFor, findEntry, entryTitle, phoneMoreEntries, navHasHref', () => {
	test('activeAreaFor keeps the matched area or falls back to the highest area on neutral pages', () => {
		const neutral = findNavMatch(owner, '/account');
		expect(activeAreaFor(owner, neutral)?.id).toBe('admin');
		expect(activeAreaFor(supervisor, findNavMatch(supervisor, '/account'))?.id).toBe('supervisor');
		expect(activeAreaFor(user, findNavMatch(user, '/account'))?.id).toBe('phone');
		expect(activeAreaFor(owner, findNavMatch(owner, '/supervisor/reports'))?.id).toBe('supervisor');
	});

	test('entryTitle uses the entry heading when multiple tabs show, or the tab title when only one tab is visible', () => {
		expect(entryTitle(owner, 'admin', 'people', 'Users')).toBe('People');
		const singleTabNav: NavArea[] = [
			{
				id: 'admin',
				icon: 'admin',
				text: 'Admin',
				href: '/admin/people/extensions',
				entries: [
					{
						id: 'people',
						href: '/admin/people/extensions',
						text: 'People',
						keywords: '',
						tabs: [{ id: 'extensions', href: '/admin/people/extensions', text: 'Extensions', keywords: '' }]
					}
				]
			}
		];
		expect(entryTitle(singleTabNav, 'admin', 'people', 'Extensions')).toBe('Extensions');
		expect(entryTitle(owner, 'admin', 'missing', 'Fallback')).toBe('Fallback');
		expect(findEntry(owner, 'admin', 'incoming-calls')?.tabs.length).toBeGreaterThan(1);
	});

	test('phoneMoreEntries lists every personal page beyond the Quiet web caller, including server phone-caller id', () => {
		expect(phoneMoreEntries(user).map((e) => e.id)).toEqual(['meetings', 'status', 'calls']);
		expect(phoneMoreEntries(owner).some((e) => e.id === 'phone')).toBe(false);
		expect(phoneMoreEntries(owner).some((e) => e.id === 'click-to-call')).toBe(true);
		const serverPhoneNav: NavArea[] = [
			{
				id: 'phone',
				icon: 'phone',
				text: 'Phone',
				href: '/phone',
				entries: [
					{ id: 'phone-caller', href: '/phone', text: 'Phone', keywords: '', tabs: [] },
					{ id: 'phone-chat', href: '/phone/chat/manage', text: 'Chat', keywords: '', tabs: [] },
					{ id: 'phone-meetings', href: '/phone/meetings', text: 'Meetings', keywords: '', tabs: [] }
				]
			}
		];
		expect(phoneMoreEntries(serverPhoneNav).map((e) => e.id)).toEqual(['phone-chat', 'phone-meetings']);
	});

	test('navHasHref checks both entries and tabs', () => {
		expect(navHasHref(owner, '/supervisor/calls')).toBe(true);
		expect(navHasHref(owner, '/supervisor/calls/faxes')).toBe(true);
		expect(navHasHref(owner, '/supervisor/calls/recordings')).toBe(false);
		expect(navHasHref(user, '/supervisor/calls')).toBe(false);
		expect(navHasHref(user, '/phone/calls')).toBe(true);
	});
});

describe('breadcrumb', () => {
	test('area, entry, then tab or custom title without duplicates', () => {
		expect(breadcrumb(findNavMatch(owner, '/admin/people/extensions'))).toEqual([
			'Admin',
			'People',
			'Extensions'
		]);
		expect(breadcrumb(findNavMatch(owner, '/admin/people/extensions/201'), 'Reception')).toEqual([
			'Admin',
			'People',
			'Reception'
		]);
		expect(breadcrumb(findNavMatch(owner, '/phone'))).toEqual(['Phone']);
		expect(breadcrumb(findNavMatch(owner, '/account'), 'Your account')).toEqual(['Your account']);
	});
});

describe('searchPages', () => {
	test('indexes entries and tabs with area context and combined keywords', () => {
		const pages = searchPages(owner);
		expect(pages.find((p) => p.href === '/admin/incoming-calls' && p.text === 'Numbers')).toMatchObject({
			section: 'Admin',
			group: 'Incoming calls',
			keywords: expect.stringContaining('did')
		});
		expect(pages.find((p) => p.href === '/admin/settings/mail')).toMatchObject({
			section: 'Admin',
			group: 'Settings',
			keywords: expect.stringContaining('smtp')
		});
		expect(pages.find((p) => p.href === '/supervisor/reports')).toMatchObject({
			section: 'Supervisor',
			group: ''
		});
	});
});
