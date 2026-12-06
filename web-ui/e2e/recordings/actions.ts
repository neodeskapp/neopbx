/**
 * Page actions of the recording pages for the browser tests, by role and
 * name as a screen reader finds them.
 */
import { expect, type Page } from '@playwright/test';
import { dialog } from '../people/actions.ts';

/** The sheet with this title */
export const sheet = (page: Page, title: string | RegExp) => dialog(page, title);

export async function expectToast(page: Page, text: string | RegExp): Promise<void> {
	await expect(page.getByText(text).first()).toBeVisible();
}
