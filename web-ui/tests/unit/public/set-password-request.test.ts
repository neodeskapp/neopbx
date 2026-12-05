/**
 * /set-password without a link, or with one that cannot be used: a server
 * that can send mail offers to send a link (POST /api/auth/password-reset).
 */
import { cleanup, render, screen, waitFor } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import { authState, fail, fakeServer, ok } from './fake-server.ts';

vi.mock('$app/paths', () => ({ resolve: (p: string) => p || '/', asset: (p: string) => '/' + p }));

const SetPasswordView = (await import('../../../src/lib/public/SetPasswordView.svelte')).default;

let server: ReturnType<typeof fakeServer>;
beforeEach(() => {
	server = fakeServer();
});
afterEach(() => {
	cleanup();
	vi.unstubAllGlobals();
});

describe('asking for a password link', () => {
	test('without a link the page asks for the username and sends the request', async () => {
		server.reply('GET /api/auth/state', authState({ password_reset: true }));
		server.reply('POST /api/auth/password-reset', ok());
		render(SetPasswordView, { token: '' });
		const login = await screen.findByLabelText(/^password_link\.request_login/);
		await userEvent.type(login, 'e2e_user{Enter}');
		await waitFor(() => expect(screen.getByText('password_link.requested')).toBeInTheDocument());
		expect(server.posted('POST /api/auth/password-reset')).toEqual([{ login: 'e2e_user' }]);
	});

	test('an empty name is refused before the server sees it', async () => {
		server.reply('GET /api/auth/state', authState({ password_reset: true }));
		render(SetPasswordView, { token: '' });
		await screen.findByLabelText(/^password_link\.request_login/);
		await userEvent.click(screen.getByRole('button', { name: 'password_link.request_send' }));
		expect(await screen.findByText('password_link.request_login_required')).toBeInTheDocument();
		expect(server.posted('POST /api/auth/password-reset')).toEqual([]);
	});

	test('a server without mail keeps the old page: no link, go to the sign-in', async () => {
		server.reply('GET /api/auth/state', authState({ password_reset: false }));
		render(SetPasswordView, { token: '' });
		expect(await screen.findByText('password_link.no_link')).toBeInTheDocument();
		expect(screen.queryByLabelText(/^password_link\.request_login/)).toBeNull();
	});

	test('a used link offers a new one', async () => {
		const token = 'a'.repeat(64);
		server.reply('GET /api/auth/state', authState({ password_reset: true }));
		server.reply('GET /api/auth/password-links/' + token, fail(404, 'link_invalid'));
		render(SetPasswordView, { token });
		await userEvent.click(await screen.findByRole('button', { name: 'password_link.request_new' }));
		expect(await screen.findByLabelText(/^password_link\.request_login/)).toBeInTheDocument();
	});
});
