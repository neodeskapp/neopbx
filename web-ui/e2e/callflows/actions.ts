/**
 * Page actions of the call flow pages for the browser tests: what a person
 * does in the list and the designer, by role and name as a screen reader
 * finds them.
 */
import { expect, type Page } from '@playwright/test';
import { open } from '../people/actions.ts';

export async function openFlow(page: Page, name: string): Promise<void> {
	await open(page, '/admin/incoming-calls/call-flows', /^(Incoming calls|Call flows)$/);
	await page.getByRole('row', { name: new RegExp(name) }).click();
	await expect(page.getByRole('heading', { level: 1, name })).toBeVisible();
	await expect(page.getByRole('group', { name: 'Canvas' })).toBeVisible();
}

/** The node of the canvas with this name */
export const node = (page: Page, name: string) =>
	page.getByRole('group', { name: 'Canvas' }).getByRole('button', { name, exact: true });

/** Picks an item of the More menu */
export async function more(page: Page, item: string | RegExp): Promise<void> {
	await page.getByRole('button', { name: 'More' }).click();
	await page.getByRole('menuitem', { name: item }).click();
}

export async function addComponent(page: Page, name: string): Promise<void> {
	await page.getByRole('button', { name: 'Add component' }).click();
	await page.getByRole('menuitem', { name, exact: true }).click();
}

/** Saves the draft and waits for the sentence that says so */
export async function saveDraft(page: Page): Promise<void> {
	await page.getByRole('button', { name: 'Save draft' }).click();
	await expect(page.getByText(/^Draft saved\./)).toBeVisible();
}
