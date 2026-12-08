/**
 * Settings › System with the real English strings: each tab reads the
 * answers recorded from a seeded server (tests/fixtures/system) through a
 * fake server that keeps what the page sent.
 */
import { fireEvent, render, screen, waitFor, within } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import { session } from '../../../src/lib/state/session.svelte.ts';
import AdvancedTab from '../../../src/routes/(console)/admin/settings/backup/system/AdvancedTab.svelte';
import AlertsTab from '../../../src/routes/(console)/admin/settings/backup/system/AlertsTab.svelte';
import MailTemplateSheet from '../../../src/routes/(console)/admin/settings/backup/system/MailTemplateSheet.svelte';
import StandbyTab from '../../../src/routes/(console)/admin/settings/backup/system/StandbyTab.svelte';
import StorageTab from '../../../src/routes/(console)/admin/settings/backup/system/StorageTab.svelte';
import UpdatesTab from '../../../src/routes/(console)/admin/settings/backup/system/UpdatesTab.svelte';
import { fakeServer, ok } from '../public/fake-server.ts';
import alerts from '../../fixtures/system/alerts.json';
import mailTemplate from '../../fixtures/system/mail-template.json';
import parameters from '../../fixtures/system/parameters.json';
import standby from '../../fixtures/system/standby.json';
import storage from '../../fixtures/system/storage.json';
import updates from '../../fixtures/system/updates.json';

type Strings = Parameters<typeof setStrings>[2];

let server: ReturnType<typeof fakeServer>;

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
	session.isOwner = true;
	session.permissions = ['server.config', 'backup.restore'];
	server = fakeServer();
});

afterEach(() => {
	vi.unstubAllGlobals();
	session.isOwner = false;
	session.permissions = [];
});

describe('UpdatesTab', () => {
	test('says the build has no release key and offers no install', async () => {
		server.reply('GET /api/system/updates', { body: updates });
		render(UpdatesTab);
		expect(await screen.findByText(/This build has no release key/)).toBeInTheDocument();
		expect(screen.getByText(updates.data.version)).toBeInTheDocument();
		expect(screen.queryByRole('button', { name: /^Install / })).toBeNull();
	});

	test('offers the install of a newer release when the server can install it', async () => {
		const available = {
			...updates.data,
			key_configured: true,
			checked_at: '2026-12-06T10:00:00.000Z',
			available: {
				version: '9.0.0',
				created_at: '2026-12-05T08:00:00.000Z',
				prerelease: false,
				page_url: 'https://example.com/r'
			},
			can_install: true
		};
		server.reply('GET /api/system/updates', ok(available));
		render(UpdatesTab);
		expect(await screen.findByRole('button', { name: 'Install 9.0.0…' })).toBeInTheDocument();
		expect(screen.getByText('NeoPBX 9.0.0 is available.')).toBeInTheDocument();
	});
});

describe('StorageTab', () => {
	test('lists each kind of data with its retention and where it is set', async () => {
		server.reply('GET /api/system/storage', { body: storage });
		render(StorageTab);
		const table = await screen.findByRole('table', { name: 'What the data takes' });
		const recordings = within(table).getByRole('row', { name: /Recordings/ });
		expect(recordings).toHaveTextContent('Days: 90');
		expect(within(recordings).getByRole('link', { name: 'Change' })).toHaveAttribute(
			'href',
			expect.stringContaining('/admin/settings/recording')
		);
		expect(within(table).getByRole('row', { name: /Database/ })).toHaveTextContent('No retention setting');
		expect(screen.getByText('/var/lib/neopbx/data')).toBeInTheDocument();
	});

	test('refuses a full limit above the low one without asking the server, and saves good limits', async () => {
		server.reply('GET /api/system/storage', { body: storage }, { body: storage });
		server.reply('PUT /api/settings/storage', ok({ low_free_percent: 20, full_free_percent: 5 }));
		render(StorageTab);
		const full = await screen.findByLabelText(/^Almost full below/);
		await fireEvent.input(full, { target: { value: '20' } });
		await userEvent.click(screen.getByRole('button', { name: 'Save' }));
		expect(await screen.findByText(/The second limit must be from 1 to 49/)).toBeInTheDocument();
		expect(server.posted('PUT /api/settings/storage')).toEqual([]);

		await fireEvent.input(full, { target: { value: '5' } });
		await fireEvent.input(screen.getByLabelText(/^Getting full below/), { target: { value: '20' } });
		await userEvent.click(screen.getByRole('button', { name: 'Save' }));
		await waitFor(() =>
			expect(server.posted('PUT /api/settings/storage')).toEqual([
				{ low_free_percent: 20, full_free_percent: 5 }
			])
		);
		expect(await screen.findByText('Saved.')).toBeInTheDocument();
	});
});

describe('AlertsTab', () => {
	test('saves the topics and the extra addresses, one per line, each once', async () => {
		server.reply('GET /api/settings/alerts', { body: alerts });
		server.reply('PUT /api/settings/alerts', { body: alerts });
		render(AlertsTab);
		const box = await screen.findByLabelText('More addresses');
		expect(box).toHaveValue('it-alerts@fernhill.example');
		await userEvent.click(screen.getByRole('checkbox', { name: 'A trunk goes down' }));
		await fireEvent.input(box, {
			target: { value: 'it-alerts@fernhill.example\noncall@fernhill.example, IT-alerts@fernhill.example' }
		});
		await userEvent.click(screen.getByRole('button', { name: 'Save' }));
		await waitFor(() => expect(server.posted('PUT /api/settings/alerts')).toHaveLength(1));
		const body = server.posted('PUT /api/settings/alerts')[0]!;
		expect(body.addresses).toEqual(['it-alerts@fernhill.example', 'oncall@fernhill.example']);
		expect((body.topics as Record<string, boolean>).trunk_down).toBe(true);
	});

	test('refuses a line that is no address', async () => {
		server.reply('GET /api/settings/alerts', { body: alerts });
		render(AlertsTab);
		await fireEvent.input(await screen.findByLabelText('More addresses'), {
			target: { value: 'not an address' }
		});
		await userEvent.click(screen.getByRole('button', { name: 'Save' }));
		expect(await screen.findByText('Each line must be one mail address.')).toBeInTheDocument();
		expect(server.posted('PUT /api/settings/alerts')).toEqual([]);
	});
});

describe('MailTemplateSheet', () => {
	test('a variable the default does not have blocks the save; a good change sends only that text', async () => {
		server.reply('GET /api/mail-templates/voicemail_quota', { body: mailTemplate });
		server.reply('PUT /api/mail-templates/voicemail_quota', { body: mailTemplate });
		render(MailTemplateSheet, {
			name: 'voicemail_quota',
			title: 'Voicemail is {percent}% full',
			lang: 'en',
			langName: 'English',
			onclose: () => {}
		});
		const subject = await screen.findByLabelText('Subject: subject');
		expect(screen.getByText('Language: English')).toBeInTheDocument();
		await fireEvent.input(subject, { target: { value: 'Full for {name}' } });
		expect(await screen.findByText('Not a variable of this text: {name}')).toBeInTheDocument();
		expect(screen.getByRole('button', { name: 'Save' })).toBeDisabled();

		await fireEvent.input(subject, { target: { value: 'Fernhill voicemail at {percent}%' } });
		await userEvent.click(screen.getByRole('button', { name: 'Save' }));
		await waitFor(() =>
			expect(server.posted('PUT /api/mail-templates/voicemail_quota')).toEqual([
				{ lang: 'en', texts: { 'server.mail.voicemail_quota.subject': 'Fernhill voicemail at {percent}%' } }
			])
		);
	});
});

describe('AdvancedTab', () => {
	test('lists the settings with their source and sends the search to the server', async () => {
		server.reply('GET /api/system/parameters', { body: parameters }, { body: parameters });
		render(AdvancedTab);
		const table = await screen.findByRole('table', { name: 'Advanced settings' });
		expect((await within(table).findByText('NEOPBX_DATA_DIR')).closest('tr')).toHaveTextContent(
			'Environment'
		);
		await fireEvent.input(screen.getByRole('searchbox', { name: 'Search settings' }), {
			target: { value: 'secret' }
		});
		await waitFor(() => expect(server.sent.some((s) => s.url.includes('q=secret'))).toBe(true), {
			timeout: 2000
		});
	});
});

describe('StandbyTab', () => {
	test('says the server is active, and a system admin without backup.restore gets no save', async () => {
		session.isOwner = false;
		session.permissions = ['server.config'];
		server.reply('GET /api/system/standby', { body: standby });
		server.reply('GET /api/backup-targets', ok({ items: [], total: 0, limit: 200, offset: 0 }));
		render(StandbyTab);
		expect(await screen.findByText('This server is the active server.')).toBeInTheDocument();
		expect(screen.getByLabelText('Role')).toBeDisabled();
		expect(screen.queryByRole('button', { name: 'Save' })).toBeNull();
	});

	test('checks the address of the active server before it saves', async () => {
		server.reply('GET /api/system/standby', { body: standby });
		server.reply(
			'GET /api/backup-targets',
			ok({ items: [{ id: '1', name: 'Fernhill NAS' }], total: 1, limit: 200, offset: 0 })
		);
		render(StandbyTab);
		await userEvent.selectOptions(await screen.findByLabelText('Role'), 'standby');
		await fireEvent.input(screen.getByLabelText('Address of the active server'), {
			target: { value: 'pbx.fernhill.example' }
		});
		await userEvent.click(screen.getByRole('button', { name: 'Save' }));
		expect(
			await screen.findByText('Enter an address that starts with https:// or http://.')
		).toBeInTheDocument();
		expect(server.posted('PUT /api/system/standby')).toEqual([]);
	});
});
