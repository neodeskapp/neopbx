/**
 * The meetings page against a seeded server (.github/test-stack/up.sh):
 * the owner's seeded personal room and meetings, a scheduled meeting made
 * with invitees and its invitation mails, its deletion, the meeting page a
 * guest opens by link before joining, and what a user sees. Meetings are
 * off on the seeded server, so the meeting page says so after the device
 * check; e2e/meetings/room.spec.ts runs real meetings.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test meetings/meetings
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { confirm, open } from '../people/actions.ts';
import { readMails } from '../stack.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.describe.configure({ mode: 'serial' });

test.use({ allowProblems: /http 4(04|09|03): .*\/api\/meet|status of 4(04|09|03)/ });

test.describe('Meetings', () => {
	test('shows the personal room and the seeded meetings; axe finds nothing', async ({ page }) => {
		await open(page, '/meetings', 'Meetings');
		await expect(page.getByRole('heading', { name: 'Your personal room' })).toBeVisible();
		await expect(page.getByText(/^\d{9}$/).first()).toBeVisible();
		await expect(page.getByRole('row', { name: /Weekly team call/ })).toBeVisible();
		await expect(page.getByRole('row', { name: /Customer onboarding: Albers & Partner/ })).toBeVisible();
		await expectNoAxeViolations(page);
	});

	test('makes a scheduled meeting with invitees and mails them the invitation', async ({ page }) => {
		await open(page, '/meetings', 'Meetings');
		await page.getByRole('button', { name: 'New meeting' }).click();
		const sheet = page.getByRole('dialog', { name: 'New meeting' });
		await sheet.getByLabel('Title').fill('Supplier review');
		await sheet.getByLabel('Passcode').fill('12ab');
		await sheet.getByRole('button', { name: 'Create meeting' }).click();
		await expect(sheet.getByText('A passcode has 4 to 10 digits.')).toBeVisible();
		await sheet.getByLabel('Passcode').fill('551204');
		await sheet.getByLabel('Invitees').fill('Lena Vogt <lena.vogt@vogt.example>');
		await sheet.getByRole('button', { name: 'Create meeting' }).click();
		await expect(page.getByText('Meeting Supplier review created.').first()).toBeVisible();
		const before = readMails().length;
		await page.getByRole('button', { name: 'Actions for Supplier review' }).click();
		await page.getByRole('menuitem', { name: 'Send invitations' }).click();
		await expect(page.getByText('Invitations sent: 1').first()).toBeVisible();
		await expect
			.poll(
				() =>
					readMails()
						.slice(before)
						.find((m) => m.to === 'lena.vogt@vogt.example')?.subject ?? ''
			)
			.toBe('Invitation: Supplier review');
	});

	test('deletes the meeting after asking', async ({ page }) => {
		await open(page, '/meetings', 'Meetings');
		await page.getByRole('button', { name: 'Actions for Supplier review' }).click();
		await page.getByRole('menuitem', { name: 'Delete…' }).click();
		await confirm(page, 'Delete the meeting?', 'Delete');
		await expect(page.getByText('Meeting Supplier review deleted.').first()).toBeVisible();
		await expect(page.getByRole('row', { name: /Supplier review/ })).toHaveCount(0);
	});

	test.describe('as a user', () => {
		test.use({ role: 'user' });
		test('sees no meetings of others and no settings, and sets up a personal room', async ({ page }) => {
			await open(page, '/meetings', 'Meetings');
			await expect(page.getByRole('row', { name: /Weekly team call/ })).toHaveCount(0);
			await expect(page.getByRole('heading', { name: 'Meeting settings' })).toHaveCount(0);
			const setUp = page.getByRole('button', { name: 'Set up your personal room' });
			if (await setUp.isVisible()) {
				await setUp.click();
				await expect(page.getByText('Your personal room is ready.').first()).toBeVisible();
			}
			await expect(page.getByRole('button', { name: 'Start' })).toBeVisible();
		});
	});
});

test.describe('The meeting page', () => {
	test.use({ role: 'anonymous' });

	test('says that there is no meeting behind an unknown link', async ({ page }) => {
		await page.goto('/meet/aaaaaaaaaaaaaaaaaaaaaaaaaa');
		await expect(page.getByText('There is no meeting at this address. Check the link.')).toBeVisible();
		await expectNoAxeViolations(page);
	});
});
