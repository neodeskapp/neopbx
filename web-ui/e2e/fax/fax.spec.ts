/**
 * Fax against a seeded server (.github/test-stack/up.sh): the received and
 * sent lists of the seeded boxes, a fax marked as read and its PDF opened,
 * a failed fax sent again, a fax sent to another box of the server with a
 * cover page and arriving there, a file that is no fax refused, a box
 * made with a name only and deleted, the defaults under More, a person's
 * own box, the settings on top and under Advanced, and what a user sees.
 * Taking faxes on numbers is in listen.spec.ts. The tests change the seeded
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

	test('a box needs only a name and who reads it, and is deleted from its sheet', async ({ page }) => {
		await open(page, '/supervisor/calls/faxes?tab=boxes', /^(Calls|Faxes|Fax)$/);
		// What delivers into a box: the main number and its internal number
		const office = page.getByRole('row', { name: /^Office fax/ });
		await expect(office).toContainText('+49 30 23125 000');
		await expect(office).toContainText('Internal 888');
		await page.getByRole('button', { name: 'Add a box' }).click();
		const sheet = dialog(page, 'New fax box');
		// The rest has defaults under More, closed
		await expect(sheet.getByRole('textbox', { name: 'Fax number' })).toBeHidden();
		await expectNoAxeViolations(page);
		await sheet.getByRole('textbox', { name: 'Name' }).fill('Browser box');
		const sent = nextRequest(page, 'POST', /^\/api\/fax\/boxes$/);
		await sheet.getByRole('button', { name: 'Add box' }).click();
		expect(bodyOf(await sent)).toMatchObject({
			name: 'Browser box',
			kind: 'department',
			department_id: expect.any(String),
			number: '',
			fax_number: '',
			mail_to: []
		});
		await toastSays(page, 'Browser box was added.');
		const row = page.getByRole('row', { name: /^Browser box/ });
		await expect(row).toContainText('Department');

		await row.getByRole('button', { name: 'Browser box', exact: true }).click();
		const edit = dialog(page, 'Edit Browser box');
		await edit.getByRole('button', { name: 'Delete box…' }).click();
		await confirm(page, 'Delete fax box', 'Delete');
		await toastSays(page, 'Browser box was deleted.');
		await expect(row).toHaveCount(0);
	});

	test('More shows what each empty field uses', async ({ page }) => {
		await open(page, '/supervisor/calls/faxes?tab=boxes', /^(Calls|Faxes|Fax)$/);
		await page
			.getByRole('row', { name: /^Office fax/ })
			.getByRole('button', { name: 'Office fax', exact: true })
			.click();
		const sheet = dialog(page, 'Edit Office fax');
		// A box with values there opens More by itself
		await expect(sheet.getByRole('textbox', { name: 'Fax number' })).toHaveValue('+493023125009');
		await sheet.getByRole('textbox', { name: 'Fax number' }).fill('');
		// The fax number falls back to the number whose faxes arrive here
		await expect(sheet.getByRole('textbox', { name: 'Fax number' })).toHaveAttribute(
			'placeholder',
			'+49 30 23125 000'
		);
		await expect(sheet.getByRole('textbox', { name: 'Station ID' })).toHaveAttribute(
			'placeholder',
			'+493023125000'
		);
		await expectNoAxeViolations(page);
		await sheet.getByRole('button', { name: 'Close' }).first().click();
	});

	test("a person's own box is marked and says why it cannot be deleted", async ({ page }) => {
		await open(page, '/supervisor/calls/faxes?tab=boxes', /^(Calls|Faxes|Fax)$/);
		const row = page.getByRole('row', { name: /^Ben Schulz/ });
		await expect(row).toContainText('Their own');
		await row.getByRole('button', { name: 'Ben Schulz', exact: true }).click();
		const sheet = dialog(page, 'Edit Ben Schulz');
		await expect(sheet.getByText('Only its person. It is their own box.')).toBeVisible();
		await expect(sheet.getByRole('radiogroup')).toHaveCount(0);
		await expect(
			sheet.getByText('This box goes with its person, so it cannot be deleted or given to someone else.')
		).toBeVisible();
		await expect(sheet.getByRole('button', { name: 'Delete box…' })).toHaveCount(0);
		await expectNoAxeViolations(page);
	});

	test.describe('the fax settings', () => {
		// The first save may ask for the password again (step-up)
		test.use({ allowProblems: /http 403: PATCH .*\/api\/fax\/settings$|status of 403/ });

		test('the settings show what admins change and keep the rest under Advanced', async ({ page }) => {
			await open(page, '/settings?tab=fax', 'Settings');
			// On top: new numbers (on for a new server), keeping, the cover page
			await expect(page.getByLabel('New numbers take faxes')).toHaveValue('all');
			await expect(page.getByText(/so the caller pays from the first second/)).toBeVisible();
			await expect(page.getByLabel('Keep faxes for days')).toBeVisible();
			// Advanced is closed, and says nothing while all is at its default
			await expect(page.getByLabel('Tries per fax')).toBeHidden();
			const advanced = page.locator('#fax-more > summary');
			await expect(advanced).not.toContainText('Changed');
			await expectNoAxeViolations(page);

			await openMore(page, 'Advanced');
			const attempts = page.getByLabel('Tries per fax');
			await expect(attempts).toHaveValue('3');
			await expect(page.getByLabel('Largest file in MB')).toHaveValue('20');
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
			// The changed setting shows without opening Advanced
			await expect(page.locator('#fax-more > summary')).toContainText('Changed: Tries per fax');
			await expect(page.getByLabel('Tries per fax')).toBeHidden();
			await openMore(page, 'Advanced');
			await expect(page.getByLabel('Tries per fax')).toHaveValue('4');
		});

		test('which new numbers take faxes is one choice', async ({ page }) => {
			await open(page, '/settings?tab=fax', 'Settings');
			await page
				.getByLabel('New numbers take faxes')
				.selectOption({ label: "Only a person's direct number" });
			const sent = nextRequest(page, 'PATCH', /^\/api\/fax\/settings$/);
			const saved = page.waitForResponse(
				(r) => r.request().method() === 'PATCH' && r.url().endsWith('/api/fax/settings') && r.ok()
			);
			await page.getByRole('button', { name: /^Save/ }).click();
			const ask = dialog(page, 'Confirm it is you');
			await Promise.race([saved, ask.waitFor()]);
			if (await ask.isVisible()) await stepUp(page, e2ePassword());
			await saved;
			expect(bodyOf(await sent)).toEqual({ detect_new_numbers: 'direct' });
			await page.reload();
			await expect(page.getByLabel('New numbers take faxes')).toHaveValue('direct');
		});

		test('mail to fax saves its own settings and never shows the password', async ({ page }) => {
			await open(page, '/settings?tab=fax', 'Settings');
			await openMore(page, 'Mail to fax');
			await expect(page.locator('#fax-mail-group').getByRole('heading', { name: 'Mailbox' })).toBeVisible();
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
			await openMore(page, 'Mail to fax');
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
