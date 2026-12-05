/**
 * Steps of the BLF and presence specs: find seeded records through the
 * owner's API session, and add a key through the sheet.
 */
import { expect, type Page } from '@playwright/test';
import { authFile } from '../roles.ts';
import { keptSession, type ApiSession } from '../stack.ts';
import { dialog } from '../people/actions.ts';

let owner: ApiSession | null = null;

/** The owner's API session, kept between the steps of a spec file */
export async function ownerApi(baseURL: string): Promise<ApiSession> {
	owner ??= await keptSession(baseURL, authFile('owner'));
	return owner;
}

async function data<T>(s: ApiSession, url: string): Promise<T> {
	const res = await s.ctx.get(url);
	const body = (await res.json()) as { success: boolean; data: T };
	expect(body.success, url).toBe(true);
	return body.data;
}

/** The id of the desk phone of an extension number */
export async function deskPhoneOf(baseURL: string, number: string): Promise<string> {
	const s = await ownerApi(baseURL);
	const ext = await data<{ items: { id: string; number: string }[] }>(s, `/api/extensions?search=${number}`);
	const x = ext.items.find((e) => e.number === number);
	expect(x, `extension ${number}`).toBeTruthy();
	const devs = await data<{ items: { id: string; kind: string }[] }>(s, `/api/devices?extension_id=${x!.id}`);
	const desk = devs.items.find((d) => d.kind === 'desk_phone');
	expect(desk, `desk phone of ${number}`).toBeTruthy();
	return desk!.id;
}

/** The id of a department by name */
export async function departmentId(baseURL: string, name: string): Promise<string> {
	const s = await ownerApi(baseURL);
	const deps = await data<{ items: { id: string; name: string }[] }>(s, '/api/departments?limit=100');
	const d = deps.items.find((x) => x.name === name);
	expect(d, name).toBeTruthy();
	return d!.id;
}

/** Adds a key through the sheet */
export async function addKey(
	page: Page,
	key: { kind?: string; target?: RegExp; value?: string; label?: string }
): Promise<void> {
	await page.getByRole('button', { name: 'Add key' }).click();
	const sheet = dialog(page, 'Add a key');
	await expect(sheet).toBeVisible();
	if (key.kind) await sheet.getByLabel('Kind').selectOption(key.kind);
	if (key.target) {
		const select = sheet.getByRole('combobox', { name: /^Extension/ });
		await expect(select.locator('option', { hasText: key.target })).toHaveCount(1);
		const value = await select.locator('option', { hasText: key.target }).getAttribute('value');
		await select.selectOption(value ?? '');
	}
	if (key.value !== undefined) await sheet.getByRole('textbox', { name: /^Value/ }).fill(key.value);
	if (key.label !== undefined) await sheet.getByRole('textbox', { name: /^Label/ }).fill(key.label);
	await sheet.getByRole('button', { name: 'Add key' }).click();
}
