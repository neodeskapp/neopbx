/**
 * Trunks against a seeded server (.github/test-stack/up.sh, Asterisk off):
 * the list with each trunk's state, the guided Add trunk with a provider
 * template and by hand, a trunk's page with Test registration, its
 * departments and call limits, turning it off and deleting it, and what a
 * department role may do. Each test removes what it made.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test calling/trunks
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { write } from '../stack.ts';
import {
	bodyOf,
	confirm,
	dialog,
	nextRequest,
	open,
	ownerApi,
	pickProvider,
	removeTrunk,
	toast,
	trunkId
} from './actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
// One after the other: the Trunks page asks for the status of every trunk
// it lists, and a test running beside it could delete one in between (#578)
test.describe.configure({ mode: 'default' });

test.describe('Trunks', () => {
	test('lists the trunks with their state, and axe finds nothing', async ({ page }) => {
		await open(page, '/admin/lines', /^(Lines|Providers)$/);
		await expect(page.getByRole('row', { name: /Plusnet main line/ })).toContainText('Off');
		await expect(page.getByRole('row', { name: /Plusnet main line/ })).toContainText(
			'Plusnet IPfonie Extended'
		);
		// On, but the test stack runs without Asterisk
		await expect(page.getByRole('row', { name: /Fernhill backup line/ })).toContainText('Without Asterisk');
		await expect(page.getByRole('row', { name: /Fernhill backup line/ })).toContainText('Generic SIP trunk');
		await expectNoAxeViolations(page);
	});

	test('adds a trunk from a template with only the fields the template names, in the provider words', async ({
		page,
		baseURL
	}) => {
		const name = 'Plusnet basic e2e';
		const api = await ownerApi(baseURL!);
		await removeTrunk(api, name);
		try {
			await open(page, '/admin/lines', /^(Lines|Providers)$/);
			await page.getByRole('button', { name: 'Add trunk' }).click();
			const sheet = dialog(page, 'Add trunk');
			await expect(sheet.getByText('Step 1 of 2: the provider')).toBeVisible();
			await expect(sheet.getByLabel('Country')).toHaveValue('DE');
			await pickProvider(page, 'plusnet basic', /IPfonie Basic/);
			await expect(sheet.getByLabel('SIP user name')).toBeVisible();
			await expect(sheet.getByLabel('SIP password')).toBeVisible();
			await expect(sheet.getByLabel(/^Phone numbers/)).toBeVisible();
			// The template names no proxy and no domain, so the sheet asks for neither
			await expect(sheet.getByLabel('Outbound proxy')).toHaveCount(0);
			await expect(sheet.getByLabel('SIP domain')).toHaveCount(0);
			// The template's notes, as the provider wrote them
			await expect(sheet.getByText('Leave the SIP proxy field empty in the standard setup.')).toBeVisible();
			await expectNoAxeViolations(page);

			await sheet.getByLabel('Name', { exact: true }).fill(name);
			// A missing login is named before anything is sent
			await sheet.getByRole('button', { name: 'Add trunk' }).click();
			await expect(sheet.getByText('This field is needed.').first()).toBeVisible();

			await sheet.getByLabel('SIP user name').fill('3023125');
			await sheet.getByLabel('SIP password').fill('e2e-not-a-login');
			await sheet.getByLabel(/^Phone numbers/).fill('+49 30 23125 600\n+49 30 23125-601');
			const sent = nextRequest(page, 'POST', /^\/api\/trunks$/);
			await sheet.getByRole('button', { name: 'Add trunk' }).click();
			expect(bodyOf(await sent)).toEqual({
				name,
				template_id: 'plusnet-ipfonie-basic',
				variant: 'registration',
				transport: 'udp',
				inputs: { login: '3023125' },
				password: 'e2e-not-a-login',
				numbers: ['+493023125600', '+493023125601'],
				main_number: '+493023125600'
			});
			await expect(page.getByRole('heading', { level: 1, name })).toBeVisible();
			await expect(toast(page, `${name} added.`)).toBeVisible();
			await expect(page.getByText('+493023125601')).toBeVisible();
		} finally {
			await removeTrunk(api, name);
		}
	});

	test('the steps of Add trunk go on at the next field with the keyboard', async ({ page }) => {
		await open(page, '/admin/lines', /^(Lines|Providers)$/);
		await page.getByRole('button', { name: 'Add trunk' }).focus();
		await page.keyboard.press('Enter');
		const sheet = dialog(page, 'Add trunk');
		const search = sheet.getByRole('searchbox', { name: 'Search providers' });
		await expect(search).toBeFocused();
		await page.keyboard.type('plusnet basic');
		await page.keyboard.press('Tab');
		await expect(sheet.getByRole('button', { name: /IPfonie Basic/ })).toBeFocused();
		await page.keyboard.press('Enter');
		// The chosen row is gone; the keyboard goes on in the template's first field
		await expect(sheet.getByLabel('Name', { exact: true })).toBeFocused();
		await sheet.getByRole('button', { name: 'Back' }).focus();
		await page.keyboard.press('Enter');
		await expect(search).toBeFocused();
		await page.keyboard.press('Escape');
		await expect(page.getByRole('button', { name: 'Add trunk' })).toBeFocused();
	});

	test('adds a generic trunk by hand and refuses a port that is none', async ({ page, baseURL }) => {
		const name = 'Generic e2e';
		const api = await ownerApi(baseURL!);
		await removeTrunk(api, name);
		try {
			await open(page, '/admin/lines', /^(Lines|Providers)$/);
			await page.getByRole('button', { name: 'Add trunk' }).click();
			const sheet = dialog(page, 'Add trunk');
			await sheet.getByRole('button', { name: /Generic SIP trunk/ }).click();
			await sheet.getByLabel('Name', { exact: true }).fill(name);
			await sheet.getByRole('radio', { name: /By address/ }).check();
			await sheet.getByLabel('Server', { exact: true }).fill('192.0.2.40');
			await sheet.getByLabel('Port', { exact: true }).fill('99999');
			await sheet.getByRole('button', { name: 'Add trunk' }).click();
			await expect(sheet.getByText('Enter a port from 1 to 65535.')).toBeVisible();
			await sheet.getByLabel('Port', { exact: true }).fill('5070');
			const sent = nextRequest(page, 'POST', /^\/api\/trunks$/);
			await sheet.getByRole('button', { name: 'Add trunk' }).click();
			const body = bodyOf(await sent);
			expect(body.template_id).toBe('generic');
			expect(body.settings).toMatchObject({ mode: 'address', host: '192.0.2.40', port: 5070 });
			await expect(page.getByRole('heading', { level: 1, name })).toBeVisible();
			await expect(page.getByText('By address')).toBeVisible();
		} finally {
			await removeTrunk(api, name);
		}
	});

	test('departments and call limits are saved and shown', async ({ page, baseURL }) => {
		const api = await ownerApi(baseURL!);
		const id = await trunkId(api, 'Fernhill backup line');
		try {
			await open(page, `/trunks/${id}`, 'Fernhill backup line');
			await expect(page.getByText('No department is named.')).toBeVisible();
			await page.getByRole('button', { name: 'Change' }).click();
			const sheet = dialog(page, 'Departments and call limits');
			await sheet.getByRole('checkbox', { name: 'Sales' }).check();
			await sheet.getByLabel('Call limit of Sales').fill('3');
			const sent = nextRequest(page, 'PUT', /\/api\/trunks\/\d+\/departments$/);
			await sheet.getByRole('button', { name: 'Save' }).click();
			const body = bodyOf(await sent) as { departments: { department_id: string; call_limit: number }[] };
			expect(body.departments).toHaveLength(1);
			expect(body.departments[0]!.call_limit).toBe(3);
			await expect(page.getByRole('row', { name: /Sales/ })).toContainText('3');
		} finally {
			await write(api, 'PUT', `/api/trunks/${id}/departments`, { departments: [] });
		}
	});

	test('turns a trunk off and deletes it after asking', async ({ page, baseURL }) => {
		const name = 'Delete me e2e';
		const api = await ownerApi(baseURL!);
		await removeTrunk(api, name);
		const t = await write<{ id: string }>(api, 'POST', '/api/trunks', {
			name,
			template_id: 'generic',
			transport: 'udp',
			settings: { mode: 'address', host: '192.0.2.41' }
		});
		try {
			await open(page, `/trunks/${t.id}`, name);
			await page.getByRole('button', { name: 'Turn off…' }).click();
			await confirm(page, 'Turn off this trunk?', 'Turn off');
			await expect(toast(page, `${name} is off.`)).toBeVisible();
			await expect(page.getByRole('button', { name: 'Turn on' })).toBeVisible();
			await page.getByRole('button', { name: 'Delete…' }).click();
			await confirm(page, 'Delete this trunk?', 'Delete trunk');
			await expect(page.getByRole('heading', { level: 1, name: /^(Lines|Providers)$/ })).toBeVisible();
			await expect(toast(page, `${name} deleted.`)).toBeVisible();
			await expect(page.getByRole('row', { name: new RegExp(name) })).toHaveCount(0);
		} finally {
			await removeTrunk(api, name);
		}
	});
});

test.describe('Test registration', () => {
	// The test stack runs without Asterisk: the server refuses with 409
	test.use({ allowProblems: /http 409: POST .*\/register|status of 409/ });

	test('Test registration says near the button that the server runs without Asterisk', async ({
		page,
		baseURL
	}) => {
		const api = await ownerApi(baseURL!);
		const id = await trunkId(api, 'Fernhill backup line');
		await open(page, `/trunks/${id}`, 'Fernhill backup line');
		await page.getByRole('button', { name: 'Test registration' }).click();
		await expect(page.getByText('This server runs without Asterisk.')).toBeVisible();
		await expectNoAxeViolations(page);
	});
});

test.describe('Trunks for a department role', () => {
	test.use({ role: 'manager' });

	test('a manager sees the trunks Support may use and cannot change them', async ({ page }) => {
		await open(page, '/admin/lines', /^(Lines|Providers)$/);
		await expect(page.getByRole('row', { name: /Plusnet main line/ })).toBeVisible();
		// Telekom sales line is for Sales only
		await expect(page.getByRole('row', { name: /Telekom sales line/ })).toHaveCount(0);
		await expect(page.getByRole('button', { name: 'Add trunk' })).toHaveCount(0);
		await expectNoAxeViolations(page);
	});
});
