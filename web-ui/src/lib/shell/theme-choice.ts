/**
 * The account's theme from the account menu and the search's theme
 * action: shown at once, saved on the account (PATCH /api/me). A refused
 * save puts the old choice back and says why.
 */

import { updateMe } from '#lib/api/me.ts';
import { t } from '#lib/i18n/i18n.svelte.ts';
import { setTheme, theme, type ThemeChoice } from '#lib/state/theme.svelte.ts';
import { toast } from '#lib/ui/toasts.svelte.ts';

export async function chooseTheme(next: ThemeChoice): Promise<boolean> {
	const before = theme.choice;
	if (next === before) return true;
	setTheme(next);
	try {
		await updateMe({ theme: next === 'default' ? '' : next });
		return true;
	} catch (err) {
		setTheme(before);
		toast.error(err instanceof Error && err.message ? err.message : t('theme.save_failed'));
		return false;
	}
}
