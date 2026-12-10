/**
 * Things to do that the search in the top bar (Ctrl K) finds next to pages
 * and settings: each with the check that shows its button elsewhere, so the
 * search never offers what the account can't do. Pure; run-action.ts does
 * them.
 */

import type { SearchAction } from '#lib/shell/search.ts';

export type ActionId = 'add-person' | 'accessibility' | 'theme' | 'sign-out';

export interface ActionContext {
	can: (permission: string) => boolean;
	/** The theme this browser shows now */
	dark: boolean;
	t: (key: string) => string;
}

interface ActionDef {
	id: ActionId;
	icon: string;
	title: (ctx: ActionContext) => string;
	/** Other words people type, English and German */
	keywords: string;
	allowed: (ctx: ActionContext) => boolean;
}

const ACTIONS: readonly ActionDef[] = [
	{
		id: 'add-person',
		icon: 'add',
		title: (c) => c.t('search.action_add_person'),
		keywords: 'add person new user account create member person hinzufugen benutzer anlegen konto',
		allowed: (c) => c.can('account.create')
	},
	{
		id: 'accessibility',
		icon: 'accessibility_new',
		title: (c) => c.t('search.action_accessibility'),
		keywords:
			'accessibility a11y contrast motion underline links readable font shortcuts live updates pause barrierefreiheit kontrast bewegung links schrift kurzbefehle aktualisierung',
		allowed: () => true
	},
	{
		id: 'theme',
		icon: 'contrast',
		title: (c) => c.t(c.dark ? 'search.action_theme_light' : 'search.action_theme_dark'),
		keywords: 'theme dark light mode dunkel hell modus design',
		allowed: () => true
	},
	{
		id: 'sign-out',
		icon: 'logout',
		title: (c) => c.t('user_menu.sign_out'),
		keywords: 'sign out log out logout abmelden ausloggen',
		allowed: () => true
	}
];

/** The actions this account may do, in the console language */
export function searchActions(ctx: ActionContext): SearchAction[] {
	return ACTIONS.filter((a) => a.allowed(ctx)).map((a) => ({
		id: a.id,
		title: a.title(ctx),
		keywords: a.keywords,
		icon: a.icon
	}));
}

export const ACTION_IDS: readonly ActionId[] = ACTIONS.map((a) => a.id);
