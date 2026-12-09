/**
 * Your account › Passkeys and the step-up dialog with a passkey, with the
 * real English strings and the recorded answers. The browser's WebAuthn is
 * a stub.
 */
import { fireEvent, render, screen, waitFor, within } from '@testing-library/svelte';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import type { Me } from '../../../src/lib/api/me.ts';
import { removeSecondFactor } from '../../../src/lib/api/users.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import Passkeys from '../../../src/lib/account/Passkeys.svelte';
import StepUpHost from '../../../src/lib/people/StepUpHost.svelte';
import { stepUpRequest, withStepUp } from '../../../src/lib/people/step-up.svelte.ts';
import meFixture from '../../fixtures/accounts/me.json';
import passkeys from '../../fixtures/accounts/passkeys.json';
import stepUp from '../../fixtures/accounts/step-up.json';
import user from '../../fixtures/accounts/user.json';

type Strings = Parameters<typeof setStrings>[2];

const json = (body: unknown, status = 200) =>
	new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

const get = vi.fn();
function webauthn() {
	Object.defineProperty(window, 'isSecureContext', { value: true, configurable: true });
	vi.stubGlobal('PublicKeyCredential', function PublicKeyCredential() {});
	Object.defineProperty(navigator, 'credentials', { value: { get, create: vi.fn() }, configurable: true });
}

const me = (over: Partial<Me> = {}): Me =>
	({
		...meFixture.data,
		second_factor: 'passkey',
		second_factor_methods: ['passkey'],
		passkeys_available: true,
		passkey_rp_id: 'localhost',
		...over
	}) as Me;

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
	get.mockReset();
	webauthn();
});

afterEach(() => {
	vi.unstubAllGlobals();
	stepUpRequest.finish(false);
});

describe('Passkeys on Your account', () => {
	test('lists each passkey with its kind and when it was used, and offers Add', async () => {
		vi.stubGlobal(
			'fetch',
			vi.fn(async () => json(passkeys))
		);
		render(Passkeys, { me: me(), reload: async () => {} });
		expect(await screen.findByText('Laptop')).toBeInTheDocument();
		expect(screen.getByText('Synced passkey')).toBeInTheDocument();
		expect(screen.getByText('Security key, second factor only')).toBeInTheDocument();
		expect(screen.getByText(/not used yet/)).toBeInTheDocument();
		expect(screen.getByRole('button', { name: 'Add a passkey…' })).toBeInTheDocument();
		expect(screen.getByRole('button', { name: 'Actions for Blue key' })).toBeInTheDocument();
	});

	test('at an address passkeys do not work at it says so and offers no Add', async () => {
		vi.stubGlobal(
			'fetch',
			vi.fn(async () => json({ success: true, data: { items: [], total: 0, limit: 0, offset: 0 } }))
		);
		render(Passkeys, { me: me({ passkeys_available: false }), reload: async () => {} });
		expect(await screen.findByText('You have no passkeys yet.')).toBeInTheDocument();
		expect(
			screen.getByText(/Passkeys work only when the console is open at its host name/)
		).toBeInTheDocument();
		expect(screen.queryByRole('button', { name: 'Add a passkey…' })).toBeNull();
	});

	test('a failed load says so with Try again', async () => {
		vi.stubGlobal(
			'fetch',
			vi.fn(async () => json({ success: false, error: 'No connection.', code: 'x' }, 500))
		);
		render(Passkeys, { me: me(), reload: async () => {} });
		expect(await screen.findByText('No connection.')).toBeInTheDocument();
		expect(screen.getByRole('button', { name: /Retry|Try again/ })).toBeInTheDocument();
	});
});

describe('the step-up dialog with a passkey', () => {
	test('an account with only passkeys confirms with one, without a password', async () => {
		get.mockResolvedValue({
			id: 'BwgJ',
			rawId: new Uint8Array([7, 8, 9]).buffer,
			type: 'public-key',
			response: {
				clientDataJSON: new Uint8Array([1]).buffer,
				authenticatorData: new Uint8Array([2]).buffer,
				signature: new Uint8Array([3]).buffer
			},
			getClientExtensionResults: () => ({})
		});
		let stepped = false;
		const fetchMock = vi.fn(async (url: string, _init?: RequestInit) => {
			if (url === '/api/me') return json({ success: true, data: me() });
			if (url === '/api/auth/step-up/passkey')
				return json({
					success: true,
					data: { ceremony: 'c'.repeat(64), options: { publicKey: { challenge: 'AQID' } } }
				});
			if (url === '/api/auth/step-up') {
				stepped = true;
				return json(stepUp);
			}
			if (url === '/api/users/2/second-factor')
				return stepped
					? json(user)
					: json({ success: false, error: 'Confirm it is you first.', code: 'step_up_required' }, 403);
			return json({ success: false, error: 'not found', code: 'not_found' }, 404);
		});
		vi.stubGlobal('fetch', fetchMock);
		render(StepUpHost);
		const done = withStepUp(() => removeSecondFactor('2'));
		const dialog = await screen.findByRole('dialog', { name: 'Confirm it is you' });
		const button = await within(dialog.closest('[role="dialog"]') as HTMLElement).findByRole('button', {
			name: 'Use a passkey'
		});
		expect(within(dialog).queryByLabelText(/Code from your app/)).toBeNull();
		// It asks for the passkey, not for the password again (#198)
		expect(within(dialog).getByText('Confirm this change with your passkey.')).toBeTruthy();
		expect(within(dialog).queryByText('This change needs your password again.')).toBeNull();
		await fireEvent.click(button);
		await done;
		const body = JSON.parse(
			String(fetchMock.mock.calls.find(([u]) => u === '/api/auth/step-up')?.[1]?.body)
		) as Record<string, unknown>;
		expect(body).toEqual({
			passkey: { ceremony: 'c'.repeat(64), credential: expect.objectContaining({ rawId: 'BwgJ' }) }
		});
		await waitFor(() => expect(stepUpRequest.open).toBe(false));
	});
});
