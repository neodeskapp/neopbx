/**
 * The extension in Chromium against a seeded server with the simulated
 * Asterisk (docs/test-stack.md): it pairs with Ben Schulz's account
 * (e2e_user, extension 301), turns numbers on a test page into links,
 * calls one from the page after the confirmation window and one from the
 * popup, lists the calls, and
 * unpairs, which ends its token on the server.
 *
 *   node build.ts --test
 *   E2E_LIVE_URL=http://127.0.0.1:<port> E2E_LIVE_SECRETS_DIR=<secrets> npx playwright test
 */
import { chromium, expect, test, type BrowserContext, type Page, type Worker } from '@playwright/test';
import fs from 'node:fs';
import http from 'node:http';
import type { AddressInfo } from 'node:net';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const dist = path.resolve(here, '../dist/chromium');
const server = process.env.E2E_LIVE_URL ?? '';
const secrets = process.env.E2E_LIVE_SECRETS_DIR ?? '';

test.skip(
	!server || !secrets,
	'needs E2E_LIVE_URL and E2E_LIVE_SECRETS_DIR (the live instance of the test stack)'
);
test.describe.configure({ mode: 'serial' });

/** A page of another site, with numbers and things that are no numbers. */
const SAMPLE = `<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Fernhill suppliers</title></head><body>
<h1>Suppliers</h1>
<p id="lena">Lena Vogt, Vogt Consulting: 030 23125210</p>
<p id="main">Main number +49 30 23125000</p>
<p id="price">Offer: 0 30,00 € until 01.02.2027</p>
<p id="order">Order no. 030 23125999</p>
<p><a id="tel" href="tel:202">Reception</a></p>
</body></html>`;

let context: BrowserContext;
let profile: string;
let worker: Worker;
let id: string;
let site: http.Server;
let siteURL: string;

test.beforeAll(async () => {
	expect(fs.existsSync(path.join(dist, 'manifest.json')), 'run node build.ts --test first').toBe(true);
	site = http.createServer((_req, res) => {
		res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
		res.end(SAMPLE);
	});
	await new Promise<void>((r) => site.listen(0, '127.0.0.1', r));
	siteURL = `http://127.0.0.1:${(site.address() as AddressInfo).port}/`;
	profile = fs.mkdtempSync(path.join(os.tmpdir(), 'neopbx-ext-'));
	context = await chromium.launchPersistentContext(profile, {
		channel: 'chromium',
		locale: 'en-US',
		args: [`--disable-extensions-except=${dist}`, `--load-extension=${dist}`]
	});
	worker = context.serviceWorkers()[0] ?? (await context.waitForEvent('serviceworker'));
	id = new URL(worker.url()).host;
});

test.afterAll(async () => {
	await context?.close();
	site?.close();
	if (profile) fs.rmSync(profile, { recursive: true, force: true });
});

const password = () => fs.readFileSync(path.join(secrets, 'e2e_password'), 'utf8').trim();

/** The token the extension holds, read from its storage. */
const storedToken = () =>
	worker.evaluate(async () => ((await chrome.storage.local.get('token')) as { token?: string }).token ?? '');

async function approve(tab: Page, code: string): Promise<void> {
	// The approval page sends a person who is not signed in to the sign-in first
	const heading = tab.getByRole('heading', { level: 1, name: 'Click to call' });
	await expect(tab.getByLabel('Username').or(heading)).toBeVisible();
	if (await tab.getByLabel('Username').isVisible()) {
		await tab.getByLabel('Username').fill('e2e_user');
		await tab.getByLabel('Password', { exact: false }).first().fill(password());
		await tab.getByRole('button', { name: 'Sign in', exact: true }).click();
	}
	await expect(heading).toBeVisible();
	await tab.getByLabel('Code').fill(code);
	await tab.getByRole('button', { name: 'Continue' }).click();
	await expect(tab.getByRole('definition').filter({ hasText: 'Chrome (Linux)' })).toBeVisible();
	await tab.getByRole('button', { name: 'Approve' }).click();
	await expect(tab.getByText(/Approved/)).toBeVisible();
}

test('pairs with the server through the code the person approves', async () => {
	const options = await context.newPage();
	await options.goto(`chrome-extension://${id}/options.html`);
	await expect(options.getByRole('heading', { level: 1, name: 'NeoPBX click to call' })).toBeVisible();
	// An address that is no server of this computer over plain http is refused at once
	await options.getByLabel('Server address').fill('http://pbx.fernhill.example');
	await options.getByRole('button', { name: 'Pair', exact: true }).click();
	await expect(options.getByText(/starts with https/)).toBeVisible();

	await options.getByLabel('Server address').fill(server);
	const approval = context.waitForEvent('page');
	await options.getByRole('button', { name: 'Pair', exact: true }).click();
	await expect(options.locator('#code')).toHaveText(/^[A-Z]{4}-[A-Z]{4}$/);
	const code = (await options.locator('#code').textContent()) ?? '';
	await approve(await approval, code);
	await expect(options.locator('#paired-text')).toContainText(/Paired with .* as Ben Schulz\./, {
		timeout: 30_000
	});
	expect(await storedToken()).toMatch(/^npt_/);
});

test('turns numbers on a page into links, and a click calls from the extension', async () => {
	// Switched on for the test site: in the test build 127.0.0.1 is granted
	await worker.evaluate(() => chrome.runtime.sendMessage({ type: 'neopbx-sync' }).catch(() => undefined));
	const page = await context.newPage();
	await page.goto(siteURL);
	await expect(page.locator('#lena a.neopbx-click-to-call')).toHaveAttribute('href', 'tel:03023125210');
	await expect(page.locator('#main a.neopbx-click-to-call')).toHaveAttribute('href', 'tel:+493023125000');
	await expect(page.locator('#price a, #order a')).toHaveCount(0);

	// The first call to a number from a site waits for the extension's own
	// window: the parsed number, the site, Cancel focused
	let asked = context.waitForEvent('page');
	await page.locator('#lena a.neopbx-click-to-call').click();
	let ask = await asked;
	await expect(ask.locator('#number')).toHaveText('03023125210');
	await expect(ask.locator('#site')).toHaveText(`From ${new URL(siteURL).host}`);
	await expect(ask.locator('#cancel')).toBeFocused();
	await ask.getByRole('button', { name: 'Call', exact: true }).click();
	await expect(page.locator('#neopbx-click-to-call-toast')).toContainText(
		'Your phone rings. Answer it to call 03023125210.'
	);
	await page.locator('#neopbx-click-to-call-toast').evaluate((el) => el.remove());

	// The same number on the same site calls at once after that
	const windows = context.pages().length;
	await page.locator('#lena a.neopbx-click-to-call').click();
	await expect(page.locator('#neopbx-click-to-call-toast')).toContainText('call 03023125210');
	expect(context.pages().length).toBeLessThanOrEqual(windows);
	await page.locator('#neopbx-click-to-call-toast').evaluate((el) => el.remove());

	// The page's own tel: link shows the number it calls, not its text, and
	// Cancel places no call
	asked = context.waitForEvent('page');
	await page.locator('#tel').click();
	ask = await asked;
	await expect(ask.locator('#number')).toHaveText('202');
	const closed = ask.waitForEvent('close');
	await ask.getByRole('button', { name: 'Cancel' }).click();
	await closed;
	await expect(page.locator('#neopbx-click-to-call-toast')).toHaveCount(0);

	asked = context.waitForEvent('page');
	await page.locator('#tel').click();
	ask = await asked;
	await ask.getByRole('button', { name: 'Call', exact: true }).click();
	await expect(page.locator('#neopbx-click-to-call-toast')).toContainText('call 202');
});

test('the popup shows the account and the last calls, and calls a typed number', async () => {
	const popup = await context.newPage();
	await popup.goto(`chrome-extension://${id}/popup.html`);
	await expect(popup.getByText('Ben Schulz, extension 301')).toBeVisible();
	await popup.getByLabel('Number').fill('202');
	await popup.getByRole('button', { name: 'Call', exact: true }).click();
	await expect(popup.getByText('Your phone rings. Answer it to call 202.')).toBeVisible();
	// The calls the extension placed are in the journal of extension 301
	// once they ended, newest first
	await expect(async () => {
		await popup.reload();
		await expect(popup.locator('#recent li').first()).toContainText(/202|Lea Brandt/, { timeout: 2_000 });
	}).toPass({ timeout: 60_000 });
	await expect(popup.getByRole('button', { name: /^Call .* back$/ }).first()).toBeEnabled();
});

test('unpairing ends the token on the server', async () => {
	const token = await storedToken();
	const options = await context.newPage();
	await options.goto(`chrome-extension://${id}/options.html`);
	await options.getByRole('button', { name: 'Unpair' }).click();
	await expect(options.getByText('This browser is no longer paired.')).toBeVisible();
	const res = await fetch(`${server}/api/clicktocall/me`, { headers: { Authorization: `Bearer ${token}` } });
	expect(res.status).toBe(401);
});
