/**
 * Fax against a seeded server (.github/test-stack/up.sh): the received and
 * sent lists of the seeded boxes, a fax marked as read and its PDF opened,
 * a failed fax sent again, a fax sent to another box of the server with a
 * cover page and arriving there, a file that is no fax refused, a box
 * added and deleted, fax detection turned on and off for a voice number
 * and for the calls of a line that match no entered number,
 * and what a user sees. The tests change the seeded
 * faxes, so they run in order.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test fax
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { bodyOf, confirm, dialog, nextRequest, open, stepUp } from '../people/actions.ts';
import { e2ePassword } from '../roles.ts';
import { openMore } from '../settings/actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.describe.configure({ mode: 'serial' });

/** The toast says this (its words also go to the screen reader announcer) */
async function toastSays(page: import('@playwright/test').Page, text: string) {
	await expect(page.getByText(text, { exact: true }).first()).toBeVisible();
}

/** A 64 x 64 black and white PNG of stripes */
const PNG = Buffer.from(
	'iVBORw0KGgoAAAANSUhEUgAAAEAAAABAAQAAAACCEkxzAAAAGElEQVR4nGP4AAUMFDL4oYBSxqh7hpR7AJji/wFu7biAAAAAAElFTkSuQmCC',
	'base64'
);

test.describe('fax as the owner', () => {
	test('lists the received faxes of the boxes, unread first in tone, and axe finds nothing', async ({
		page
	}) => {
		await open(page, '/supervisor/calls/faxes', /^(Calls|Faxes|Fax)$/);
		await page.getByRole('combobox', { name: 'Box', exact: true }).selectOption({ label: 'Office fax' });
		await expect(page).toHaveURL(/box=\d+/);
		await expect(page.getByText('4 faxes')).toBeVisible();
		await expect(page.getByRole('row', { name: /\+49 30 23125 993/ })).toContainText('Unread');
		await expect(page.getByRole('row', { name: /\+49 30 23125 994/ })).toContainText('No page arrived.');
		await expectNoAxeViolations(page);
	});

	test('a fax is marked as read and its PDF opens', async ({ page }) => {
		await open(page, '/supervisor/calls/faxes?unread=1', /^(Calls|Faxes|Fax)$/);
		const row = page.getByRole('row', { name: /\+49 30 23125 993/ });
		const link = row.getByRole('link', { name: /Open PDF \(Fax/ });
		const href = await link.getAttribute('href');
		const pdf = await page.request.get(href ?? '');
		expect(pdf.status()).toBe(200);
		expect(pdf.headers()['content-type']).toBe('application/pdf');
		expect((await pdf.body()).subarray(0, 5).toString()).toBe('%PDF-');

		await row.getByRole('button', { name: /Actions for fax/ }).click();
		const marked = nextRequest(page, 'POST', /^\/api\/faxes\/\d+\/read$/);
		await page.getByRole('menuitem', { name: 'Mark as read' }).click();
		await marked;
		await toastSays(page, 'Marked as read.');
	});

	test('the sent list shows why a fax failed, and it goes again', async ({ page }) => {
		await open(page, '/supervisor/calls/faxes?tab=sent', /^(Calls|Faxes|Fax)$/);
		const row = page.getByRole('row', { name: /Hotel am See/ });
		await expect(row).toContainText('Failed');
		await expect(row).toContainText('The line was busy.');
		await expect(page.getByRole('row', { name: /Caller from Berlin/ })).toContainText('Waiting to retry');
		await row.getByRole('button', { name: /Actions for fax/ }).click();
		await page.getByRole('menuitem', { name: 'Send again' }).click();
		await toastSays(page, 'The fax is in the queue again.');
		await expect(row).toContainText('Waiting to retry');
		await expect(row).toContainText('Tries: 3 of 6.');
		await expectNoAxeViolations(page);
	});

	test('a fax to another box of the server arrives there with its cover page', async ({ page }) => {
		await open(page, '/supervisor/calls/faxes', /^(Calls|Faxes|Fax)$/);
		await page.getByRole('button', { name: 'Send a fax' }).click();
		const sheet = dialog(page, 'Send a fax');
		await sheet
			.getByRole('combobox', { name: 'From box' })
			.selectOption({ label: 'Office fax (+49 30 23125 009)' });
		await sheet.getByRole('textbox', { name: 'To' }).fill('887');
		await sheet.getByRole('textbox', { name: 'Subject' }).fill('Browser test');
		await sheet
			.locator('input[type=file]')
			.setInputFiles({ name: 'page.png', mimeType: 'image/png', buffer: PNG });
		await sheet.getByRole('checkbox', { name: 'Put a cover page first' }).check();
		await sheet.getByRole('textbox', { name: 'Note on the cover page' }).fill('Two pages with the cover');
		await expectNoAxeViolations(page);
		const sent = nextRequest(page, 'POST', /^\/api\/faxes$/);
		await sheet.getByRole('button', { name: 'Send', exact: true }).click();
		await sent;
		await toastSays(page, 'The fax arrived in the fax box 887.');

		await page.getByRole('combobox', { name: 'Box', exact: true }).selectOption({ label: 'Invoices' });
		// The seeded invoice and the new fax, with the cover page and the image
		await expect(page.getByText('2 faxes')).toBeVisible();
		const arrived = page.getByRole('row', { name: /\+49 30 23125 009/ });
		await expect(arrived).toContainText('Unread');
		await expect(arrived.getByRole('cell', { name: '2', exact: true })).toHaveCount(1);
	});

	test.describe('a file that is no fax', () => {
		test.use({ allowProblems: /http 415: POST .*\/api\/faxes|status of 415/ });

		test('a file that is no fax is refused with the reason', async ({ page }) => {
			await open(page, '/supervisor/calls/faxes', /^(Calls|Faxes|Fax)$/);
			await page.getByRole('button', { name: 'Send a fax' }).click();
			const sheet = dialog(page, 'Send a fax');
			await sheet.getByRole('textbox', { name: 'To' }).fill('030 23125950');
			await sheet
				.locator('input[type=file]')
				.setInputFiles({ name: 'notes.png', mimeType: 'image/png', buffer: Buffer.from('just text') });
			await sheet.getByRole('button', { name: 'Send', exact: true }).click();
			await expect(
				sheet.getByText('Send a PDF or an image: PNG, JPEG, GIF, WebP, BMP or TIFF.')
			).toBeVisible();
		});
	});

	test('a box is added and deleted', async ({ page }) => {
		await open(page, '/admin/incoming-calls/fax?tab=boxes', /^(Incoming calls|Fax)$/);
		await expect(page.getByRole('row', { name: /^Office fax/ })).toContainText('+49 30 23125 009');
		// The main number listens for fax machines and sends them to the office box
		await expect(page.getByRole('row', { name: /^\+49 30 23125 000/ })).toContainText('Office fax');
		await page.getByRole('button', { name: 'Add a box' }).click();
		const sheet = dialog(page, 'New fax box');
		await sheet.getByRole('textbox', { name: 'Name' }).fill('Browser box');
		await sheet.getByRole('textbox', { name: 'Internal number' }).fill('886');
		await sheet.getByRole('button', { name: 'Add box' }).click();
		await toastSays(page, 'Browser box was added.');
		const row = page.getByRole('row', { name: /Browser box/ });
		await expect(row).toContainText('886');
		await row.getByRole('button', { name: 'Actions for Browser box' }).click();
		await page.getByRole('menuitem', { name: 'Delete…' }).click();
		await confirm(page, 'Delete fax box', 'Delete');
		await toastSays(page, 'Browser box was deleted.');
		await expect(row).toHaveCount(0);
		await expectNoAxeViolations(page);
	});

	test('a voice number starts and stops listening for fax machines', async ({ page }) => {
		await open(page, '/admin/incoming-calls/fax?tab=boxes', /^(Incoming calls|Fax)$/);
		const row = page.getByRole('row', { name: /^\+49 30 23125 005/ });
		await expect(row).toHaveCount(0);
		await page.getByRole('button', { name: 'Add a number or line' }).click();
		const ask = dialog(page, 'Fax detection');
		const numbers = ask.getByRole('combobox', { name: 'Number or line' });
		const option = numbers.locator('option', { hasText: /^\+49 30 23125 005/ });
		await numbers.selectOption({ value: (await option.getAttribute('value')) ?? '' });
		await ask.getByRole('combobox', { name: 'Faxes go to' }).selectOption({ label: 'Invoices' });
		await expectNoAxeViolations(page);
		const sent = nextRequest(page, 'PUT', /^\/api\/fax\/detection\/\d+$/);
		await ask.getByRole('button', { name: 'Turn on' }).click();
		expect(bodyOf(await sent)).toMatchObject({ box_id: expect.any(String) });
		await toastSays(page, '+49 30 23125 005 now listens for fax machines.');
		await expect(row).toContainText('Invoices');

		await row.getByRole('button', { name: 'Actions for +49 30 23125 005' }).click();
		await page.getByRole('menuitem', { name: 'Stop listening…' }).click();
		await confirm(page, 'Stop fax detection', 'Stop listening');
		await toastSays(page, '+49 30 23125 005 no longer listens for fax machines.');
		await expect(row).toHaveCount(0);
	});

	test('a line listens for fax machines on its calls that match no entered number', async ({ page }) => {
		await open(page, '/admin/incoming-calls/fax?tab=boxes', /^(Incoming calls|Fax)$/);
		const label = 'Calls of Fernhill backup line that match no entered number';
		const row = page.getByRole('row', { name: new RegExp(`^${label}`) });
		await expect(row).toHaveCount(0);
		await page.getByRole('button', { name: 'Add a number or line' }).click();
		const ask = dialog(page, 'Fax detection');
		await ask.getByRole('combobox', { name: 'Number or line' }).selectOption({ label });
		await ask.getByRole('combobox', { name: 'Faxes go to' }).selectOption({ label: 'Invoices' });
		await expectNoAxeViolations(page);
		const sent = nextRequest(page, 'PUT', /^\/api\/fax\/detection\/lines\/\d+$/);
		await ask.getByRole('button', { name: 'Turn on' }).click();
		expect(bodyOf(await sent)).toMatchObject({ box_id: expect.any(String) });
		await toastSays(page, 'Fernhill backup line now listens for fax machines.');
		await expect(row).toContainText('Invoices');

		// It stays after a reload, and the dialog no longer offers it.
		await page.reload();
		await expect(row).toContainText('Invoices');
		await page.getByRole('button', { name: 'Add a number or line' }).click();
		const again = dialog(page, 'Fax detection');
		await expect(again.locator('option', { hasText: label })).toHaveCount(0);
		await again.getByRole('button', { name: 'Cancel' }).click();

		await row.getByRole('button', { name: 'Actions for Fernhill backup line' }).click();
		await page.getByRole('menuitem', { name: 'Stop listening…' }).click();
		await confirm(page, 'Stop fax detection', 'Stop listening');
		await toastSays(page, 'Fernhill backup line no longer listens for fax machines.');
		await expect(row).toHaveCount(0);
	});

	test.describe('the fax settings', () => {
		// The first save may ask for the password again (step-up)
		test.use({ allowProblems: /http 403: PATCH .*\/api\/fax\/settings$|status of 403/ });

		test('the fax settings send only what changed, and it stays', async ({ page }) => {
			await open(page, '/settings?tab=fax', 'Settings');
			const attempts = page.getByLabel('Tries per fax');
			await expect(attempts).toHaveValue('3');
			await expect(page.getByLabel('Largest file in MB')).toHaveValue('20');
			await expectNoAxeViolations(page);
			await attempts.fill('4');
			const sent = nextRequest(page, 'PATCH', /^\/api\/fax\/settings$/);
			const saved = page.waitForResponse(
				(r) => r.request().method() === 'PATCH' && r.url().endsWith('/api/fax/settings') && r.ok()
			);
			await page.getByRole('button', { name: /^Save/ }).click();
			const ask = dialog(page, 'Confirm it is you');
			await Promise.race([saved, ask.waitFor()]);
			if (await ask.isVisible()) await stepUp(page, e2ePassword());
			await saved;
			expect(bodyOf(await sent)).toEqual({ attempts: 4 });
			await page.reload();
			await expect(page.getByLabel('Tries per fax')).toHaveValue('4');
		});

		test('mail to fax saves its own settings and never shows the password', async ({ page }) => {
			await open(page, '/settings?tab=fax', 'Settings');
			await openMore(page, 'More fax settings');
			await expect(page.getByRole('heading', { name: 'Mail to fax' })).toBeVisible();
			await page.getByLabel('Address of the fax mailbox').fill('fax@fernhill.example.com');
			await page.getByLabel('IMAP server').fill('imap.fernhill.example.com');
			// The mail server on the same page has a user name and a password too
			const mailToFax = page.locator('#fax-mail-group');
			await mailToFax.getByLabel('User name', { exact: true }).fill('fax@fernhill.example.com');
			await mailToFax.getByLabel('Password', { exact: true }).fill('e2e-imap-password');
			await page.getByLabel('Trusted mail server').fill('mx.fernhill.example.com');
			const sent = nextRequest(page, 'PATCH', /^\/api\/fax\/mail-to-fax$/);
			const saved = page.waitForResponse(
				(r) => r.request().method() === 'PATCH' && r.url().endsWith('/api/fax/mail-to-fax') && r.ok()
			);
			await page.getByRole('button', { name: /^Save/ }).click();
			const ask = dialog(page, 'Confirm it is you');
			await Promise.race([saved, ask.waitFor()]);
			if (await ask.isVisible()) await stepUp(page, e2ePassword());
			const answer = await saved;
			expect(bodyOf(await sent)).toEqual({
				address: 'fax@fernhill.example.com',
				host: 'imap.fernhill.example.com',
				username: 'fax@fernhill.example.com',
				password: 'e2e-imap-password',
				authserv_id: 'mx.fernhill.example.com'
			});
			expect(await answer.text()).not.toContain('e2e-imap-password');
			await page.reload();
			await openMore(page, 'More fax settings');
			await expect(page.getByLabel('IMAP server')).toHaveValue('imap.fernhill.example.com');
			await expect(mailToFax.getByLabel('Password', { exact: true })).toHaveValue('');
			await expect(page.getByText('A password is stored. Type a new one to replace it.')).toBeVisible();
			await expectNoAxeViolations(page);
		});
	});
});

test.describe('fax as a user', () => {
	test.use({ role: 'user' });

	test('sees the faxes of the boxes they read and cannot change boxes', async ({ page }) => {
		await open(page, '/phone/fax?tab=sent', 'Fax');
		await expect(page.getByRole('row', { name: /Nordlicht Logistik/ })).toContainText('Sent');
		// Their own box and their department's, which the server made
		await expect(page.getByRole('combobox', { name: 'Box', exact: true }).locator('option')).toHaveText([
			'All boxes',
			'Ben Schulz',
			'Support'
		]);
		await page.getByRole('tab', { name: 'Boxes' }).click();
		// The box's own row; the rows of the sent list start with "Select fax"
		await expect(page.getByRole('row', { name: /^Ben Schulz/ })).toBeVisible();
		await expect(page.getByRole('button', { name: 'Add a box' })).toHaveCount(0);
		await expectNoAxeViolations(page);
	});
});
