/**
 * Users and one account, as an owner. Against the fixture server
 * (NEOPBX_FIXTURES=1) the data is tests/fixtures/accounts; the steps are in
 * actions.ts, so a run against a real server needs other names only.
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import fs from 'node:fs';
import {
	addAccount,
	bodyOf,
	confirm,
	dialog,
	moreAction,
	nextRequest,
	open,
	openAccount,
	rowMenu,
	searchUsers,
	stepUp
} from './actions.ts';

const user = JSON.parse(fs.readFileSync('tests/fixtures/accounts/user.json', 'utf8')) as {
	data: Record<string, unknown>;
};

test.skip(process.env.NEOPBX_FIXTURES !== '1', 'the sample data is the fixture server’s');

test.describe('Users', () => {
	test('lists the accounts with their departments, and axe finds nothing', async ({ page }) => {
		await open(page, '/admin/people', 'People');
		await expect(page.getByText('9 accounts')).toBeVisible();
		const row = page.getByRole('row', { name: /Jonas Becker/ });
		await expect(row.getByText('Vertrieb: Manager')).toBeVisible();
		await expect(page.getByRole('row', { name: /Sara Klein/ }).getByText('Disabled')).toBeVisible();
		await expectNoAxeViolations(page);
	});

	test('the search goes to the server and into the address', async ({ page }) => {
		await open(page, '/admin/people', 'People');
		const sent = nextRequest(page, 'GET', /^\/api\/users$/);
		await searchUsers(page, 'lena');
		expect(new URL((await sent).url()).searchParams.get('q')).toBe('lena');
		await expect(page).toHaveURL(/\/admin\/people\?q=lena$/);
	});

	test('a new account without a password shows its one-time link once', async ({ page }) => {
		await open(page, '/admin/people', 'People');
		const sent = nextRequest(page, 'POST', /^\/api\/users$/);
		await addAccount(page, {
			username: 'ida',
			firstName: 'Ida',
			lastName: 'Krause',
			email: 'ida@fernhill-it.example',
			role: 'User'
		});
		const body = bodyOf(await sent);
		expect(body).toMatchObject({ username: 'ida', first_name: 'Ida', role: 'user' });
		expect(body).not.toHaveProperty('password');
		const sheet = dialog(page, 'Account added');
		await expect(sheet.getByText('Copy the link now. It is not shown again.')).toBeVisible();
		await expect(sheet.getByText('http://localhost:3376/set-password#example-link-token')).toBeVisible();
		await sheet.getByRole('button', { name: 'Done' }).click();
		await expect(sheet).toBeHidden();
	});

	test('a password that is too short is refused at the field', async ({ page }) => {
		await open(page, '/admin/people', 'People');
		let posted = false;
		page.on('request', (r) => {
			if (r.method() === 'POST' && r.url().endsWith('/api/users')) posted = true;
		});
		await addAccount(page, {
			username: 'ida',
			firstName: 'Ida',
			lastName: 'Krause',
			email: 'ida@fernhill-it.example',
			password: 'short'
		});
		await expect(dialog(page, 'Add account').getByText('Use at least 8 characters.')).toBeVisible();
		expect(posted).toBe(false);
	});

	test('disable from the row menu asks first and says it worked', async ({ page }) => {
		await open(page, '/admin/people', 'People');
		await rowMenu(page, 'Actions for Lena Hoffmann', 'Disable…');
		const sent = nextRequest(page, 'POST', /^\/api\/users\/\d+\/disable$/);
		await confirm(page, 'Disable this account?', 'Disable account');
		await sent;
		await expect(page.getByText(/disabled\.$/).first()).toBeVisible();
	});
});

test.describe('One account', () => {
	test('shows its facts and departments, and changes a role', async ({ page }) => {
		await open(page, '/admin/people', 'People');
		await openAccount(page, 'Jonas Becker');
		await expect(page.getByRole('row', { name: /Vertrieb/ })).toContainText('Manager');
		await rowMenu(page, 'Actions for Support', 'Change role…');
		const d = dialog(page, 'Role in Support');
		await d.getByLabel('Role', { exact: true }).selectOption({ label: 'Receptionist' });
		const sent = nextRequest(page, 'PUT', /^\/api\/departments\/\d+\/members\/2$/);
		await d.getByRole('button', { name: 'Change role' }).click();
		expect(bodyOf(await sent)).toEqual({ role: 'receptionist' });
		await expect(page.getByText(/is now Receptionist in Support\./)).toBeVisible();
	});

	test('makes a password link and shows it in a dialog', async ({ page }) => {
		await open(page, '/users/2', 'Jonas Becker');
		await moreAction(page, 'Password link…');
		const d = dialog(page, 'Password link');
		await expect(d.getByText('http://localhost:3376/set-password#example-link-token')).toBeVisible();
		await expectNoAxeViolations(page);
	});

	test.describe('with a second factor', () => {
		// The first DELETE and the wrong password are refused on purpose
		test.use({
			allowProblems: [/http 403: (DELETE .*\/second-factor|POST .*\/auth\/step-up)|status of 403/]
		});

		test('removing it asks for the password again first', async ({ page }) => {
			await page.route('**/api/users/2', (route) =>
				route.fulfill({ json: { ...user, data: { ...user.data, second_factor: 'totp' } } })
			);
			await page.route('**/api/me', (route) => route.fulfill({ path: 'tests/fixtures/accounts/me.json' }));
			await open(page, '/users/2', 'Jonas Becker');
			await moreAction(page, 'Remove second factor…');
			await confirm(page, 'Remove the second factor?', 'Remove');
			await stepUp(page, 'wrong one');
			await expect(
				dialog(page, 'Confirm it is you').getByText('The password or code is wrong.')
			).toBeVisible();
			const removed = nextRequest(page, 'DELETE', /^\/api\/users\/2\/second-factor$/);
			await stepUp(page, 'correct horse');
			await removed;
			await expect(page.getByText(/Second factor of .* removed\./)).toBeVisible();
		});
	});

	test('sign in as asks for the password and a reason, then loads the console as the account', async ({
		page
	}) => {
		await page.route('**/api/impersonation/start', (route) =>
			route.fulfill({
				json: {
					success: true,
					data: {
						active: true,
						username: 'jonas',
						admin_username: 'erika',
						reason: 'Ticket 4711',
						started_at: '2026-12-05T10:00:00.000Z',
						expires_at: '2026-12-05T10:30:00.000Z',
						can_extend: true
					}
				}
			})
		);
		await open(page, '/users/2', 'Jonas Becker');
		await moreAction(page, 'Sign in as…');
		const d = dialog(page, 'Sign in as Jonas Becker');
		await d.getByLabel('Your password').fill('correct horse');
		await d.getByLabel(/^Reason/).fill('Ticket 4711');
		const started = nextRequest(page, 'POST', /^\/api\/impersonation\/start$/);
		await d.getByRole('button', { name: 'Start' }).click();
		expect(bodyOf(await started)).toEqual({ user_id: '2', reason: 'Ticket 4711' });
		await expect(page).toHaveURL(/\/admin$/);
	});

	test('sign in as asks for the code when the admin has a second factor', async ({ page }) => {
		const me = JSON.parse(fs.readFileSync('tests/fixtures/accounts/me.json', 'utf8')) as {
			data: Record<string, unknown>;
		};
		await page.route('**/api/me', (route) =>
			route.fulfill({ json: { ...me, data: { ...me.data, second_factor: 'totp' } } })
		);
		let steppedUp = false;
		page.on('request', (r) => {
			if (r.url().endsWith('/api/auth/step-up')) steppedUp = true;
		});
		await open(page, '/users/2', 'Jonas Becker');
		await moreAction(page, 'Sign in as…');
		const d = dialog(page, 'Sign in as Jonas Becker');
		await d.getByLabel('Your password').fill('correct horse');
		await d.getByLabel(/^Reason/).fill('Ticket 4711');
		await d.getByRole('button', { name: 'Start' }).click();
		await expect(d.getByText('Enter the code.')).toBeVisible();
		expect(steppedUp).toBe(false);
	});
});
