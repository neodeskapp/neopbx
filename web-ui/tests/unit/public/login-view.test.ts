import { cleanup, render, screen, waitFor } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import { readLoginQuery } from '../../../src/lib/public/login.ts';
import { authState, fail, fakeServer, ok } from './fake-server.ts';

vi.mock('$app/paths', () => ({ resolve: (p: string) => p || '/', asset: (p: string) => '/' + p }));

const LoginView = (await import('../../../src/lib/public/LoginView.svelte')).default;
const { setCsrfToken } = await import('../../../src/lib/api/client.ts');

let server: ReturnType<typeof fakeServer>;

beforeEach(() => {
	server = fakeServer();
	setCsrfToken('');
});

afterEach(() => {
	cleanup();
	vi.unstubAllGlobals();
});

/** A field by its label; a required field's label also says so */
const field = (key: string) => screen.getByLabelText(new RegExp('^' + key.replaceAll('.', '\\.')));

const user = { id: '3', username: 'e2e_manager', display_name: 'Mira Novak' };
const signedIn = ok({ second_factor_required: false, challenge: '', methods: [], must_enrol: false, user });

async function ready(search = '') {
	const go = vi.fn();
	render(LoginView, { query: readLoginQuery(search), go });
	await waitFor(() => expect(field('auth.username')).toBeInTheDocument());
	return go;
}

async function typePassword(name = 'e2e_manager', password = 'secret-pass') {
	await userEvent.type(field('auth.username'), name);
	await userEvent.type(field('auth.password'), password);
}

describe('before the form', () => {
	test('a new server goes to the first-run setup', async () => {
		server.reply('GET /api/auth/state', authState({ setup_needed: true }));
		const go = vi.fn();
		render(LoginView, { query: readLoginQuery(''), go });
		await waitFor(() => expect(go).toHaveBeenCalledWith('/setup', true));
	});

	test('a browser that is signed in goes on to where it was going', async () => {
		server.reply('GET /api/auth/state', authState({ signed_in: true }));
		const go = vi.fn();
		render(LoginView, { query: readLoginQuery('?return=%2F%3Ftab%3Dcalls'), go });
		await waitFor(() => expect(go).toHaveBeenCalledWith('/?tab=calls', true));
	});

	test('a server that does not answer gets one sentence and Try again', async () => {
		server.reply(
			'GET /api/auth/state',
			{ status: 503, body: {} },
			{ status: 503, body: {} },
			{ status: 503, body: {} }
		);
		render(LoginView, { query: readLoginQuery(''), go: vi.fn() });
		await waitFor(() => expect(screen.getByText('errors.network')).toBeInTheDocument(), {
			timeout: 3000
		});
		server.reply('GET /api/auth/state', authState());
		await userEvent.click(screen.getByRole('button', { name: 'errors.try_again' }));
		await waitFor(() => expect(field('auth.username')).toBeInTheDocument());
	});
});

describe('the password', () => {
	test('a sign-in goes to the return path, with the CSRF token of the state', async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply('POST /api/auth/login', signedIn);
		const go = await ready('?return=%2F%3Ftab%3Dcalls');
		await typePassword(' e2e_manager ');
		await userEvent.click(screen.getByRole('checkbox', { name: 'auth.remember_me' }));
		await userEvent.click(screen.getByRole('button', { name: 'auth.sign_in' }));
		await waitFor(() => expect(go).toHaveBeenCalledWith('/?tab=calls'));
		const login = server.sent.find((s) => s.url === '/api/auth/login')!;
		expect(login.body).toEqual({ username: 'e2e_manager', password: 'secret-pass', remember: true });
		expect(login.csrf).toBe('csrf-before');
	});

	test('without a return path the start page', async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply('POST /api/auth/login', signedIn);
		const go = await ready('?return=%2F%2Fevil.example');
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await waitFor(() => expect(go).toHaveBeenCalledWith('/'));
	});

	test('an empty field is named and nothing is sent', async () => {
		server.reply('GET /api/auth/state', authState());
		await ready();
		await userEvent.click(screen.getByRole('button', { name: 'auth.sign_in' }));
		expect(screen.getByRole('alert')).toHaveTextContent('auth.enter_username');
		expect(field('auth.username')).toHaveAttribute('aria-invalid', 'true');
		expect(field('auth.username')).toHaveFocus();
		await userEvent.type(field('auth.username'), 'someone{Enter}');
		expect(screen.getByRole('alert')).toHaveTextContent('auth.enter_password');
		expect(field('auth.password')).toHaveFocus();
		expect(server.posted('POST /api/auth/login')).toHaveLength(0);
	});

	test("a wrong password shows the server's sentence and selects the password", async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply('POST /api/auth/login', fail(401, 'invalid_credentials', 'Wrong username or password.'));
		const go = await ready();
		await typePassword('e2e_manager', 'wrong-pass');
		await userEvent.keyboard('{Enter}');
		await waitFor(() => expect(screen.getByRole('alert')).toHaveTextContent('Wrong username or password.'));
		expect(field('auth.password')).toHaveFocus();
		const input = field('auth.password') as HTMLInputElement;
		expect([input.selectionStart, input.selectionEnd]).toEqual([0, 'wrong-pass'.length]);
		expect(go).not.toHaveBeenCalled();
	});

	test("the lockout says the server's sentence; the rate limiter the page's", async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply(
			'POST /api/auth/login',
			fail(429, 'account_locked', 'Too many failed sign-ins for this account from your address.'),
			fail(429, 'login_rate_limited', 'Too many sign-in attempts. Wait 15 minutes and try again.')
		);
		await ready();
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await waitFor(() =>
			expect(screen.getByRole('alert')).toHaveTextContent('Too many failed sign-ins for this account')
		);
		await userEvent.keyboard('{Enter}');
		await waitFor(() => expect(screen.getByRole('alert')).toHaveTextContent('auth.too_many_attempts'));
	});

	test('the reason a session ended is a status above the form, gone after a refusal', async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply('POST /api/auth/login', fail(401, 'invalid_credentials', 'Wrong username or password.'));
		await ready('?expired=1&reason=session_idle');
		expect(screen.getByRole('status')).toHaveTextContent('auth.ended_idle');
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await waitFor(() => expect(screen.getByRole('alert')).toBeInTheDocument());
		expect(screen.queryByText('auth.ended_idle')).toBeNull();
	});

	test('Show shows the password as text and says what it does', async () => {
		server.reply('GET /api/auth/state', authState());
		await ready();
		const input = field('auth.password');
		expect(input).toHaveAttribute('type', 'password');
		const show = screen.getByRole('button', { name: 'auth.show_password' });
		expect(show).toHaveAttribute('aria-controls', input.id);
		await userEvent.click(show);
		expect(input).toHaveAttribute('type', 'text');
		expect(screen.getByRole('button', { name: 'auth.hide_password' })).toHaveAttribute(
			'aria-pressed',
			'true'
		);
	});
});

describe('the second factor', () => {
	const challenge = ok({
		second_factor_required: true,
		challenge: 'ch-1',
		methods: ['totp', 'recovery_code'],
		must_enrol: false,
		user: null
	});

	test('the sixth digit sends the code with the challenge', async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply('POST /api/auth/login', challenge);
		server.reply('POST /api/auth/login/second-factor', signedIn);
		const go = await ready('?return=%2Fsettings');
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await waitFor(() => expect(field('auth.code')).toHaveFocus());
		expect(screen.getByRole('heading', { level: 1 })).toHaveTextContent('auth.second_title');
		await userEvent.type(field('auth.code'), '123 456');
		await waitFor(() => expect(go).toHaveBeenCalledWith('/settings'));
		expect(server.posted('POST /api/auth/login/second-factor')).toEqual([
			{ challenge: 'ch-1', code: '123456' }
		]);
	});

	test('a recovery code instead', async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply('POST /api/auth/login', challenge);
		server.reply('POST /api/auth/login/second-factor', signedIn);
		const go = await ready();
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await userEvent.click(await screen.findByRole('button', { name: 'auth.use_recovery' }));
		expect(field('auth.recovery_code')).toHaveFocus();
		await userEvent.type(field('auth.recovery_code'), 'ABCDE-FGH23{Enter}');
		await waitFor(() => expect(go).toHaveBeenCalledWith('/'));
		expect(server.posted('POST /api/auth/login/second-factor')).toEqual([
			{ challenge: 'ch-1', code: 'ABCDE-FGH23' }
		]);
	});

	test('a wrong code says so and empties the field', async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply('POST /api/auth/login', challenge);
		server.reply(
			'POST /api/auth/login/second-factor',
			fail(401, 'code_invalid', 'The code is wrong or was used already.')
		);
		const go = await ready();
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await userEvent.type(await screen.findByLabelText(/^auth\.code/), '111111');
		await waitFor(() => expect(screen.getByRole('alert')).toHaveTextContent('The code is wrong'));
		expect(field('auth.code')).toHaveValue('');
		expect(field('auth.code')).toHaveFocus();
		expect(go).not.toHaveBeenCalled();
	});

	test('an ended challenge goes back to the password with the reason', async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply('POST /api/auth/login', challenge);
		server.reply(
			'POST /api/auth/login/second-factor',
			fail(401, 'challenge_ended', 'The sign-in step has ended.')
		);
		await ready();
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await userEvent.type(await screen.findByLabelText(/^auth\.code/), '111111');
		await waitFor(() => expect(field('auth.password')).toHaveFocus());
		expect(screen.getByRole('alert')).toHaveTextContent('The sign-in step has ended.');
	});
});

describe('the mandatory second factor', () => {
	test('set up before the sign-in ends: QR code, key, first code, then the recovery codes', async () => {
		server.reply(
			'GET /api/auth/state',
			authState(),
			authState({ signed_in: true, csrf_token: 'csrf-after' })
		);
		server.reply(
			'POST /api/auth/login',
			ok({ second_factor_required: false, challenge: '', methods: [], must_enrol: true, user })
		);
		server.reply(
			'POST /api/me/second-factor/totp',
			ok({
				secret: 'JBSWY3DPEHPK3PXP',
				otpauth_uri: 'otpauth://totp/NeoPBX:e2e_manager?secret=JBSWY3DPEHPK3PXP'
			})
		);
		server.reply(
			'POST /api/me/second-factor/totp/confirm',
			fail(400, 'code_invalid', 'The code is wrong or was used already.'),
			ok({ recovery_codes: ['AAAA-BBBB', 'CCCC-DDDD'] })
		);
		const go = await ready('?return=%2Fsettings');
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await waitFor(() =>
			expect(screen.getByRole('heading', { level: 1 })).toHaveTextContent('auth.enrol_title')
		);
		expect(screen.getByRole('img', { name: 'auth.qr_label' })).toBeInTheDocument();
		expect(screen.getByText('JBSWY3DPEHPK3PXP')).toBeInTheDocument();
		// The session's own CSRF token, not the one from before the sign-in
		expect(server.sent.find((s) => s.url === '/api/me/second-factor/totp')!.csrf).toBe('csrf-after');

		await userEvent.type(field('auth.code'), '000000');
		await waitFor(() => expect(screen.getByRole('alert')).toHaveTextContent('The code is wrong'));
		await userEvent.type(field('auth.code'), '123456');
		await waitFor(() =>
			expect(screen.getByRole('heading', { level: 1 })).toHaveTextContent('auth.codes_title')
		);
		expect(screen.getByRole('heading', { level: 1 })).toHaveFocus();
		expect(screen.getByRole('list', { name: 'auth.codes_list' })).toHaveTextContent('AAAA-BBBBCCCC-DDDD');
		expect(go).not.toHaveBeenCalled();
		await userEvent.click(screen.getByRole('button', { name: 'auth.codes_saved' }));
		expect(go).toHaveBeenCalledWith('/settings');
	});

	test('a reload in the middle of the set-up comes back to it, without the password', async () => {
		server.reply(
			'GET /api/auth/state',
			authState({ signed_in: true, must_enrol: true, csrf_token: 'csrf-session' }),
			authState({ signed_in: true, must_enrol: true, csrf_token: 'csrf-session' })
		);
		server.reply(
			'POST /api/me/second-factor/totp',
			ok({ secret: 'JBSWY3DPEHPK3PXP', otpauth_uri: 'otpauth://totp/x?secret=JBSWY3DPEHPK3PXP' })
		);
		server.reply('POST /api/me/second-factor/totp/confirm', ok({ recovery_codes: ['AAAAA-BBBBB'] }));
		const go = vi.fn();
		render(LoginView, { query: readLoginQuery('?return=%2Fsettings'), go });
		await waitFor(() =>
			expect(screen.getByRole('heading', { level: 1 })).toHaveTextContent('auth.enrol_title')
		);
		expect(screen.queryByLabelText(/^auth\.password/)).toBeNull();
		await userEvent.type(await screen.findByLabelText(/^auth\.code/), '123456');
		await userEvent.click(await screen.findByRole('button', { name: 'auth.codes_saved' }));
		expect(go).toHaveBeenCalledWith('/settings');
	});

	test('Back to sign in ends the half-signed-in session, and the next sign-in has a new CSRF token', async () => {
		server.reply(
			'GET /api/auth/state',
			authState({ signed_in: true, must_enrol: true, csrf_token: 'csrf-session' }),
			authState({ signed_in: true, must_enrol: true, csrf_token: 'csrf-session' }),
			authState({ csrf_token: 'csrf-after' })
		);
		server.reply(
			'POST /api/me/second-factor/totp',
			ok({ secret: 'JBSWY3DPEHPK3PXP', otpauth_uri: 'otpauth://totp/x?secret=JBSWY3DPEHPK3PXP' })
		);
		server.reply('POST /api/auth/logout', ok());
		server.reply('POST /api/auth/login', signedIn);
		render(LoginView, { query: readLoginQuery(''), go: vi.fn() });
		await waitFor(() => expect(screen.getByText('JBSWY3DPEHPK3PXP')).toBeInTheDocument());
		await userEvent.click(screen.getByRole('button', { name: 'auth.back_to_sign_in' }));
		await waitFor(() => expect(field('auth.username')).toBeInTheDocument());
		const logout = server.sent.filter((s) => s.method === 'POST' && s.url === '/api/auth/logout');
		expect(logout).toHaveLength(1);
		expect(logout[0]!.csrf).toBe('csrf-session');
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await waitFor(() => expect(server.posted('POST /api/auth/login')).toHaveLength(1));
		expect(server.sent.find((s) => s.url === '/api/auth/login')!.csrf).toBe('csrf-after');
	});

	test('a failed start says so and offers Try again', async () => {
		server.reply(
			'GET /api/auth/state',
			authState(),
			authState({ signed_in: true }),
			authState({ signed_in: true })
		);
		server.reply(
			'POST /api/auth/login',
			ok({ second_factor_required: false, challenge: '', methods: [], must_enrol: true, user })
		);
		server.reply(
			'POST /api/me/second-factor/totp',
			fail(500, 'internal', 'Something went wrong on the server. Try again.'),
			ok({ secret: 'JBSWY3DPEHPK3PXP', otpauth_uri: 'otpauth://totp/x?secret=JBSWY3DPEHPK3PXP' })
		);
		await ready();
		await typePassword();
		await userEvent.keyboard('{Enter}');
		await waitFor(() => expect(screen.getByRole('alert')).toHaveTextContent('Something went wrong'));
		await userEvent.click(screen.getByRole('button', { name: 'errors.try_again' }));
		await waitFor(() => expect(screen.getByText('JBSWY3DPEHPK3PXP')).toBeInTheDocument());
	});
});

describe('the providers and the directory', () => {
	test('one button per provider, carrying the return path and Remember me', async () => {
		server.reply('GET /api/auth/state', authState());
		server.reply(
			'GET /api/auth/sign-in-options',
			ok({
				providers: [
					{ id: '1', name: 'Fernhill Login', icon_url: '/api/auth/oidc/1/icon?v=version' },
					{ id: '2', name: 'Partner Login', icon_url: '' }
				],
				directory: true
			})
		);
		await ready('?return=%2Fusers');
		const buttons = await screen.findAllByRole('link', { name: 'identity.login_with' });
		expect(buttons).toHaveLength(2);
		const button = buttons[0]!;
		expect(button).toHaveAttribute('href', '/api/auth/oidc/1/start?return_to=%2Fusers');
		const icon = button.querySelector('img');
		expect(icon).toHaveAttribute('src', '/api/auth/oidc/1/icon?v=version');
		expect(icon).toHaveAttribute('alt', '');
		expect(buttons[1]!.querySelector('img')).toBeNull();
		await userEvent.click(screen.getByRole('checkbox', { name: 'auth.remember_me' }));
		expect(button).toHaveAttribute('href', '/api/auth/oidc/1/start?return_to=%2Fusers&remember=1');
		expect(screen.getByText('identity.login_directory_note')).toBeInTheDocument();
	});

	test('without providers there are no buttons and no directory line', async () => {
		server.reply('GET /api/auth/state', authState());
		await ready();
		expect(screen.queryByRole('link', { name: 'identity.login_with' })).toBeNull();
		expect(screen.queryByText('identity.login_directory_note')).toBeNull();
	});

	test("a provider's refusal is shown above the form", async () => {
		server.reply('GET /api/auth/state', authState());
		await ready('?error=no_account');
		expect(screen.getByRole('alert')).toHaveTextContent('identity.error_no_account');
	});
});
