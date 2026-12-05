import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { render, screen, cleanup } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, expect, test, vi } from 'vitest';
import { session, type User } from '../../../src/lib/state/session.svelte.ts';

vi.mock('$app/paths', () => ({ resolve: (p: string) => '/app' + (p || '/'), asset: (p: string) => '/' + p }));

afterEach(() => {
	cleanup();
	session.user = null;
});

const person = (over: Partial<User> = {}): User => ({
	id: 'u7',
	username: 'erika',
	display_name: 'Erika Mustermann',
	role: 'receptionist',
	role_label: 'Receptionist',
	preferred_language: null,
	avatar_version: null,
	accessibility: null,
	time_zone: '',
	formats: '',
	clock: '',
	theme: '',
	...over
});

test('the person by display name and the role by its name in the console language', async () => {
	session.user = person();
	const AccountMenu = (await import('../../../src/lib/shell/AccountMenu.svelte')).default;
	render(AccountMenu);
	await userEvent.click(screen.getByRole('button', { name: /Erika Mustermann/ }));
	expect(screen.getByText('Receptionist')).toBeInTheDocument();
	expect(screen.queryByText('receptionist')).toBeNull();
});

test('Your account opens the account page', async () => {
	session.user = person();
	const AccountMenu = (await import('../../../src/lib/shell/AccountMenu.svelte')).default;
	render(AccountMenu);
	await userEvent.click(screen.getByRole('button', { name: /Erika Mustermann/ }));
	expect(screen.getByRole('menuitem', { name: 'account.title' }).getAttribute('href')).toBe('/app/account');
});

test("Preferences: the account's theme as a choice, saved on the account, Language and Accessibility", async () => {
	session.user = person({ username: 'demo_ui_admin', display_name: '' });
	const sent: unknown[] = [];
	vi.stubGlobal(
		'fetch',
		vi.fn(async (_url: string, init: RequestInit) => {
			sent.push(JSON.parse(String(init.body)));
			return new Response(JSON.stringify({ success: false, error: 'nope' }), { status: 500 });
		})
	);
	const { theme } = await import('../../../src/lib/state/theme.svelte.ts');
	const { a11y } = await import('../../../src/lib/shell/a11y.svelte.ts');
	const AccountMenu = (await import('../../../src/lib/shell/AccountMenu.svelte')).default;
	render(AccountMenu);
	const button = screen.getByRole('button', { name: /demo_ui_admin/ });
	await userEvent.click(button);
	for (const name of ['theme.console_default', 'theme.light', 'theme.dark', 'theme.system'])
		expect(screen.getByRole('menuitemradio', { name })).toBeInTheDocument();
	// A refused save puts the old choice back
	await userEvent.click(screen.getByRole('menuitemradio', { name: 'theme.dark' }));
	await vi.waitFor(() => expect(sent).toEqual([{ theme: 'dark' }]));
	await vi.waitFor(() => expect(theme.choice).toBe('default'));
	vi.stubGlobal(
		'fetch',
		vi.fn(async (_url: string, init: RequestInit) => {
			sent.push(JSON.parse(String(init.body)));
			return new Response(readFileSync(resolve(__dirname, '../../fixtures/accounts/me.json'), 'utf8'), {
				status: 200,
				headers: { 'Content-Type': 'application/json' }
			});
		})
	);
	await userEvent.click(button);
	await userEvent.click(screen.getByRole('menuitemradio', { name: 'theme.dark' }));
	expect(theme.choice).toBe('dark');
	expect(sent.at(-1)).toEqual({ theme: 'dark' });
	await userEvent.click(button);
	expect(screen.getByRole('menuitemradio', { name: 'theme.dark' })).toHaveAttribute('aria-checked', 'true');
	vi.unstubAllGlobals();
	expect(screen.getByRole('menuitem', { name: /^settings\.language/ })).toHaveAttribute(
		'aria-haspopup',
		'menu'
	);
	await userEvent.click(screen.getByRole('menuitem', { name: /^accessibility\.title/ }));
	expect(a11y.open).toBe(true);
	a11y.open = false;
});
