/**
 * The theme on <html>: the account's choice, else the console's default;
 * 'system' follows the system's colour scheme.
 */
import { afterEach, beforeEach, expect, test, vi } from 'vitest';

// The module keeps one media query: each test loads it fresh with its own system
beforeEach(async () => {
	vi.resetModules();
});
const load = () => import('../../../src/lib/state/theme.svelte.ts');

const root = document.documentElement;
const none = { light: null, dark: null };

function stubSystem(dark: boolean) {
	vi.stubGlobal('matchMedia', (query: string) => ({
		matches: dark && query === '(prefers-color-scheme: dark)',
		media: query,
		addEventListener: () => {},
		removeEventListener: () => {}
	}));
}

afterEach(() => vi.unstubAllGlobals());

test("the account's stored theme as a choice", async () => {
	const { choiceOf, modeOf } = await load();
	expect(['', 'light', 'dark', 'system', 'sepia', null].map(choiceOf)).toEqual([
		'default',
		'light',
		'dark',
		'system',
		'default',
		'default'
	]);
	expect(modeOf('default', 'dark')).toBe('dark');
	expect(modeOf('light', 'dark')).toBe('light');
	expect(modeOf('default', '')).toBe('system');
});

test("the account's own theme wins over the console's default", async () => {
	stubSystem(false);
	const { initTheme, setTheme, theme } = await load();
	initTheme('light', none, 'dark');
	expect(theme.choice).toBe('dark');
	expect(root.dataset.theme).toBe('dark');
	expect(root.getAttribute('data-theme-mode')).toBe('dark');
	setTheme('default');
	expect(root.dataset.theme).toBe('light');
});

test("'system' follows the system, on the account or as the console's default", async () => {
	stubSystem(true);
	const { initTheme, theme } = await load();
	initTheme('light', none, 'system');
	expect(root.dataset.theme).toBe('dark');
	initTheme('system', none, '');
	expect(theme.shown).toBe('dark');
	expect(root.style.colorScheme).toBe('dark');
});
