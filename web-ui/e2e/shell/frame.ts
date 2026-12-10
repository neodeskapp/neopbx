/**
 * The console's frame as a person or a screen reader finds it (the kit's
 * Rail and AreaNav): the far-left rail is the navigation named "Areas", and
 * an area's entry list is the navigation named after the area. The rail
 * starts with the logo, a link home named after the product, then the area
 * links, Help and the account menu.
 */
import type { Locator, Page } from '@playwright/test';

export const areaRail = (page: Page): Locator => page.getByRole('navigation', { name: 'Areas', exact: true });

/** The rail's area links, without the logo's link home (named, but with no words on screen) */
export const areaLinks = (rail: Locator): Locator => rail.getByRole('link').filter({ hasText: /\S/ });

export const entryList = (page: Page, area: string): Locator =>
	page.getByRole('navigation', { name: area, exact: true });

/** The console has drawn: an entry list, or the web caller */
export const consoleDrawn = (page: Page): Locator =>
	page
		.getByRole('navigation', { name: /^(Admin|Supervisor|Phone)$/ })
		.or(page.locator('.np-app'))
		.first();
