/**
 * Does what a search result for an action names (actions.ts lists them).
 * Actions that open a dialog on a page go to that page and leave an
 * intent the page takes (intent.svelte.ts).
 */

import { goto } from '$app/navigation';
import { link } from '#lib/nav.ts';
import { theme } from '#lib/state/theme.svelte.ts';
import { chooseTheme } from './theme-choice.ts';
import type { ActionId } from './actions.ts';
import { a11y } from '#lib/shell/a11y.svelte.ts';
import { INTENT_PAGES, requestIntent } from './intent.svelte.ts';
import { signOut } from './sign-out.ts';

export async function runAction(id: ActionId | string): Promise<void> {
	const page = Object.hasOwn(INTENT_PAGES, id) ? INTENT_PAGES[id] : undefined;
	if (page) {
		requestIntent(id);
		const target = link(page);
		// The page takes the intent itself when it shows already (with its tab)
		if (location.pathname + location.search === target) return;
		// eslint-disable-next-line svelte/no-navigation-without-resolve -- link() adds the base
		await goto(target);
		return;
	}
	switch (id) {
		case 'accessibility':
			a11y.open = true;
			return;
		case 'theme':
			await chooseTheme(theme.shown === 'dark' ? 'light' : 'dark');
			return;
		case 'sign-out':
			await signOut();
			return;
	}
}
