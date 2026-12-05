/**
 * The sign-in page with passkeys and "Forgot your password?": what it
 * offers follows GET /api/auth/state and the browser, and a passkey runs
 * the ceremony against the server (options, the browser's dialog, the
 * answer). The browser's WebAuthn is a stub that answers with fixed bytes.
 */
import { cleanup, render, screen, waitFor } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import { readLoginQuery } from '../../../src/lib/public/login.ts';
import { authState, fail, fakeServer, ok } from './fake-server.ts';

vi.mock('$app/paths', () => ({ resolve: (p: string) => p || '/', asset: (p: string) => '/' + p }));

let server: ReturnType<typeof fakeServer>;
const get = vi.fn();

/** A browser with WebAuthn on a secure page */
function webauthn(on: boolean) {
	Object.defineProperty(window, 'isSecureContext', { value: on, configurable: true });
	if (on) vi.stubGlobal('PublicKeyCredential', function PublicKeyCredential() {});
	else vi.stubGlobal('PublicKeyCredential', undefined);
	Object.defineProperty(navigator, 'credentials', { value: { get, create: vi.fn() }, configurable: true });
}

const assertion = {
	id: 'BwgJ',
	rawId: new Uint8Array([7, 8, 9]).buffer,
	type: 'public-key',
	response: {
		clientDataJSON: new Uint8Array([1]).buffer,
		authenticatorData: new Uint8Array([2]).buffer,
		signature: new Uint8Array([3]).buffer,
		userHandle: new Uint8Array([4]).buffer
	},
	getClientExtensionResults: () => ({})
};

const options = ok({
	ceremony: 'c'.repeat(64),
	options: { publicKey: { challenge: 'AQID', rpId: 'localhost' } }
});
const user = { id: '3', username: 'e2e_user', display_name: 'Ben Schulz' };
const signedIn = ok({ second_factor_required: false, challenge: '', methods: [], must_enrol: false, user });

/** The bodies posted to exactly this path */
const exact = (path: string) =>
	server.sent.filter((s) => s.method === 'POST' && s.url === path).map((s) => s.body);

beforeEach(() => {
	server = fakeServer();
	get.mockReset();
});

afterEach(() => {
	cleanup();
	vi.unstubAllGlobals();
});

async function view() {
	const { setCsrfToken } = await import('../../../src/lib/api/client.ts');
	setCsrfToken('');
	const LoginView = (await import('../../../src/lib/public/LoginView.svelte')).default;
	const go = vi.fn();
	render(LoginView, { query: readLoginQuery(''), go });
	await waitFor(() => expect(screen.getByLabelText(/^auth\.username/)).toBeInTheDocument());
	return go;
}

describe('sign-in with a passkey alone', () => {
	test('is offered when the server allows it and the browser can, and signs in', async () => {
		webauthn(true);
		get.mockResolvedValue(assertion);
		server.reply('GET /api/auth/state', authState({ passkey_sign_in: true }));
		server.reply('POST /api/auth/passkey/options', options);
		server.reply('POST /api/auth/passkey', signedIn);
		const go = await view();
		await userEvent.click(screen.getByRole('button', { name: 'auth.passkey_sign_in' }));
		await waitFor(() => expect(go).toHaveBeenCalledWith('/'));
		expect(server.posted('POST /api/auth/passkey/options')).toEqual([{}]);
		const [answer] = exact('/api/auth/passkey');
		expect(answer).toMatchObject({
			ceremony: 'c'.repeat(64),
			remember: false,
			credential: { rawId: 'BwgJ' }
		});
		expect(answer).not.toHaveProperty('challenge');
	});

	test('is not offered when the server says no, or the browser cannot', async () => {
		webauthn(true);
		server.reply('GET /api/auth/state', authState({ passkey_sign_in: false }));
		await view();
		expect(screen.queryByRole('button', { name: 'auth.passkey_sign_in' })).toBeNull();
		cleanup();
		webauthn(false);
		server.reply('GET /api/auth/state', authState({ passkey_sign_in: true }));
		await view();
		expect(screen.queryByRole('button', { name: 'auth.passkey_sign_in' })).toBeNull();
	});

	test('a closed passkey dialog says so and stays on the page', async () => {
		webauthn(true);
		get.mockRejectedValue(new DOMException('closed', 'NotAllowedError'));
		server.reply('GET /api/auth/state', authState({ passkey_sign_in: true }));
		server.reply('POST /api/auth/passkey/options', options);
		const go = await view();
		await userEvent.click(screen.getByRole('button', { name: 'auth.passkey_sign_in' }));
		await waitFor(() => expect(screen.getByRole('alert')).toHaveTextContent('auth.passkey_cancelled'));
		expect(go).not.toHaveBeenCalled();
		expect(exact('/api/auth/passkey')).toEqual([]);
	});
});

describe('a passkey as the second step', () => {
	test('an account with only passkeys gets the passkey button first, and the challenge goes along', async () => {
		webauthn(true);
		get.mockResolvedValue(assertion);
		server.reply('GET /api/auth/state', authState());
		server.reply(
			'POST /api/auth/login',
			ok({
				second_factor_required: true,
				challenge: 'x'.repeat(64),
				methods: ['passkey', 'recovery_code'],
				must_enrol: false,
				user: null
			})
		);
		server.reply('POST /api/auth/passkey/options', options);
		server.reply('POST /api/auth/passkey', signedIn);
		const go = await view();
		await userEvent.type(screen.getByLabelText(/^auth\.username/), 'e2e_user');
		await userEvent.type(screen.getByLabelText(/^auth\.password/), 'secret-pass{Enter}');
		await waitFor(() => expect(screen.getByText('auth.passkey_intro')).toBeInTheDocument());
		expect(screen.queryByLabelText(/^auth\.code/)).toBeNull();
		await userEvent.click(screen.getByRole('button', { name: 'auth.use_passkey' }));
		await waitFor(() => expect(go).toHaveBeenCalledWith('/'));
		expect(server.posted('POST /api/auth/passkey/options')).toEqual([{ challenge: 'x'.repeat(64) }]);
		expect(exact('/api/auth/passkey')[0]).toMatchObject({ challenge: 'x'.repeat(64) });
	});

	test('a refused passkey says why and keeps the step', async () => {
		webauthn(true);
		get.mockResolvedValue(assertion);
		server.reply('GET /api/auth/state', authState());
		server.reply(
			'POST /api/auth/login',
			ok({
				second_factor_required: true,
				challenge: 'x'.repeat(64),
				methods: ['totp', 'passkey', 'recovery_code'],
				must_enrol: false,
				user: null
			})
		);
		server.reply('POST /api/auth/passkey/options', options);
		server.reply(
			'POST /api/auth/passkey',
			fail(401, 'passkey_not_accepted', 'The passkey was not accepted. Try again.')
		);
		await view();
		await userEvent.type(screen.getByLabelText(/^auth\.username/), 'e2e_user');
		await userEvent.type(screen.getByLabelText(/^auth\.password/), 'secret-pass{Enter}');
		await waitFor(() => expect(screen.getByLabelText(/^auth\.code/)).toBeInTheDocument());
		await userEvent.click(screen.getByRole('button', { name: 'auth.use_passkey' }));
		await waitFor(() =>
			expect(screen.getByRole('alert')).toHaveTextContent('The passkey was not accepted. Try again.')
		);
		expect(screen.getByLabelText(/^auth\.code/)).toBeInTheDocument();
	});
});

describe('Forgot your password?', () => {
	test('links to the request page only when the server can send mail', async () => {
		webauthn(false);
		server.reply('GET /api/auth/state', authState({ password_reset: true }));
		await view();
		expect(screen.getByRole('link', { name: 'auth.forgot_password' })).toHaveAttribute(
			'href',
			'/set-password'
		);
		cleanup();
		server.reply('GET /api/auth/state', authState({ password_reset: false }));
		await view();
		expect(screen.queryByRole('link', { name: 'auth.forgot_password' })).toBeNull();
	});
});
