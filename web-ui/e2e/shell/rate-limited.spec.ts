/**
 * A start the server's rate limit refuses (429, #802), in Chromium and
 * Firefox, against the fixture server or a seeded one: the console and the
 * caller say in one sentence that the server refuses requests for a moment
 * and when they try again, the tab's title shows no text key, and the page
 * starts by itself after the wait from Retry-After.
 */
import type { Page } from '@playwright/test';
import { test, expect } from '../fixtures.ts';

// After the start the caller asks for its own routes: the fixture server
// has none of them, and a seeded server has no Asterisk and no personal
// meeting room yet (as in caller-shell.spec.ts)
const REFUSED = /status of 429|http 429/;
const AFTER_START =
	process.env.NEOPBX_FIXTURES === '1'
		? /http 404: GET .*\/api\/|Failed to load resource:.*404|Unexpected response .*\/api\/webcaller\/|\/ws\/sip|WebSocket connection/
		: /\/ws\/sip|WebSocket connection|http 404: GET .*\/api\/meetings\/personal$|Failed to load resource:.*404/;
test.use({ allowProblems: new RegExp(`${REFUSED.source}|${AFTER_START.source}`) });

const refusal = {
	status: 429,
	headers: { 'Retry-After': '2' },
	json: { success: false, error: 'Too many requests. Wait a moment and try again.', code: 'rate_limited' }
};

/** The first request to each matching address is refused; returns how many were asked */
async function refuseFirst(page: Page, pattern: string): Promise<{ asked: number }> {
	const seen = { asked: 0 };
	await page.route(pattern, (route) => (seen.asked++ === 0 ? route.fulfill(refusal) : route.fallback()));
	return seen;
}

test('the console says the server refuses requests for a moment and starts by itself after the wait', async ({
	page
}) => {
	const boot = await refuseFirst(page, '**/api/console/bootstrap');
	await page.goto('/admin');
	const alert = page.getByRole('alert');
	await expect(alert).toContainText('The server refuses requests for a moment');
	await expect(alert).toContainText('Next try in 2 s.');
	await expect(alert).not.toContainText('could not start');
	// No click: the start comes back by itself
	await expect(alert).toBeHidden({ timeout: 10_000 });
	await expect(page.getByRole('navigation').first()).toBeVisible();
	expect(boot.asked).toBe(2);
});

test('while the server keeps refusing, the console asks again once per wait, not in a loop', async ({
	page
}) => {
	let asked = 0;
	let refuse = true;
	await page.route('**/api/console/bootstrap', (route) => {
		asked++;
		return refuse ? route.fulfill(refusal) : route.fallback();
	});
	await page.goto('/admin');
	await expect(page.getByRole('alert')).toContainText('Next try in 2 s.');
	// Five seconds with a wait of two: the start and two tries at most
	await new Promise((r) => setTimeout(r, 5_000));
	expect(asked).toBeGreaterThanOrEqual(2);
	expect(asked).toBeLessThanOrEqual(4);
	refuse = false;
	await expect(page.getByRole('alert')).toBeHidden({ timeout: 10_000 });
});

test('the caller says so before its strings load, with a title and no text key, and starts by itself', async ({
	page
}) => {
	await page.route('**/api/console/strings/**', (route) => route.fulfill(refusal));
	const boot = await refuseFirst(page, '**/api/console/bootstrap');
	await page.goto('/phone');
	const alert = page.getByRole('alert');
	await expect(alert).toContainText(
		'The server refuses requests for a moment: too many came from your account.'
	);
	await expect(page).not.toHaveTitle(/webcaller\.|shell\./);
	await expect(page).toHaveTitle(/^Phone - /);
	await page.unroute('**/api/console/strings/**');
	await expect(alert).toBeHidden({ timeout: 10_000 });
	expect(boot.asked).toBeGreaterThanOrEqual(2);
});
