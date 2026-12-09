import { render, screen, cleanup } from '@testing-library/svelte';
import { afterEach, beforeEach, expect, test, vi } from 'vitest';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import { session, type User } from '../../../src/lib/state/session.svelte.ts';

vi.mock('$app/paths', () => ({ resolve: (p: string) => '/app' + (p || '/'), asset: (p: string) => '/' + p }));

beforeEach(() =>
	setStrings('de', 'ltr', {
		errors: {
			forbidden_title: 'Zugriff verweigert',
			forbidden_message: 'Du hast keine Berechtigung für diese Seite.',
			// The name comes after the role in this sentence
			signed_in_as: 'Rolle {role}, angemeldet als {user}.',
			go_to: 'Zu {page}',
			go_start: 'Zur Startseite'
		}
	})
);
afterEach(() => {
	cleanup();
	session.user = null;
	session.nav = [];
});

async function show(user: Partial<User>) {
	session.user = { id: 'u3', username: 'demo_viewer', role: 'user', role_label: 'Benutzer', ...user } as User;
	const NoAccess = (await import('../../../src/lib/shell/NoAccess.svelte')).default;
	render(NoAccess);
}

test('says the page is refused, who is signed in with which role, and links to the start page', async () => {
	await show({});
	expect(screen.getByRole('heading', { level: 1, name: 'Zugriff verweigert' })).toBeInTheDocument();
	expect(screen.getByText('Du hast keine Berechtigung für diese Seite.')).toBeInTheDocument();
	const line = screen.getByText(
		(_, el) => el?.tagName === 'P' && /^Rolle Benutzer, angemeldet als/.test(el.textContent ?? '')
	);
	expect(line.textContent).toBe('Rolle Benutzer, angemeldet als demo_viewer.');
	expect(line.querySelector('strong')?.textContent).toBe('demo_viewer');
	// Without a navigation the start page is Phone, and it has no name to give
	expect(screen.getByRole('link', { name: 'Zur Startseite' })).toHaveAttribute('href', '/app/phone');
});

test('names the start page it links to (#791)', async () => {
	session.nav = [
		{
			id: 'supervisor',
			icon: 'supervisor',
			text: 'Supervisor',
			href: '/supervisor/live',
			entries: [{ id: 'live', href: '/supervisor/live', text: 'Live', keywords: '', tabs: [] }]
		}
	];
	await show({});
	expect(screen.getByRole('link', { name: 'Zu Live' })).toHaveAttribute('href', '/app/supervisor/live');
});

test('a custom role is named by the name the server sends', async () => {
	await show({ role: 'custom_night_shift', role_label: 'Nachtschicht' });
	expect(screen.getByText(/Rolle Nachtschicht, angemeldet als/)).toBeInTheDocument();
});

test('a user name is text, never markup', async () => {
	await show({ username: '<img src=x onerror=alert(1)>' });
	expect(document.querySelector('img')).toBeNull();
	expect(screen.getByText('<img src=x onerror=alert(1)>').tagName).toBe('STRONG');
});
