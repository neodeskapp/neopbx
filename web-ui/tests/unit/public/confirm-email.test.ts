/**
 * The page a confirmation mail leads to (#996): it says what confirming
 * allows, and an address another account has as a confirmed one is
 * refused with the server's reason and no second try.
 */
import { cleanup, render, screen, waitFor } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import { authState, fail, fakeServer, ok } from './fake-server.ts';

vi.mock('$app/paths', () => ({ resolve: (p: string) => p || '/', asset: (p: string) => '/' + p }));

const ConfirmEmailView = (await import('../../../src/lib/public/ConfirmEmailView.svelte')).default;

const token = 'a'.repeat(64);
const info = {
	username: 'ben',
	display_name: 'Ben',
	email: 'mira@fernhill.test',
	expires_at: '2026-12-10T09:00:00.000Z'
};
let server: ReturnType<typeof fakeServer>;

beforeEach(() => {
	server = fakeServer();
	server.reply('GET /api/auth/state', authState({}));
	server.reply(`GET /api/auth/email-confirmations/${token}`, ok(info));
});

afterEach(() => {
	cleanup();
	vi.unstubAllGlobals();
});

describe('the confirm page', () => {
	test('says what confirming allows before the button', async () => {
		render(ConfirmEmailView, { token });
		await waitFor(() => expect(screen.getByText('confirm_email.single_sign_on')).toBeInTheDocument());
		expect(screen.getByRole('button', { name: 'confirm_email.action' })).toBeInTheDocument();
	});

	test('an address confirmed on another account is refused, without a second try', async () => {
		server.reply(
			`POST /api/auth/email-confirmations/${token}`,
			fail(409, 'email_confirmed_elsewhere', 'This address is confirmed for another account already.')
		);
		const onspent = vi.fn();
		render(ConfirmEmailView, { token, onspent });
		await userEvent.click(await screen.findByRole('button', { name: 'confirm_email.action' }));
		await waitFor(() =>
			expect(screen.getByRole('alert')).toHaveTextContent(
				'This address is confirmed for another account already.'
			)
		);
		expect(screen.queryByRole('button', { name: 'confirm_email.action' })).not.toBeInTheDocument();
		expect(onspent).toHaveBeenCalled();
		expect(server.posted(`POST /api/auth/email-confirmations/${token}`)).toHaveLength(1);
	});
});
