/**
 * The Security page's parts with the real English strings: the address
 * list with its states, the sheet of a new entry and the server's refusal
 * of a block that holds the own address, the thresholds, and the limits
 * with a department's own values. Requests go to a fake server that keeps
 * what they sent; the answers are fixtures recorded from a seeded server.
 */
import { render, screen, waitFor, within } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import AddressSheet from '../../../src/lib/security/AddressSheet.svelte';
import AddressesTab from '../../../src/lib/security/AddressesTab.svelte';
import LimitsTab from '../../../src/lib/security/LimitsTab.svelte';
import ProtectionTab from '../../../src/lib/security/ProtectionTab.svelte';
import { session } from '../../../src/lib/state/session.svelte.ts';
import { fail, fakeServer, ok } from '../public/fake-server.ts';
import addresses from '../../fixtures/security/addresses.json';
import callLimits from '../../fixtures/security/call-limits.json';
import settings from '../../fixtures/security/settings.json';
import status from '../../fixtures/security/status.json';

type Strings = Parameters<typeof setStrings>[2];

let server: ReturnType<typeof fakeServer>;

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
	session.isOwner = true;
	session.permissions = ['server.config'];
	server = fakeServer();
});

afterEach(() => {
	vi.unstubAllGlobals();
	session.isOwner = false;
	session.permissions = [];
});

describe('AddressesTab', () => {
	test('lists the entries with what they do, why and when they end', async () => {
		server.reply('GET /api/security/addresses', { body: addresses });
		server.reply('GET /api/security/status', { body: status });
		render(AddressesTab);
		const table = await screen.findByRole('table', { name: 'Blocked and allowed addresses' });
		await waitFor(() => expect(table).toHaveTextContent('203.0.113.0/24'));
		expect(within(table).getByText('Scanner network seen on the test instance')).toBeInTheDocument();
		expect(within(table).getByText('Wrong SIP passwords')).toBeInTheDocument();
		expect(within(table).getAllByText('Blocked').length).toBeGreaterThan(1);
		expect(within(table).getByText('Allowed')).toBeInTheDocument();
		expect(screen.getByText(/Your address: 127\.0\.0\.1\./)).toBeInTheDocument();
		expect(screen.getByText(/Automatic SIP blocks are off/)).toBeInTheDocument();
	});

	test('says so when nothing is on the list, and when the list fails', async () => {
		server.reply('GET /api/security/addresses', ok({ items: [], total: 0, limit: 50, offset: 0 }));
		server.reply('GET /api/security/status', { body: status });
		const { unmount } = render(AddressesTab);
		expect(await screen.findByText('No address is blocked or allowed.')).toBeInTheDocument();
		unmount();
		server.reply('GET /api/security/addresses', fail(500, 'internal'));
		server.reply('GET /api/security/status', { body: status });
		render(AddressesTab);
		expect(await screen.findByText('The address list could not be loaded.')).toBeInTheDocument();
	});

	test('offers no changes without write access', async () => {
		session.isOwner = false;
		session.permissions = [];
		server.reply('GET /api/security/addresses', { body: addresses });
		server.reply('GET /api/security/status', { body: status });
		render(AddressesTab);
		await screen.findByRole('table', { name: 'Blocked and allowed addresses' });
		expect(screen.queryByRole('button', { name: 'Add address' })).toBeNull();
	});
});

describe('AddressSheet', () => {
	test('sends the block with its reason and end, and checks the address first', async () => {
		const user = userEvent.setup();
		const added = vi.fn();
		server.reply('POST /api/security/addresses', ok({ ...addresses.data.items[0], id: '9' }));
		render(AddressSheet, { yourAddress: '192.0.2.10', onclose: () => {}, onadded: added });
		await user.click(screen.getByRole('button', { name: 'Add' }));
		expect(await screen.findByText('Enter an address.')).toBeInTheDocument();
		await user.type(screen.getByLabelText(/Address, network or range/), 'pbx.example.com');
		await user.click(screen.getByRole('button', { name: 'Add' }));
		expect(await screen.findByText('This is no address, network or range.')).toBeInTheDocument();
		expect(server.posted('POST /api/security/addresses')).toHaveLength(0);
		await user.clear(screen.getByLabelText(/Address, network or range/));
		await user.type(screen.getByLabelText(/Address, network or range/), '198.51.100.0/24');
		await user.type(screen.getByLabelText('Reason'), 'Scans at night');
		await user.selectOptions(screen.getByLabelText('Ends'), 'day');
		await user.click(screen.getByRole('button', { name: 'Add' }));
		await waitFor(() => expect(added).toHaveBeenCalled());
		const [body] = server.posted('POST /api/security/addresses') as Record<string, unknown>[];
		expect(body).toMatchObject({ action: 'block', address: '198.51.100.0/24', reason: 'Scans at night' });
		expect(String(body!.expires_at)).toMatch(/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z$/);
		expect(
			screen.getByText('Your own address is 192.0.2.10. A block that holds it is refused.')
		).toBeInTheDocument();
	});

	test("says the server's sentence when the block would shut out the own address", async () => {
		const user = userEvent.setup();
		server.reply(
			'POST /api/security/addresses',
			fail(409, 'security_locks_you_out', 'This would block your own address.')
		);
		render(AddressSheet, { yourAddress: '192.0.2.10', onclose: () => {}, onadded: vi.fn() });
		await user.type(screen.getByLabelText(/Address, network or range/), '192.0.2.0/24');
		await user.click(screen.getByRole('button', { name: 'Add' }));
		expect(await screen.findByText('This would block your own address.')).toBeInTheDocument();
	});
});

describe('ProtectionTab', () => {
	test('shows the thresholds in minutes and saves the change in seconds', async () => {
		const user = userEvent.setup();
		server.reply('GET /api/security/settings', { body: settings });
		server.reply('PATCH /api/security/settings', ok({ ...settings.data, sip_block_seconds: 1800 }));
		render(ProtectionTab);
		const block = (await screen.findAllByLabelText('Block time in minutes'))[0]!;
		expect(block).toHaveValue(1440);
		await user.clear(block);
		await user.type(block, '30');
		await user.click(await screen.findByRole('button', { name: /^Save/ }));
		await waitFor(() => expect(server.posted('PATCH /api/security/settings')).toHaveLength(1));
		expect(server.posted('PATCH /api/security/settings')[0]).toEqual({ sip_block_seconds: 1800 });
	});
});

describe('LimitsTab', () => {
	test('shows each department with the limits that apply and whether they are its own', async () => {
		server.reply('GET /api/security/call-limits', { body: callLimits });
		server.reply(
			'GET /api/security/countries',
			ok([
				{ code: '31', regions: ['NL'] },
				{ code: '41', regions: ['CH'] },
				{ code: '43', regions: ['AT'] }
			])
		);
		render(LimitsTab);
		const table = await screen.findByRole('table', { name: 'Departments' });
		const sales = within(table).getByText('Sales').closest('tr')!;
		expect(sales).toHaveTextContent('Own limits');
		expect(sales).toHaveTextContent('2 calls at once');
		const support = within(table).getByText('Support').closest('tr')!;
		expect(support).toHaveTextContent("The server's limits");
		expect(support).toHaveTextContent('3 calls at once');
		expect(support).toHaveTextContent('Netherlands, Switzerland, and Austria');
		expect(screen.getByLabelText('Longest outside call in minutes')).toHaveValue(180);
	});
});
