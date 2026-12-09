/**
 * Admin > Messaging > Discord against a seeded server: the tab is a page of
 * Messaging like its siblings (the title, the tabs, Add a channel), and the
 * seeded server without channels says so in one line.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test discord
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { open } from '../people/actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');

test('the Discord tab has the Messaging head and tabs, and says when there are no channels', async ({
	page
}) => {
	await open(page, '/admin/messaging/discord', 'Messaging');
	const tabs = page.getByRole('navigation', { name: 'Messaging' });
	await expect(tabs.getByRole('link', { name: 'Discord' })).toHaveAttribute('aria-current', 'page');
	await expect(tabs.getByRole('link', { name: 'Team chat' })).toBeVisible();
	await expect(page.getByRole('button', { name: 'Add a channel' })).toBeVisible();
	await expect(page.getByText('No Discord channels yet.')).toBeVisible();
	// No table head over nothing, and no "0 channels"
	await expect(page.getByRole('table')).toHaveCount(0);
	await expectNoAxeViolations(page);
});
