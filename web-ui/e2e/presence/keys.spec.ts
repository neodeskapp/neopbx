/**
 * The keys of a device against a seeded server (.github/test-stack/up.sh):
 * the reception's desk phone with its BLF and speed dial keys, a key added,
 * moved and removed again on the owner's phone, a refused value, and a
 * person who changes the keys of their own phone without any device
 * permission. The specs change the owner's phone, so they run in order.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test presence
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { bodyOf, confirm, dialog, nextRequest, open, rowMenu } from '../people/actions.ts';
import { addKey, deskPhoneOf } from './actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.describe.configure({ mode: 'serial' });

test('lists the reception phone’s keys in order with their targets, and axe finds nothing', async ({
	page,
	baseURL
}) => {
	const id = await deskPhoneOf(baseURL!, '202');
	await open(page, `/devices/${id}/keys`, 'Keys of Desk phone');
	await expect(page.getByText(/extension 202 \(Lea Brandt\)/)).toBeVisible();
	await expect(page.getByText('11 keys')).toBeVisible();
	const clara = page.getByRole('row', { name: /Clara Fernhill/ }).first();
	await expect(clara).toContainText('BLF');
	await expect(clara).toContainText('200 Clara Fernhill');
	await expect(page.getByRole('row', { name: /Main number/ })).toContainText('+493023125000');
	await expectNoAxeViolations(page);
});

test('adds a BLF key, moves it up and removes it again', async ({ page, baseURL }) => {
	const id = await deskPhoneOf(baseURL!, '200');
	await open(page, `/devices/${id}/keys`, 'Keys of Desk phone');
	await expect(page.getByText('4 keys')).toBeVisible();

	const added = nextRequest(page, 'PUT', new RegExp(`^/api/devices/${id}/keys$`));
	await addKey(page, { target: /^203 /, label: 'E2E colleague' });
	const keys = bodyOf(await added).keys as Record<string, unknown>[];
	expect(keys).toHaveLength(5);
	expect(keys[4]).toMatchObject({ kind: 'blf', label: 'E2E colleague', value: '' });
	await expect(page.getByText('Key 5 added.')).toBeVisible();
	await expect(page.getByRole('row', { name: /E2E colleague/ })).toContainText('5');

	const moved = nextRequest(page, 'PUT', new RegExp(`^/api/devices/${id}/keys$`));
	await rowMenu(page, 'Actions for key 5', 'Move up');
	expect((bodyOf(await moved).keys as Record<string, unknown>[])[3]).toMatchObject({
		label: 'E2E colleague'
	});
	await expect(page.getByText('The key is now at position 4.')).toBeVisible();

	await rowMenu(page, 'Actions for key 4', 'Remove…');
	const removed = nextRequest(page, 'PUT', new RegExp(`^/api/devices/${id}/keys$`));
	await confirm(page, 'Remove the key?', 'Remove key');
	expect(bodyOf(await removed).keys).toHaveLength(4);
	await expect(page.getByText('Key 4 removed.')).toBeVisible();
	await expect(page.getByRole('row', { name: /E2E colleague/ })).toHaveCount(0);
});

test('a speed dial with letters is refused before it is sent', async ({ page, baseURL }) => {
	const id = await deskPhoneOf(baseURL!, '200');
	await open(page, `/devices/${id}/keys`, 'Keys of Desk phone');
	let sent = false;
	page.on('request', (r) => {
		if (r.method() === 'PUT' && r.url().includes('/keys')) sent = true;
	});
	await addKey(page, { kind: 'speed_dial', value: 'call reception' });
	const sheet = dialog(page, 'Add a key');
	await expect(sheet.getByText('This value does not fit the kind of key.')).toBeVisible();
	await sheet.getByRole('button', { name: 'Cancel' }).click();
	expect(sent).toBe(false);
});

test.describe('as a person without device permissions', () => {
	/** Another person's phone answers 404, which the page shows */
	test.use({ role: 'user', allowProblems: /http 404: GET .*\/api\/devices\/\d+\/keys|status of 404/ });

	test('changes the keys of their own phone, and finds no other phone', async ({ page, baseURL }) => {
		const own = await deskPhoneOf(baseURL!, '301');
		const other = await deskPhoneOf(baseURL!, '202');
		await open(page, `/devices/${own}/keys`, 'Keys of Desk phone');
		await expect(page.getByText(/extension 301 \(Ben Schulz\)/)).toBeVisible();
		const added = nextRequest(page, 'PUT', new RegExp(`^/api/devices/${own}/keys$`));
		await addKey(page, { kind: 'speed_dial', value: '*20*', label: 'Pick up' });
		await added;
		await expect(page.getByText('Key 1 added.')).toBeVisible();
		await rowMenu(page, 'Actions for key 1', 'Remove…');
		await confirm(page, 'Remove the key?', 'Remove key');
		await expect(page.getByText('Key 1 removed.')).toBeVisible();

		await open(page, `/devices/${other}/keys`, 'Device not found');
	});
});
