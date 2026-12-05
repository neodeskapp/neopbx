/**
 * "Forgot your password?" against the seeded server: the sign-in page
 * links to the request, the answer is the same for an account that exists
 * and one that does not, and the mailed link sets a new password.
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { UI, authFile } from '../roles.ts';
import {
	keptSession,
	linkIn,
	mailDir,
	readMails,
	signInApi,
	uniqueName,
	waitForMail,
	write
} from '../stack.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1' || !mailDir(), 'needs a seeded server with its mail folder');
test.use({ role: 'anonymous' });

test('the mailed link sets a new password, and an unknown name gets the same answer', async ({
	page,
	baseURL
}) => {
	const owner = await keptSession(baseURL!, authFile('owner'));
	const username = uniqueName('forgot');
	const email = `${username}@fernhill.example`;
	await write(owner, 'POST', '/api/users', {
		username,
		email,
		first_name: 'Jana',
		last_name: 'Roth',
		role: 'user',
		password: 'old-password-1'
	});
	await owner.ctx.dispose();

	await page.goto(`${UI}/login`);
	await page.getByRole('link', { name: 'Forgot your password?' }).click();
	await expect(page.getByRole('heading', { level: 1, name: 'Reset your password' })).toBeVisible();
	await expectNoAxeViolations(page);
	await page.getByLabel('Username or email address').fill(email);
	await page.getByRole('button', { name: 'Send link' }).click();
	const answer = page.getByText('If an account fits, a mail with a link is on its way.', { exact: false });
	await expect(answer).toBeVisible();

	const m = await waitForMail((x) => x.kind === 'password_reset' && x.to === email);
	expect(m.subject).toBe('Reset your password');
	expect(m.text).toContain('If it was not you, ignore this mail.');

	// A name nobody has: the same words, and no mail
	const before = readMails().length;
	await page.goto(`${UI}/set-password`);
	await page.getByLabel('Username or email address').fill(uniqueName('nobody'));
	await page.getByRole('button', { name: 'Send link' }).click();
	await expect(answer).toBeVisible();
	await page.waitForTimeout(1500);
	expect(
		readMails()
			.slice(before)
			.filter((x) => x.kind === 'password_reset')
	).toEqual([]);

	const link = new URL(linkIn(m));
	await page.goto(`${UI}/set-password${link.hash}`);
	await expect(page.getByText(/The link works until/)).toBeVisible();
	await page.getByLabel('Password', { exact: false }).first().fill('new-password-1');
	await page.getByLabel('Password again').fill('new-password-1');
	await page.getByRole('button', { name: 'Set the password' }).click();
	await expect(page.getByRole('heading', { level: 1, name: 'Your password is set' })).toBeVisible();
	const s = await signInApi(baseURL!, username, 'new-password-1');
	await s.ctx.dispose();
	// The password changed with a link while the account had one: it hears about it
	await waitForMail((x) => x.kind === 'password_changed' && x.to === email);
});
