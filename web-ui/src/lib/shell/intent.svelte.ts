/**
 * Something the search asked a page to do once it shows, such as opening
 * the dialog for a new entry. The search sets it and goes to the page; the
 * page takes it, so it happens once, also when the page is open already.
 *
 *   $effect(() => { if (takeIntent('add-extension')) adding = true; });
 *
 * A feature that offers such an action in the search adds its intent and
 * the page that takes it to INTENT_PAGES, and the action to actions.ts.
 */

/** The page each intent goes to (without the base) */
export const INTENT_PAGES: Readonly<Record<string, string>> = {
	'add-person': '/admin/people'
};

export type Intent = string;

class PendingIntent {
	name = $state<Intent | null>(null);
}

export const pendingIntent = new PendingIntent();

export function requestIntent(name: Intent): void {
	pendingIntent.name = name;
}

/** True once when this intent is waiting; reading it in an effect follows it */
export function takeIntent(name: Intent): boolean {
	if (pendingIntent.name !== name) return false;
	pendingIntent.name = null;
	return true;
}
