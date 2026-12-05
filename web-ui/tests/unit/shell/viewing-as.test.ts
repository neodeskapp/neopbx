import { describe, expect, test } from 'vitest';
import { timeLeft, viewedName, viewingTitle } from '#lib/shell/viewing-as.ts';
import {
	applyBootstrap,
	canWrite,
	clearSession,
	sectionWritable,
	session
} from '#lib/state/session.svelte.ts';
import { bootstrap, type BootInput } from '../helpers/boot.ts';

describe('the Sign in as bar', () => {
	test('writes the time left as minutes and seconds, never below zero', () => {
		expect(timeLeft(15 * 60_000)).toBe('15:00');
		expect(timeLeft(14 * 60_000 + 5_400)).toBe('14:06');
		expect(timeLeft(9_000)).toBe('0:09');
		expect(timeLeft(-5_000)).toBe('0:00');
	});

	test('names the account by first and last name, as the bar does, else by username', () => {
		expect(viewedName({ username: 'olga', display_name: 'Olga Berg' })).toBe('Olga Berg');
		expect(viewedName({ username: 'olga', display_name: '' })).toBe('olga');
		expect(viewedName(null)).toBe('');
	});

	test('puts the account first in the tab title', () => {
		expect(viewingTitle('Viewing as olga', 'Extensions - NeoPBX')).toBe(
			'Viewing as olga - Extensions - NeoPBX'
		);
	});
});

describe('the console while viewing as someone', () => {
	const boot = (impersonation: BootInput['impersonation']) =>
		bootstrap({
			user: { username: 'olga', role: 'user' },
			permissions: ['extension.view', 'extension.edit'],
			is_owner: false,
			impersonation
		});

	test('offers no write: the server refuses them all', () => {
		applyBootstrap(boot(null));
		expect(canWrite('extension.edit')).toBe(true);
		expect(sectionWritable()).toBe(true);
		applyBootstrap(
			boot({
				admin_username: 'sam',
				admin_display_name: 'Sam Example',
				reason: 'r',
				started_at: '2026-12-05T09:00:00.000Z',
				expires_at: '2026-12-05T09:15:00.000Z',
				can_extend: true,
				server_now: '2026-12-05T09:00:00.000Z'
			})
		);
		expect(session.impersonation?.admin_username).toBe('sam');
		expect(session.impersonation?.expires_at).toBe(Date.parse('2026-12-05T09:15:00.000Z'));
		expect(canWrite('extension.edit')).toBe(false);
		expect(sectionWritable()).toBe(false);
		clearSession();
		expect(session.impersonation).toBeNull();
	});
});
