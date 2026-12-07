/**
 * Click to call against a seeded server (.github/test-stack/up.sh): the
 * browser extension's side is played by plain requests without cookies
 * (its poll secret as the bearer value); the person's side is the page.
 * Ben Schulz (e2e_user, extension 301) approves one pairing, denies
 * another, and ends the access of the browser he paired.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test clicktocall
 */
import { request as playwrightRequest, type APIRequestContext } from '@playwright/test';
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { confirm, open, rowMenu } from '../people/actions.ts';
import { uniqueName } from '../stack.ts';

/** This run's browser, so a second run on the same server finds its own */
const browser = uniqueName('E2E browser');

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.describe.configure({ mode: 'serial' });
test.use({ role: 'user' });

/** The extension: no cookies, its own poll secret. */
async function extension(baseURL: string, secret: string): Promise<APIRequestContext> {
	return playwrightRequest.newContext({
		baseURL,
		extraHTTPHeaders: { Authorization: `Bearer ${secret}` },
		storageState: { cookies: [], origins: [] }
	});
}

async function startPairing(ext: APIRequestContext, client: string): Promise<{ id: string; code: string }> {
	const res = await ext.post('/api/clicktocall/pairings', { data: { client_name: client } });
	expect(res.status()).toBe(201);
	const body = (await res.json()) as { data: { id: string; code: string } };
	return body.data;
}

async function poll(ext: APIRequestContext, id: string): Promise<{ status: string; token: string | null }> {
	const res = await ext.post(`/api/clicktocall/pairings/${id}/token`);
	expect(res.status()).toBe(200);
	return ((await res.json()) as { data: { status: string; token: string | null } }).data;
}

const secret = (n: number) => `e2e-poll-secret-of-the-browser-extension-${n}-${Date.now()}`;

test('pairs a browser with the code it shows, and the extension gets a token that places calls', async ({
	page,
	baseURL
}) => {
	const ext = await extension(baseURL!, secret(1));
	const { id, code } = await startPairing(ext, browser);
	expect((await poll(ext, id)).status).toBe('pending');

	await open(page, '/click-to-call', 'Click to call');
	await expect(page.getByRole('row', { name: /Firefox \(Linux\)/ })).toBeVisible();
	const field = page.getByLabel('Code');
	// Typed in small letters and without the dash, it reads as the code
	await field.pressSequentially(code.replace('-', '').toLowerCase());
	await expect(field).toHaveValue(code);
	await page.getByRole('button', { name: 'Continue' }).click();
	await expect(page.getByRole('heading', { name: 'Is this your browser?' })).toBeVisible();
	// The step that held the focus is gone: the focus moves on to the question
	await expect(page.getByRole('heading', { name: 'Is this your browser?' })).toBeFocused();
	await expect(page.getByRole('definition').filter({ hasText: browser })).toBeVisible();
	await expect(page.getByText(/place calls from your extension 301/)).toBeVisible();
	await expectNoAxeViolations(page);
	await page.getByRole('button', { name: 'Approve' }).click();
	await expect(page.getByText('Approved. The extension is paired and can place calls now.')).toBeVisible();
	await expect(page.getByRole('button', { name: 'Type another code' })).toBeFocused();

	const got = await poll(ext, id);
	expect(got.status).toBe('delivered');
	// The list follows once the extension has its token
	await expect(page.getByRole('row', { name: new RegExp(browser) })).toBeVisible({ timeout: 20_000 });
	const token = await playwrightRequest.newContext({
		baseURL,
		extraHTTPHeaders: { Authorization: `Bearer ${got.token}` },
		storageState: { cookies: [], origins: [] }
	});
	const me = await token.get('/api/clicktocall/me');
	expect(me.status()).toBe(200);
	expect(((await me.json()) as { data: { extension: { number: string } } }).data.extension.number).toBe(
		'301'
	);
	// The token reaches nothing else
	expect((await token.get('/api/users')).status()).toBe(403);
	await token.dispose();
	await ext.dispose();
});

test.describe('a wrong code', () => {
	// The refused check is an HTTP 404 the page answers with its sentence
	test.use({ allowProblems: /404.*clicktocall\/pairings\/check|status of 404/ });

	test('a code nobody started is refused, and a denied pairing gets nothing', async ({ page, baseURL }) => {
		await open(page, '/click-to-call', 'Click to call');
		await page.getByLabel('Code').fill('BCDF-GHJK');
		await page.getByRole('button', { name: 'Continue' }).click();
		await expect(page.getByText(/No pairing waits for this code/)).toBeVisible();

		const ext = await extension(baseURL!, secret(2));
		const { id, code } = await startPairing(ext, 'Unknown browser');
		await page.getByLabel('Code').fill(code);
		await page.getByRole('button', { name: 'Continue' }).click();
		await page.getByRole('button', { name: 'Deny' }).click();
		await expect(page.getByText('Denied. The extension gets no access.')).toBeVisible();
		expect((await poll(ext, id)).status).toBe('denied');
		await ext.dispose();
	});
});

test('ends the access of a paired browser', async ({ page }) => {
	await open(page, '/click-to-call', 'Click to call');
	await rowMenu(page, `Actions for ${browser}`, 'End access…');
	await confirm(page, `End the access of ${browser}?`, 'End access');
	// The toast, not the screen reader's live region that says the same
	await expect(
		page.locator('.toast-message', { hasText: `${browser} can no longer place calls.` })
	).toBeVisible();
	await expect(page.getByRole('row', { name: new RegExp(browser) })).toHaveCount(0);
});
