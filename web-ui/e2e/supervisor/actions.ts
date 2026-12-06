/**
 * Page actions of the supervisor pages for the browser tests: what a
 * person does on Wallboards, the kiosk screen, the queue monitor and the
 * switchboard, found by role and name as a screen reader finds them. The
 * step-up, dialogs and row menus are the people pages' (people/actions.ts).
 */
import { expect, type Page } from '@playwright/test';
import { UI } from '../roles.ts';

export async function openPage(page: Page, path: string, heading: string | RegExp): Promise<void> {
	await page.goto(`${UI}${path}`);
	await expect(page.getByRole('heading', { level: 1, name: heading })).toBeVisible();
}

/** The next request of a method to a path */
export const nextRequest = (page: Page, method: string, path: RegExp) =>
	page.waitForRequest((r) => r.method() === method && path.test(new URL(r.url()).pathname));
