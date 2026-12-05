/**
 * Steps of the settings and phone system specs: open a tab, save the
 * changes bar, read and put back the server's settings through the API so
 * each spec leaves the seeded server as it found it.
 */
import { expect, type Page } from '@playwright/test';
import { UI, authFile } from '../roles.ts';
import { keptSession, write, type ApiSession } from '../stack.ts';

export async function openTab(
	page: Page,
	tab: 'general' | 'appearance' | 'network' | 'signin'
): Promise<void> {
	await page.goto(`${UI}/settings${tab === 'general' ? '' : `?tab=${tab}`}`);
	await expect(page.getByRole('heading', { level: 1, name: 'Settings' })).toBeVisible();
	await expect(page.getByRole('tab', { selected: true })).toBeVisible();
}

/** Saves the unsaved changes and waits for the bar to go */
export async function saveChanges(page: Page): Promise<void> {
	const bar = page.getByRole('region', { name: 'Unsaved changes' });
	await bar.getByRole('button', { name: 'Save changes' }).click();
	await expect(bar).toBeHidden();
}

export async function owner(baseURL: string): Promise<ApiSession> {
	return keptSession(baseURL, authFile('owner'));
}

/** Runs fn, then puts the settings of `path` back to what they were */
export async function keepSettings<T extends object>(
	baseURL: string,
	path: string,
	pick: (v: T) => Partial<T>,
	fn: () => Promise<void>
): Promise<void> {
	const s = await owner(baseURL);
	const before = pick((await (await s.ctx.get(path)).json()).data as T);
	try {
		await fn();
	} finally {
		await write(s, 'PATCH', path, before);
		await s.ctx.dispose();
	}
}
