/**
 * The presence rules on a department's page against a seeded server: the
 * pickup rule of Support changed, saved and set back, and the shares.
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { bodyOf, nextRequest, open } from '../people/actions.ts';
import { departmentId } from './actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.describe.configure({ mode: 'serial' });

test('Support’s pickup rule changes and goes back, and axe finds nothing', async ({ page, baseURL }) => {
	const id = await departmentId(baseURL!, 'Support');
	await open(page, `/departments/${id}`, 'Support');
	const section = page.locator('section#presence');
	await expect(section.getByRole('heading', { name: 'Presence and pickup' })).toBeVisible();
	await expect(section.getByRole('radio', { name: /Colleagues of the department/ })).toBeChecked();
	await expect(section.getByRole('checkbox', { name: 'Fernhill IT' })).toBeChecked();
	await expectNoAxeViolations(page);

	const saved = nextRequest(page, 'PATCH', new RegExp(`^/api/departments/${id}/presence$`));
	await section.getByRole('radio', { name: /Only people with call control/ }).check();
	await section.getByRole('button', { name: 'Save presence rules' }).click();
	expect(bodyOf(await saved)).toEqual({ pickup: 'permission' });
	await expect(section.getByText('Presence rules saved.')).toBeVisible();

	await page.reload();
	await expect(section.getByRole('radio', { name: /Only people with call control/ })).toBeChecked();
	const back = nextRequest(page, 'PATCH', new RegExp(`^/api/departments/${id}/presence$`));
	await section.getByRole('radio', { name: /Colleagues of the department/ }).check();
	await section.getByRole('checkbox', { name: 'Sales' }).check();
	await section.getByRole('button', { name: 'Save presence rules' }).click();
	const body = bodyOf(await back);
	expect(body.pickup).toBe('department');
	expect((body.shared_with as string[]).length).toBe(2);
	await expect(section.getByText('Presence rules saved.')).toBeVisible();

	const restore = nextRequest(page, 'PATCH', new RegExp(`^/api/departments/${id}/presence$`));
	await section.getByRole('checkbox', { name: 'Sales' }).uncheck();
	await section.getByRole('button', { name: 'Save presence rules' }).click();
	expect((bodyOf(await restore).shared_with as string[]).length).toBe(1);
});
