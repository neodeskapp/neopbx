/**
 * The page a one-time password link opens, against a seeded server: a new
 * link sets the password once, a used link and an expired one (seeded by
 * devseed) are refused, and the token leaves the address bar.
 */
import { test, expect, expectNoAxeViolations } from './fixtures.ts';
import { UI, authFile, e2ePassword, stackSecret } from './roles.ts';
import { keptSession, makeAccount, passwordLinkToken, signInApi, uniqueName, write } from './stack.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
// A link the server does not know is answered 404; Chromium logs it as a console error too
test.use({
	role: 'anonymous',
	allowProblems: /http 404: (GET|POST) .*\/api\/auth\/password-links\/|status of 404/
});

async function newLink(baseURL: string): Promise<{ username: string; token: string }> {
	const owner = await keptSession(baseURL, authFile('owner'));
	const username = uniqueName('link');
	const id = await makeAccount(owner, { username, first_name: 'Lina', last_name: 'Berg' });
	// A link for someone else needs the password proven again
	await write(owner, 'POST', '/api/auth/step-up', { password: e2ePassword() });
	const token = await passwordLinkToken(owner, id);
	await owner.ctx.dispose();
	return { username, token };
}

test('a new link sets the password once, then the account signs in with it', async ({ page, baseURL }) => {
	const { username, token } = await newLink(baseURL!);
	await page.goto(`${UI}/set-password#${token}`);
	await expect(page.getByRole('heading', { level: 1, name: 'Set your password' })).toBeVisible();
	await expect(page.getByText(`Choose a password for Lina Berg, account ${username}.`)).toBeVisible();
	// The token left the address bar
	await expect.poll(() => new URL(page.url()).hash).toBe('');
	await expectNoAxeViolations(page);

	await page.getByLabel('Password', { exact: false }).first().fill('short');
	await page.getByLabel('Password again').fill('short');
	await page.getByRole('button', { name: 'Set the password' }).click();
	await expect(page.getByText('The password needs at least 8 characters.')).toBeVisible();

	await page.getByLabel('Password', { exact: false }).first().fill('link-password-1');
	await page.getByLabel('Password again').fill('link-password-1');
	await page.getByRole('button', { name: 'Set the password' }).click();
	await expect(page.getByRole('heading', { level: 1, name: 'Your password is set' })).toBeVisible();
	await expectNoAxeViolations(page);

	const s = await signInApi(baseURL!, username, 'link-password-1');
	await s.ctx.dispose();

	// The link is spent
	await page.goto(`${UI}/set-password#${token}`);
	await expect(page.getByRole('heading', { level: 1, name: 'This link does not work' })).toBeVisible();
	await expect(page.getByText('The link is unknown, used or expired.', { exact: false })).toBeVisible();
	await page.getByRole('link', { name: 'Go to the sign-in page' }).click();
	await expect(page.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible();
});

test('the link page works by keyboard alone, in dark and in forced colours (#138)', async ({
	page,
	baseURL
}) => {
	const { token } = await newLink(baseURL!);
	await page.emulateMedia({ colorScheme: 'dark' });
	await page.goto(`${UI}/set-password#${token}`);
	await expect(page.getByRole('heading', { level: 1, name: 'Set your password' })).toBeVisible();
	await expectNoAxeViolations(page);
	const password = page.getByLabel('Password', { exact: false }).first();
	await password.focus();
	await page.keyboard.type('link-password-2');
	await page.keyboard.press('Tab');
	await expect(page.getByRole('button', { name: 'Show password' }).first()).toBeFocused();
	await page.keyboard.press('Tab');
	await expect(page.getByLabel('Password again')).toBeFocused();
	await page.keyboard.type('link-password-2');
	const submit = page.getByRole('button', { name: 'Set the password' });
	for (let i = 0; i < 3 && !(await submit.evaluate((el) => el === document.activeElement)); i++)
		await page.keyboard.press('Tab');
	await expect(submit).toBeFocused();
	await page.emulateMedia({ forcedColors: 'active', colorScheme: 'dark' });
	expect(await password.evaluate((el) => getComputedStyle(el).borderTopStyle)).not.toBe('none');
	const face = await submit.evaluate((el) => {
		const cs = getComputedStyle(el);
		return { border: cs.borderTopStyle, color: cs.color, background: cs.backgroundColor };
	});
	expect(face.border).not.toBe('none');
	expect(face.color).not.toBe(face.background);
	await page.keyboard.press('Enter');
	await expect(page.getByRole('heading', { level: 1, name: 'Your password is set' })).toBeVisible();
});

test('an expired link is refused', async ({ page }) => {
	const token = stackSecret('expired_password_link');
	test.skip(!token, 'no expired link in E2E_SECRETS_DIR');
	await page.goto(`${UI}/set-password#${token}`);
	await expect(page.getByRole('heading', { level: 1, name: 'This link does not work' })).toBeVisible();
	await expect(page.getByLabel('Password again')).toHaveCount(0);
	await expectNoAxeViolations(page);
});

test('without a token the page offers a link by mail, since the seeded server can send mail', async ({
	page
}) => {
	await page.goto(`${UI}/set-password`);
	await expect(page.getByRole('heading', { level: 1, name: 'Reset your password' })).toBeVisible();
	await expect(page.getByLabel('Username or email address')).toBeVisible();
	await expectNoAxeViolations(page);
});
