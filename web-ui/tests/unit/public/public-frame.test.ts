/**
 * The frame of the public pages: the language menu works before sign-in.
 * Drawn through the password link page without a token, which is the
 * frame and one sentence.
 */
import { cleanup, render, screen, waitFor } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, expect, test, vi } from 'vitest';
import { authState, fail, fakeServer, ok } from './fake-server.ts';

vi.mock('$app/paths', () => ({ resolve: (p: string) => p || '/', asset: (p: string) => '/' + p }));

const SetPasswordView = (await import('../../../src/lib/public/SetPasswordView.svelte')).default;
const { i18n, setStrings } = await import('../../../src/lib/i18n/i18n.svelte.ts');

let server: ReturnType<typeof fakeServer>;

const languages = ok({
	languages: [
		{ code: 'en', name: 'English', native_name: 'English', rtl: false },
		{ code: 'de', name: 'German', native_name: 'Deutsch', rtl: false },
		{ code: 'ar', name: 'Arabic', native_name: 'العربية', rtl: true }
	],
	default: 'en'
});

beforeEach(() => {
	server = fakeServer();
	setStrings('en', 'ltr', {}, []);
	server.reply('GET /api/auth/state', authState({ csrf_token: 'csrf-frame' }));
	server.reply('GET /api/i18n/languages', languages);
});

afterEach(() => {
	cleanup();
	vi.unstubAllGlobals();
	setStrings('en', 'ltr', {}, []);
});

async function chooseLanguage(name: RegExp) {
	await waitFor(() => expect(i18n.available).toHaveLength(3));
	await userEvent.click(screen.getByRole('button', { name: /settings\.language/ }));
	await userEvent.click(screen.getByRole('menuitemradio', { name }));
}

test('the languages come from the server and a choice switches the page and is saved in the cookie', async () => {
	server.reply('GET /api/console/strings/ar', { body: { auth: { sign_in: 'تسجيل الدخول' } } });
	server.reply('PUT /api/console/language', ok());
	render(SetPasswordView, { token: '' });
	await chooseLanguage(/العربية/);
	await waitFor(() => expect(document.documentElement.dir).toBe('rtl'));
	expect(document.documentElement.lang).toBe('ar');
	const put = server.sent.find((s) => s.url === '/api/console/language')!;
	expect(put.body).toEqual({ code: 'ar' });
	expect(put.csrf).toBe('csrf-frame');
});

test('a refused choice says so and keeps the language', async () => {
	server.reply('GET /api/console/strings/de', { body: {} });
	server.reply('PUT /api/console/language', fail(400, 'language_invalid'));
	render(SetPasswordView, { token: '' });
	await chooseLanguage(/Deutsch/);
	await waitFor(() => expect(screen.getByRole('alert')).toHaveTextContent('errors.language_change_failed'));
	expect(i18n.lang).toBe('en');
});

test('the accessibility panel opens from the frame', async () => {
	const { a11y } = await import('../../../src/lib/shell/a11y.svelte.ts');
	render(SetPasswordView, { token: '' });
	await userEvent.click(await screen.findByRole('button', { name: 'accessibility.title' }));
	expect(a11y.open).toBe(true);
	a11y.open = false;
});

test("the server's name and an uploaded logo from the boot object", async () => {
	const w = window as unknown as { __NEOPBX_BOOT__?: unknown };
	w.__NEOPBX_BOOT__ = {
		app_name: 'Fernhill Phone',
		server_name: 'Fernhill IT head office',
		logo_url: '/branding/logo?v=0123456789ab',
		logo_dark_url: ''
	};
	try {
		render(SetPasswordView, { token: '' });
		expect(screen.getByText('Fernhill IT head office')).toBeInTheDocument();
		expect(screen.getByRole('img', { name: 'Fernhill Phone' })).toHaveAttribute(
			'src',
			'/branding/logo?v=0123456789ab'
		);
	} finally {
		delete w.__NEOPBX_BOOT__;
	}
});
