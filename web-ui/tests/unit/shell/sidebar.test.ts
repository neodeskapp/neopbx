import { render, screen, cleanup, within, fireEvent } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import ownerNav from '../../fixtures/nav-owner.json';
import type { NavSection } from '../../../src/lib/api/console.ts';
import { buildNavModel, pageKey } from '../../../src/lib/shell/nav-model.ts';
import { theme } from '../../../src/lib/state/theme.svelte.ts';

vi.mock('$app/paths', () => ({ resolve: (p: string) => '/app' + (p || '/'), asset: (p: string) => '/' + p }));

const nav = ownerNav as NavSection[];

beforeEach(() => {
	localStorage.clear();
	sessionStorage.clear();
	document.documentElement.dir = 'ltr';
	document.documentElement.style.removeProperty('--sidebar-w');
});
afterEach(() => {
	cleanup();
	theme.shown = 'light';
});

async function setup(path = '/extensions', search = '', props: Record<string, unknown> = {}) {
	const Sidebar = (await import('../../../src/lib/shell/Sidebar.svelte')).default;
	const model = buildNavModel(nav, pageKey(nav, path, search));
	const view = render(Sidebar, { id: 'sb', model, drawer: false, branding: null, navigation: 0, ...props });
	return { view, user: userEvent.setup(), model };
}

describe('Sidebar', () => {
	test('the current page is marked with aria-current; pages link into the app', async () => {
		await setup('/extensions/201');
		const current = screen.getByRole('link', { name: 'Extensions' });
		expect(current).toHaveAttribute('aria-current', 'page');
		expect(current).toHaveAttribute('href', '/app/extensions');
		expect(screen.getByRole('link', { name: 'Overview' })).not.toHaveAttribute('aria-current');
		expect(screen.getByRole('link', { name: 'Trunks', hidden: true })).toHaveAttribute('href', '/app/trunks');
	});

	test('a page with a tab is matched by its tab', async () => {
		await setup('/settings', '?tab=mail');
		expect(screen.getByRole('link', { name: 'Mail' })).toHaveAttribute('aria-current', 'page');
		expect(screen.getByRole('link', { name: 'Settings' })).not.toHaveAttribute('aria-current');
	});

	test('an outside page opens in a new tab and says so', async () => {
		await setup('/settings');
		const docs = screen.getByRole('link', { name: /Documentation/ });
		expect(docs).toHaveAttribute('href', 'https://neopbx.org/docs');
		expect(docs).toHaveAttribute('target', '_blank');
		expect(docs).toHaveAttribute('rel', 'noopener noreferrer');
		expect(docs).toHaveAttribute('title', 'common.opens_in_new_tab');
	});

	test('the current section is open, others closed; opening one is remembered for this tab', async () => {
		const { user } = await setup('/extensions');
		const phone = screen.getByRole('button', { name: /^Phone system/ });
		const system = screen.getByRole('button', { name: /^System/ });
		expect(phone).toHaveAttribute('aria-expanded', 'true');
		expect(system).toHaveAttribute('aria-expanded', 'false');
		await user.click(system);
		expect(system).toHaveAttribute('aria-expanded', 'true');
		expect(JSON.parse(sessionStorage.getItem('neopbx_nav_sections_collapsed')!)).toEqual({ system: false });
		// Closing the current section is not stored
		await user.click(phone);
		expect(phone).toHaveAttribute('aria-expanded', 'false');
		expect(JSON.parse(sessionStorage.getItem('neopbx_nav_sections_collapsed')!)).toEqual({ system: false });
	});

	test('a section opened in this tab stays open next time', async () => {
		sessionStorage.setItem('neopbx_nav_sections_collapsed', JSON.stringify({ developer: false }));
		await setup('/extensions');
		expect(screen.getByRole('button', { name: /^Developer/ })).toHaveAttribute('aria-expanded', 'true');
	});

	test('More shows the rest of a section with group headings, and the choice is stored', async () => {
		const { setStrings } = await import('../../../src/lib/i18n/i18n.svelte.ts');
		setStrings('en', 'ltr', { nav: { more: 'Show {count} more', fewer: 'Show fewer' } });
		const { user, model } = await setup('/extensions');
		const phone = model.sections.find((s) => s.id === 'phone')!;
		// The label says how many pages it holds; no number beside it
		const more = screen.getByRole('button', { name: `Show ${phone.moreCount} more` });
		expect(more.querySelector('.nav-label')).toHaveTextContent(new RegExp(`^Show ${phone.moreCount} more$`));
		expect(more.querySelector('.nav-note')).toBeNull();
		expect(more).toHaveAttribute('aria-expanded', 'false');
		const list = document.getElementById(more.getAttribute('aria-controls')!)!;
		expect(list).not.toBeVisible();
		await user.click(more);
		expect(more).toHaveAttribute('aria-expanded', 'true');
		expect(more.querySelector('.nav-label')).toHaveTextContent(/^Show fewer$/);
		setStrings('en', 'ltr', {});
		expect(within(list).getByRole('link', { name: 'Trunks' })).toBeVisible();
		expect(JSON.parse(localStorage.getItem('neopbx_nav_more_open')!)).toEqual({ phone: true });
	});

	test('More is open when the current page is in it', async () => {
		await setup('/numbers');
		const numbers = screen.getByRole('link', { name: 'Numbers' });
		expect(numbers).toBeVisible();
		const list = numbers.closest('ul')!;
		expect(within(list).getByText('Lines')).toBeInTheDocument();
	});

	test('the width handle: arrows change it in 10 px steps, Home and End jump, it is stored', async () => {
		const { user } = await setup('/extensions');
		const handle = screen.getByRole('separator', { name: 'ux35.resize_sidebar' });
		expect(handle).toHaveAttribute('aria-valuenow', '232');
		handle.focus();
		await user.keyboard('{ArrowRight}{ArrowRight}');
		expect(handle).toHaveAttribute('aria-valuenow', '252');
		expect(document.documentElement.style.getPropertyValue('--sidebar-w')).toBe('252px');
		expect(localStorage.getItem('neopbx_sidebar_width')).toBe('252');
		await user.keyboard('{End}');
		expect(handle).toHaveAttribute('aria-valuenow', '320');
		await user.keyboard('{ArrowRight}');
		expect(handle).toHaveAttribute('aria-valuenow', '320');
		await user.keyboard('{Home}{ArrowLeft}');
		expect(handle).toHaveAttribute('aria-valuenow', '200');
	});

	test('in right-to-left the arrows follow the edge', async () => {
		document.documentElement.dir = 'rtl';
		const { user } = await setup('/extensions');
		const handle = screen.getByRole('separator');
		handle.focus();
		await user.keyboard('{ArrowLeft}');
		expect(handle).toHaveAttribute('aria-valuenow', '242');
	});

	test('a double click on the handle goes back to the default width and forgets the saved one', async () => {
		localStorage.setItem('neopbx_sidebar_width', '300');
		await setup('/extensions');
		const handle = screen.getByRole('separator');
		expect(handle).toHaveAttribute('aria-valuenow', '300');
		await fireEvent.dblClick(handle);
		expect(handle).toHaveAttribute('aria-valuenow', '232');
		expect(document.documentElement.style.getPropertyValue('--sidebar-w')).toBe('232px');
		expect(localStorage.getItem('neopbx_sidebar_width')).toBeNull();
	});

	test('a saved width is used and kept within the limits', async () => {
		localStorage.setItem('neopbx_sidebar_width', '900');
		await setup('/extensions');
		expect(screen.getByRole('separator')).toHaveAttribute('aria-valuenow', '320');
	});

	test('the footer names the product and the version, after the footer text', async () => {
		const { session } = await import('../../../src/lib/state/session.svelte.ts');
		session.appVersion = '0.0.2';
		await setup('/extensions', '', { branding: { logoUrl: '', logoDarkUrl: '', footerText: 'Fernhill IT' } });
		const footer = screen.getByRole('contentinfo');
		expect(footer).toHaveTextContent(/Fernhill IT\s*NeoPBX 0\.0\.2/);
		session.appVersion = '';
	});

	test('the NeoPBX logo links to the start page; an uploaded logo replaces it, the dark one while dark', async () => {
		const { session } = await import('../../../src/lib/state/session.svelte.ts');
		await setup('/extensions');
		const home = screen.getByRole('link', { name: 'NeoPBX' });
		expect(home).toHaveAttribute('href', '/app');
		expect(home.querySelector('img')).toHaveAttribute('src', '/app/img/brand/logo-on-light.svg');
		cleanup();
		session.appName = 'Fernhill IT';
		theme.shown = 'dark';
		const branding = { logoUrl: '/uploads/logo.png', logoDarkUrl: '/uploads/logo-dark.png', footerText: '' };
		await setup('/extensions', '', { branding });
		const own = screen.getByRole('link', { name: 'Fernhill IT' });
		expect(own.querySelector('img')).toHaveAttribute('src', '/uploads/logo-dark.png');
		session.appName = 'NeoPBX';
	});

	test('as a closed drawer it is out of reach; open it is a dialog', async () => {
		const { view } = await setup('/extensions', '', { drawer: true, open: false });
		const root = view.container.querySelector<HTMLElement>('.shell-sidebar')!;
		// Svelte sets the inert property (jsdom does not reflect it to the attribute)
		const inert = () =>
			root.hasAttribute('inert') || (root as HTMLElement & { inert?: boolean }).inert === true;
		expect(inert()).toBe(true);
		expect(screen.queryByRole('separator', { hidden: true })).toBeNull();
		await view.rerender({ open: true });
		expect(inert()).toBe(false);
		expect(root).toHaveAttribute('role', 'dialog');
		expect(root).toHaveAttribute('aria-modal', 'true');
	});
});
