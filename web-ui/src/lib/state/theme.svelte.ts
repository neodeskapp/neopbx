/**
 * Theme: the console's default (Settings › Appearance) or the signed-in
 * account's own choice: light, dark or the system's. The choice is kept
 * on the account (PATCH /api/me, `theme`), so it follows the person to
 * every browser and never to the next person on a shared one.
 * /console-boot.js applies the server's answer before the first paint;
 * this module keeps it in step afterwards. Saving is shell/theme-choice.ts.
 */

export type ThemeChoice = 'default' | 'light' | 'dark' | 'system';
type Palette = Record<string, string> | null;

class Theme {
	choice = $state<ThemeChoice>('default');
	/** What is shown now */
	shown = $state<'light' | 'dark'>('light');
	consoleMode = $state('system');
	palettes: { light: Palette; dark: Palette } = { light: null, dark: null };
}

export const theme = new Theme();

let mq: MediaQueryList | null = null;

function systemDark(): boolean {
	return !!mq?.matches;
}

/** The account's stored theme as a choice: '' and anything unknown follow the console */
export function choiceOf(stored: string | null | undefined): ThemeChoice {
	return stored === 'light' || stored === 'dark' || stored === 'system' ? stored : 'default';
}

/** The mode a choice shows: the console's for 'default' */
export function modeOf(choice: ThemeChoice, consoleMode: string): string {
	return choice === 'default' ? consoleMode || 'system' : choice;
}

/** Apply the current choice to <html> */
export function applyTheme(): void {
	const root = document.documentElement;
	const mode = modeOf(theme.choice, theme.consoleMode);
	const shown: 'light' | 'dark' = mode === 'dark' || (mode === 'system' && systemDark()) ? 'dark' : 'light';
	root.setAttribute('data-theme-mode', mode);
	root.setAttribute('data-theme', shown);
	root.style.colorScheme = shown;
	theme.shown = shown;
}

/** consoleMode: the console's default; own: the account's stored theme ('' or none before sign-in) */
export function initTheme(
	consoleMode: string,
	palettes: { light: Palette; dark: Palette },
	own: string | null = ''
): void {
	theme.consoleMode = consoleMode || 'system';
	theme.palettes = palettes;
	theme.choice = choiceOf(own);
	if (!mq && typeof window.matchMedia === 'function') {
		mq = window.matchMedia('(prefers-color-scheme: dark)');
		mq.addEventListener('change', () => {
			if (modeOf(theme.choice, theme.consoleMode) === 'system') applyTheme();
		});
	}
	applyTheme();
}

/** Show a choice; 'default' follows the console again. Saving it is chooseTheme's. */
export function setTheme(next: ThemeChoice): void {
	theme.choice = next;
	applyTheme();
}
