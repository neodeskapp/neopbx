/**
 * Steps of the extension pages for the browser tests, by role and name as
 * a screen reader finds them, and the API calls a spec uses to set up and
 * clean up the seeded server (Fernhill IT, cmd/devseed). Every spec makes
 * its own extensions with numbers no other spec uses and deletes them
 * again, so the specs run side by side on one server.
 */
import { expect, type Page } from '@playwright/test';
import { UI, authFile } from '../roles.ts';
import { keptSession, write, type ApiSession } from '../stack.ts';

export async function openExtensions(page: Page, search = ''): Promise<void> {
	await page.goto(`${UI}/extensions${search}`);
	await expect(page.getByRole('heading', { level: 1, name: 'Extensions' })).toBeVisible();
}

/** The page's More menu */
export async function more(page: Page, item: string | RegExp): Promise<void> {
	await page.locator('.page-actions').getByRole('button', { name: 'More', exact: true }).click();
	await page.getByRole('menuitem', { name: item }).click();
}

export const sheet = (page: Page, name: string | RegExp) => page.getByRole('dialog', { name });

/** The toast that says what an action did (not its copy in the live region) */
export const toast = (page: Page, text: string) => page.locator('.toast-message', { hasText: text });

/** The owner's API session, for setup and cleanup */
export function ownerApi(baseURL: string): Promise<ApiSession> {
	return keptSession(baseURL, authFile('owner'));
}

interface Ext {
	id: string;
	number: string;
}

/** Deletes the extensions with these numbers, if they exist */
export async function deleteNumbers(baseURL: string, numbers: string[]): Promise<void> {
	const s = await ownerApi(baseURL);
	try {
		for (const n of numbers) {
			const res = await s.ctx.get(`/api/extensions?q=${n}&limit=50`);
			const items = ((await res.json()) as { data: { items: Ext[] } }).data.items;
			for (const x of items.filter((x) => x.number === n))
				await write(s, 'DELETE', `/api/extensions/${x.id}`);
		}
	} finally {
		await s.ctx.dispose();
	}
}

/** Makes an extension through the API and answers its id */
export async function makeExtension(baseURL: string, number: string, name: string): Promise<string> {
	const s = await ownerApi(baseURL);
	try {
		const x = await write<Ext>(s, 'POST', '/api/extensions', { number, name });
		return x.id;
	} finally {
		await s.ctx.dispose();
	}
}
