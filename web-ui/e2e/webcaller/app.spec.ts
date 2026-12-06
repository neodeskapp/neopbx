/**
 * The web caller app against a seeded server (.github/test-stack/up.sh),
 * signed in as the owner, Clara Fernhill (extension 200, with a web
 * device, favourites and a personal phonebook from devseed's webcaller
 * step). The stack runs without Asterisk, so the softphone cannot
 * register: the pages are checked as far as they go without a call.
 * Calls through the real Asterisk are the browser call specs (e2e/calls).
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test webcaller
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { bodyOf, confirm, dialog, nextRequest, open } from '../people/actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
// Without Asterisk the SIP socket is refused; the softphone says so on the page
test.use({ allowProblems: /\/ws\/sip|WebSocket connection/ });

test('the phone shows the dial pad and the favourites, and finds contacts as you type', async ({ page }) => {
	await open(page, '/phone', 'Phone');
	const favs = page.getByRole('region', { name: 'Favourites' });
	await expect(page.getByRole('heading', { name: 'Favourites' })).toBeVisible();
	await expect(page.getByRole('button', { name: 'Call Lea Brandt' })).toBeVisible();
	await expect(favs).toHaveCount(1);
	await expect(page.getByRole('group', { name: 'Dial pad' }).getByRole('button')).toHaveCount(12);

	const field = page.getByRole('textbox', { name: 'Number or name' });
	const pad = page.getByRole('group', { name: 'Dial pad' });
	await pad.getByRole('button', { name: '2', exact: true }).click();
	await pad.getByRole('button', { name: '0, hold for plus' }).click();
	await expect(field).toHaveValue('20');
	await page.getByRole('button', { name: 'Delete the last digit' }).click();
	await expect(field).toHaveValue('2');

	await field.fill('paula');
	const results = page.getByRole('list', { name: 'Matches' });
	// Her mobile and her home number
	await expect(results.getByRole('button', { name: /Paula Fernhill/ })).toHaveCount(2);
	await expect(results).toContainText('+4915123125280');
	await expectNoAxeViolations(page);
});

test('a pasted number loses its formatting', async ({ page, context }) => {
	await context.grantPermissions(['clipboard-read', 'clipboard-write']);
	await open(page, '/phone', 'Phone');
	const field = page.getByRole('textbox', { name: 'Number or name' });
	await field.focus();
	await page.evaluate(() => {
		const dt = new DataTransfer();
		dt.setData('text/plain', '+49 (0)30 231 25-000');
		document.activeElement?.dispatchEvent(
			new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true })
		);
	});
	await expect(field).toHaveValue('+493023125000');
});

test('adds a contact to the personal phonebook, finds it and deletes it', async ({ page }) => {
	// A number of its own on every run, so a run that stopped half way leaves no duplicate behind
	const tail = String(900 + Math.floor(Math.random() * 100));
	const row = () => page.getByRole('listitem').filter({ hasText: '+4915123125' + tail });
	await open(page, '/phone/contacts?tab=personal', 'Contacts');
	await expect(page.getByText('Paula Fernhill')).toBeVisible();
	await page.getByRole('button', { name: 'Add contact' }).click();
	const sheet = dialog(page, 'Add contact');
	await sheet.getByRole('textbox', { name: 'First name' }).fill('Ella');
	await sheet.getByRole('textbox', { name: 'Last name' }).fill('Ziegler');
	await sheet.getByRole('textbox', { name: 'Mobile' }).fill('0151 23125' + tail);
	const created = nextRequest(page, 'POST', /^\/api\/phonebook$/);
	await sheet.getByRole('button', { name: 'Add contact' }).click();
	expect(bodyOf(await created)).toMatchObject({
		scope: 'personal',
		first_name: 'Ella',
		numbers: [{ kind: 'mobile', number: '0151 23125' + tail }]
	});
	await expect(page.getByText('Ella Ziegler was added.')).toBeVisible();
	await expect(row()).toContainText('Ella Ziegler');

	await page.getByRole('searchbox', { name: 'Search contacts' }).fill('23125' + tail);
	await expect(row()).toBeVisible();
	await expect(page.getByText('Paula Fernhill')).toHaveCount(0);

	await row().getByRole('button', { name: 'Actions for Ella Ziegler' }).click();
	await page.getByRole('menuitem', { name: 'Delete…' }).click();
	await confirm(page, 'Delete Ella Ziegler?', 'Delete');
	await expect(page.getByText('Ella Ziegler was deleted.')).toBeVisible();
	await expect(row()).toHaveCount(0);
	await expectNoAxeViolations(page);
});

test('the company phonebook and the colleagues with their lamps; a favourite comes and goes', async ({
	page
}) => {
	await open(page, '/phone/contacts?tab=company', 'Contacts');
	await expect(page.getByText('Fernhill Supplies')).toBeVisible();
	await expect(page.getByRole('menuitem', { name: 'Export as vCard' })).toHaveCount(0);

	await page.getByRole('tab', { name: 'Colleagues' }).click();
	await expect(page).toHaveURL(/\/phone\/contacts$/);
	const ben = page.getByRole('listitem').filter({ hasText: 'Ben Schulz' });
	await expect(ben).toContainText('301');
	// No devices registered on a stack without Asterisk
	await expect(ben).toContainText('Offline');

	await page.getByRole('button', { name: 'Actions for Ben Schulz' }).click();
	const added = nextRequest(page, 'PUT', /^\/api\/devices\/\d+\/keys$/);
	await page.getByRole('menuitem', { name: 'Remove from favourites' }).click();
	const keys = bodyOf(await added).keys as { extension_id: string | null }[];
	expect(keys).toHaveLength(3);
	await expect(page.getByText('Ben Schulz is no longer a favourite.')).toBeVisible();

	await page.getByRole('button', { name: 'Actions for Ben Schulz' }).click();
	await page.getByRole('menuitem', { name: 'Add to favourites' }).click();
	await expect(page.getByText('Ben Schulz is now a favourite.')).toBeVisible();
	await expectNoAxeViolations(page);
});

test('history lists the calls of the own extension, and the filter is in the address', async ({ page }) => {
	await open(page, '/phone/history', 'History');
	await expect(page.getByRole('listitem').first()).toBeVisible();
	await expect(page.getByRole('button', { name: /^Call .* back$/ }).first()).toBeVisible();
	await page.getByRole('group', { name: 'Show' }).getByRole('button', { name: 'Missed' }).click();
	await expect(page).toHaveURL(/show=missed/);
	await expectNoAxeViolations(page);
});

test('settings offer audio, ring tones and push; the app is installable with its service worker', async ({
	page,
	baseURL
}) => {
	await open(page, '/phone/settings', 'Settings');
	await expect(page.getByRole('combobox', { name: /Ring tone/ })).toBeVisible();
	await expect(page.getByRole('heading', { name: 'Calls when no tab is open' })).toBeVisible();
	await expect(page.getByRole('checkbox', { name: /Get calls on this browser/ })).toBeVisible();
	// The owner holds server.config: the server's push settings are here too
	const showCaller = page.getByRole('checkbox', { name: /Show the caller in push notifications/ });
	await expect(showCaller).not.toBeChecked();
	// A change asks for the password first; cancelled, nothing changes
	await showCaller.click();
	const confirm = page.getByRole('dialog', { name: 'Confirm it is you' });
	await expect(confirm).toBeVisible();
	await confirm.getByRole('button', { name: 'Cancel' }).click();
	await expect(confirm).toBeHidden();
	await expect(showCaller).not.toBeChecked();

	const href = await page.locator('link[rel="manifest"]').getAttribute('href');
	expect(href).toBe('/manifest.webmanifest');
	const manifest = await (await page.request.get(baseURL + href!)).json();
	expect(manifest).toMatchObject({ name: 'NeoPBX', start_url: 'phone', display: 'standalone' });
	for (const icon of manifest.icons as { src: string; sizes: string }[]) {
		const res = await page.request.get(new URL(icon.src, baseURL + href!).href);
		expect(res.status(), icon.src).toBe(200);
	}
	expect((manifest.icons as { sizes: string }[]).map((i) => i.sizes)).toEqual(
		expect.arrayContaining(['192x192', '512x512'])
	);
	const scope = await page.evaluate(async () => (await navigator.serviceWorker.ready).scope);
	expect(scope).toBe(baseURL + '/');
	// The service worker answers the shell from its cache, never the API
	const cached = await page.evaluate(async () => {
		const names = await caches.keys();
		const cache = await caches.open(names.find((n) => n.startsWith('neopbx-shell-'))!);
		const keys = (await cache.keys()).map((r) => new URL(r.url).pathname);
		return {
			page: keys.includes('/phone'),
			api: keys.some((k) => k.startsWith('/api/')),
			files: keys.length
		};
	});
	expect(cached.page).toBe(true);
	expect(cached.api).toBe(false);
	expect(cached.files).toBeGreaterThan(20);
	await expectNoAxeViolations(page);
});

test('a second tab says the phone is open elsewhere and can take it over', async ({ page, context }) => {
	await open(page, '/phone', 'Phone');
	const second = await context.newPage();
	await second.goto('/phone');
	await expect(
		second.getByText('The phone is open in another tab of this browser. Calls ring there.')
	).toBeVisible();
	await expect(second.getByRole('button', { name: 'Use the phone here' })).toBeVisible();
	await second.close();
});
