/**
 * Settings › Backups with the real English strings: the tab with the
 * list, the sheet of a new backup, the restore dialog, the schedule and
 * the targets. Requests go to a fake server that keeps what they sent;
 * the answers are fixtures recorded from a seeded server.
 */
import { fireEvent, render, screen, waitFor, within } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import type { Backup, BackupStatus, BackupTarget } from '../../../src/lib/api/backups.ts';
import BackupSheet from '../../../src/lib/backups/BackupSheet.svelte';
import RestoreDialog from '../../../src/lib/backups/RestoreDialog.svelte';
import ScheduleGroup from '../../../src/lib/backups/ScheduleGroup.svelte';
import TargetsGroup from '../../../src/lib/backups/TargetsGroup.svelte';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import BackupsTab from '../../../src/lib/settings/tabs/BackupsTab.svelte';
import { session } from '../../../src/lib/state/session.svelte.ts';
import DialogHost from '../../../src/lib/ui/DialogHost.svelte';
import { fail, fakeServer, ok } from '../public/fake-server.ts';
import backups from '../../fixtures/backups/backups.json';
import status from '../../fixtures/backups/status.json';
import schedule from '../../fixtures/backups/schedule.json';
import targets from '../../fixtures/backups/targets.json';
import operation from '../../fixtures/backups/operation.json';

type Strings = Parameters<typeof setStrings>[2];

let server: ReturnType<typeof fakeServer>;

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
	session.isOwner = true;
	session.permissions = ['backup.view', 'backup.run'];
	server = fakeServer();
});

afterEach(() => {
	vi.unstubAllGlobals();
	session.isOwner = false;
	session.permissions = [];
});

const encrypted = backups.data.items[0] as Backup;
const plain = backups.data.items[1] as Backup;

function serveTab() {
	server.reply('GET /api/backups', { body: backups });
	server.reply('GET /api/backups/status', { body: status }, { body: status });
	server.reply('GET /api/backups/schedule', { body: schedule });
	server.reply('GET /api/backup-targets', { body: targets }, { body: targets });
}

describe('BackupsTab', () => {
	test('lists the backups with their kind and keys, the folder and what a backup holds', async () => {
		serveTab();
		render(BackupsTab);
		const table = await screen.findByRole('table', { name: 'Backups' });
		await waitFor(() => expect(table).toHaveTextContent('Before the phone rollout'));
		expect(within(table).getByText('Encrypted, with keys')).toBeInTheDocument();
		expect(within(table).getByText('Without keys')).toBeInTheDocument();
		expect(within(table).getByText('By the schedule')).toBeInTheDocument();
		expect(screen.getByText(/Backups are kept in \/var\/lib\/neopbx\/backups/)).toBeInTheDocument();
		expect(screen.getByText('A backup made now would hold')).toBeInTheDocument();
		expect(screen.getByRole('button', { name: 'Back up now' })).toBeEnabled();
		expect(await screen.findByRole('table', { name: 'Targets' })).toHaveTextContent('Fernhill NAS');
	});

	test('says so when there is none, and offers no buttons without backup.run', async () => {
		session.isOwner = false;
		session.permissions = ['backup.view'];
		server.reply('GET /api/backups', ok({ items: [], total: 0, limit: 200, offset: 0 }));
		server.reply('GET /api/backups/status', { body: status });
		server.reply('GET /api/backups/schedule', { body: schedule });
		server.reply('GET /api/backup-targets', { body: targets }, { body: targets });
		render(BackupsTab);
		expect(await screen.findByText('There are no backups yet.')).toBeInTheDocument();
		expect(screen.queryByRole('button', { name: 'Back up now' })).toBeNull();
		expect(screen.queryByRole('button', { name: 'Upload backup…' })).toBeNull();
		expect(screen.queryByRole('button', { name: 'Save schedule' })).toBeNull();
	});

	test('a failed load says so with a retry button', async () => {
		server.reply('GET /api/backups', fail(500, 'internal'));
		server.reply('GET /api/backups/status', { body: status });
		render(BackupsTab);
		expect(await screen.findByText('The backups could not be loaded.')).toBeInTheDocument();
		expect(screen.getAllByRole('button', { name: /Retry|Try again/ }).length).toBeGreaterThan(0);
	});

	test('a running backup shows what it does', async () => {
		server.reply('GET /api/backups', { body: backups });
		server.reply(
			'GET /api/backups/status',
			ok({ ...status.data, running: { ...operation.data, step: 'upload' } })
		);
		server.reply('GET /api/backups/schedule', { body: schedule });
		server.reply('GET /api/backup-targets', { body: targets }, { body: targets });
		render(BackupsTab);
		expect(await screen.findByText('A backup is being made')).toBeInTheDocument();
		expect(screen.getByText('Copying to the targets')).toBeInTheDocument();
		expect(screen.getByRole('button', { name: 'Back up now' })).toBeDisabled();
	});
});

describe('BackupSheet', () => {
	test('checks the passphrase, then starts the backup with the targets chosen', async () => {
		server.reply('GET /api/backup-targets', { body: targets });
		server.reply('POST /api/backups', { status: 202, body: operation });
		const onstarted = vi.fn();
		render(BackupSheet, { status: status.data as BackupStatus, onclose: vi.fn(), onstarted });
		const user = userEvent.setup();
		await user.type(screen.getByLabelText('Name'), 'Before the update');
		expect(screen.getByText(/Without a passphrase the backup holds no keys/)).toBeInTheDocument();
		await user.type(screen.getByLabelText('Passphrase', { selector: 'input' }), 'correct horse battery');
		await user.type(screen.getByLabelText('Passphrase again', { selector: 'input' }), 'correct horse batery');
		await user.click(screen.getByRole('button', { name: 'Start backup' }));
		expect(await screen.findByText('The two passphrases are not the same.')).toBeInTheDocument();
		expect(server.posted('POST /api/backups')).toEqual([]);
		await user.clear(screen.getByLabelText('Passphrase again', { selector: 'input' }));
		await user.type(
			screen.getByLabelText('Passphrase again', { selector: 'input' }),
			'correct horse battery'
		);
		await user.click(await screen.findByRole('checkbox', { name: 'Fernhill NAS' }));
		await user.click(screen.getByRole('button', { name: 'Start backup' }));
		await waitFor(() => expect(onstarted).toHaveBeenCalled());
		expect(server.posted('POST /api/backups')).toEqual([
			{ name: 'Before the update', passphrase: 'correct horse battery', leave_out: [], target_ids: ['1'] }
		]);
	});
});

describe('RestoreDialog', () => {
	test('an encrypted backup asks for its passphrase and says what is replaced', async () => {
		server.reply('POST /api/backups/' + encrypted.id + '/restore', { status: 202, body: operation });
		const onstarted = vi.fn();
		render(RestoreDialog, { backup: encrypted, onclose: vi.fn(), onstarted });
		expect(screen.getByText(/Everything on this server is replaced/)).toBeInTheDocument();
		const user = userEvent.setup();
		await user.click(screen.getByRole('button', { name: 'Restore' }));
		expect(await screen.findByText("Enter the backup's passphrase.")).toBeInTheDocument();
		await user.type(screen.getByLabelText('Passphrase', { selector: 'input' }), 'correct horse battery');
		await user.click(screen.getByRole('button', { name: 'Restore' }));
		await waitFor(() => expect(onstarted).toHaveBeenCalled());
		expect(server.posted('POST /api/backups/' + encrypted.id + '/restore')).toEqual([
			{ passphrase: 'correct horse battery' }
		]);
	});

	test("a backup without keys from another server asks for that server's secret", async () => {
		render(RestoreDialog, {
			backup: { ...plain, secret_matches: false },
			onclose: vi.fn(),
			onstarted: vi.fn()
		});
		expect(screen.getByLabelText("The old server's secret")).toBeInTheDocument();
		expect(screen.queryByLabelText('Passphrase', { selector: 'input' })).toBeNull();
	});

	test("the server's refusal shows in the dialog", async () => {
		server.reply(
			'POST /api/backups/' + plain.id + '/restore',
			fail(409, 'backup_busy', 'A backup or restore is running.')
		);
		render(RestoreDialog, { backup: plain, onclose: vi.fn(), onstarted: vi.fn() });
		await fireEvent.click(screen.getByRole('button', { name: 'Restore' }));
		expect(await screen.findByText('A backup or restore is running.')).toBeInTheDocument();
	});
});

describe('ScheduleGroup', () => {
	test('saves the whole schedule once something changed', async () => {
		server.reply('GET /api/backups/schedule', { body: schedule });
		server.reply('GET /api/backup-targets', { body: targets });
		server.reply('PUT /api/backups/schedule', ok({ ...schedule.data, keep_count: 14 }));
		render(ScheduleGroup, { minPassphrase: 12 });
		const save = await screen.findByRole('button', { name: 'Save schedule' });
		expect(save).toBeDisabled();
		const keep = screen.getByLabelText('Backups to keep');
		await fireEvent.input(keep, { target: { value: '14' } });
		expect(save).toBeEnabled();
		await fireEvent.click(save);
		await waitFor(() => expect(server.posted('PUT /api/backups/schedule')).toHaveLength(1));
		expect(server.posted('PUT /api/backups/schedule')[0]).toEqual({
			enabled: true,
			frequency: 'daily',
			time: '02:30',
			weekday: 1,
			keep_count: 14,
			keep_days: 30,
			leave_out: [],
			target_ids: ['1']
		});
	});

	test('refuses to keep nothing', async () => {
		server.reply('GET /api/backups/schedule', { body: schedule });
		server.reply('GET /api/backup-targets', { body: targets });
		render(ScheduleGroup, { minPassphrase: 12 });
		await fireEvent.input(await screen.findByLabelText('Backups to keep'), { target: { value: '0' } });
		await fireEvent.input(screen.getByLabelText('Days to keep'), { target: { value: '0' } });
		expect(screen.getByText(/Keep a number of backups or a number of days/)).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('button', { name: 'Save schedule' }));
		expect(await screen.findByText('Fix the marked settings first.')).toBeInTheDocument();
		expect(server.posted('PUT /api/backups/schedule')).toEqual([]);
	});
});

describe('TargetsGroup', () => {
	test('a test that meets an unknown host key asks to trust it and saves it', async () => {
		const sftp: BackupTarget = {
			...(targets.data.items[0] as BackupTarget),
			id: '2',
			name: 'Offsite SFTP',
			kind: 'sftp',
			path: '',
			host: 'backup.fernhill-it.example',
			port: 22,
			user: 'pbx',
			password_set: true
		};
		server.reply(
			'GET /api/backup-targets',
			ok({ items: [sftp], total: 1, limit: 200, offset: 0 }),
			ok({ items: [sftp], total: 1, limit: 200, offset: 0 })
		);
		server.reply(
			'POST /api/backup-targets/2/test',
			ok({
				ok: false,
				backups_count: 0,
				error_code: 'backup_target_host_key',
				error: 'not trusted',
				host_key: { presented: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExample', fingerprint: 'SHA256:abc' }
			})
		);
		server.reply(
			'PATCH /api/backup-targets/2',
			ok({ ...sftp, host_key: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExample' })
		);
		render(TargetsGroup);
		render(DialogHost);
		const user = userEvent.setup();
		await user.click(await screen.findByRole('button', { name: 'Actions for Offsite SFTP' }));
		await user.click(await screen.findByRole('menuitem', { name: 'Test' }));
		expect(await screen.findByText(/shows the host key SHA256:abc/)).toBeInTheDocument();
		await user.click(screen.getByRole('button', { name: 'Trust this key' }));
		await waitFor(() => expect(server.posted('PATCH /api/backup-targets/2')).toHaveLength(1));
		expect(server.posted('PATCH /api/backup-targets/2')[0]).toMatchObject({
			kind: 'sftp',
			host: 'backup.fernhill-it.example',
			host_key: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExample'
		});
		expect(server.posted('PATCH /api/backup-targets/2')[0]).not.toHaveProperty('password');
	});
});
