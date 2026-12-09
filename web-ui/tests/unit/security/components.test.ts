/**
 * The sheet of a new address on Sign-in and security, with the real
 * English strings: its checks and the server's refusal of a block that
 * holds the own address (the lists, thresholds and limits are tested on
 * their page, tests/unit/settings/security-page.test.ts). Requests go to a
 * fake server that keeps what they sent.
 */
import { render, screen, waitFor } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import AddressSheet from '../../../src/lib/security/AddressSheet.svelte';
import { session } from '../../../src/lib/state/session.svelte.ts';
import { fail, fakeServer, ok } from '../public/fake-server.ts';
import addresses from '../../fixtures/security/addresses.json';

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
