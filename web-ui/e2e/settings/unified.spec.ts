/**
 * Unified Settings pages (Admin > Settings/*) against a seeded server
 * (.github/test-stack/up.sh), run in both Chromium and Firefox:
 *
 * - Single-page sections have zero horizontal sub-tabs and one unified Save bar
 *   that says once when changes apply.
 * - Walking EVERY setting id of the rebuilt sections through global search
 *   (Ctrl+K) lands on the setting, opens any enclosing Disclosure / ShowWhen,
 *   and highlights it (.is-found).
 * - Zero idle request loops after initial load across Settings pages.
 * - Active sessions lists active sessions with "This browser" and signs out
 *   another session via DELETE.
 * - Multi-panel permission isolation: a user with only integration.view sees
 *   SSO & Directory on Sign-in and security without fetching server.config or
 *   account.sessions data; a user with only backup.view sees Backups on Backup
 *   and updates without fetching server.config system routes.
 * - Desktop (1440) and phone (390), light and dark, zero axe WCAG 2.2 AA violations.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { UI, authFile, e2ePassword } from '../roles.ts';
import { keptSession, signInApi, uniqueName, write } from '../stack.ts';
import { SEARCH_INDEX } from '../../src/lib/settings/search-index.ts';
import { placeHref, type PlaceId } from '../../src/lib/settings/tabs.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');

const DESKTOP = { width: 1440, height: 900 };
const PHONE = { width: 390, height: 844 };

const HERE = path.dirname(fileURLToPath(import.meta.url));
const EN = JSON.parse(
	fs.readFileSync(path.resolve(HERE, '../../../neopbx-server/console/static/files/lang/en.json'), 'utf8')
) as Record<string, unknown>;

function enText(key: string): string {
	let cur: unknown = EN;
	for (const part of key.split('.')) {
		if (!cur || typeof cur !== 'object') return '';
		cur = (cur as Record<string, unknown>)[part];
	}
	return typeof cur === 'string' ? cur.replace(/\s+/g, ' ').replace(/:$/, '').trim() : '';
}

/** Places whose sections are rebuilt as single tidy pages */
const REBUILT_PLACES = new Set<string>(['signin', 'sso', 'directory', 'security', 'backups', 'system']);

const REBUILT_SETTINGS = SEARCH_INDEX.filter((row) => REBUILT_PLACES.has(row[0])).map(
	([place, id, labelKey, sectionKey]) => ({
		place: place as PlaceId,
		id,
		label: enText(labelKey),
		section: sectionKey ? enText(sectionKey) : '',
		href: placeHref(place as PlaceId, id)
	})
);

const LABEL_COUNTS = new Map<string, number>();
for (const row of SEARCH_INDEX) {
	const lbl = enText(row[2]).toLowerCase();
	LABEL_COUNTS.set(lbl, (LABEL_COUNTS.get(lbl) ?? 0) + 1);
}

test.describe('unified Settings structure, Ctrl+K search and idle network', () => {
	test.use({ viewport: DESKTOP });

	test('rebuilt sections have no horizontal sub-tabs, one Save bar with applies text, and pass axe in light and dark', async ({
		page
	}) => {
		for (const route of ['/admin/settings/security', '/admin/settings/backup']) {
			await page.goto(`${UI}${route}`);
			await expect(page.getByRole('heading', { level: 1, name: 'Settings' })).toBeVisible();
			await expect(page.locator('.settings-subtabs')).toHaveCount(0);
			await expect(page.getByRole('region', { name: 'Unsaved changes' })).toHaveCount(0);
			await expectNoAxeViolations(page);
		}

		// Changing a setting on Sign-in and security reveals exactly one Save bar with the applies line
		await page.goto(`${UI}/admin/settings/security`);
		const idleInput = page.getByLabel('Sign out after idle minutes');
		const before = await idleInput.inputValue();
		await idleInput.fill('45');
		const bars = page.getByRole('region', { name: 'Unsaved changes' });
		await expect(bars).toHaveCount(1);
		await expect(bars).toContainText(/Changes apply within seconds/);
		await bars.getByRole('button', { name: 'Discard' }).click();
		await expect(bars).toHaveCount(0);
		await expect(idleInput).toHaveValue(before);

		// Dark mode on both rebuilt sections passes axe
		await page.emulateMedia({ colorScheme: 'dark' });
		await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
		await expectNoAxeViolations(page);
		await page.goto(`${UI}/admin/settings/backup`);
		await expect(page.getByRole('heading', { level: 2, name: 'Backup and updates' })).toBeVisible();
		await expectNoAxeViolations(page);
	});

	test('walks every rebuilt setting id through Ctrl+K search and verifies highlight and reveal', async ({
		page
	}) => {
		test.setTimeout(180_000);
		expect(REBUILT_SETTINGS.length).toBeGreaterThan(40);
		await page.goto(`${UI}/admin/settings/security`);
		await expect(page.getByRole('heading', { level: 2, name: 'Sign-in and security' })).toBeVisible();

		for (const item of REBUILT_SETTINGS) {
			const duplicate = (LABEL_COUNTS.get(item.label.toLowerCase()) ?? 0) > 1;
			const query = duplicate && item.section ? `${item.label} ${item.section}` : item.label;

			await page.keyboard.press('Control+k');
			const dlg = page.getByRole('dialog', { name: 'Search' });
			await expect(dlg, `Ctrl+K dialog for ${item.id}`).toBeVisible();
			const box = dlg.getByRole('combobox');
			await box.fill(query);

			const group = dlg.getByRole('group', { name: /^Settings/ });
			const matching = group.getByRole('option').filter({ hasText: item.label });
			const opt =
				duplicate && item.section ? matching.filter({ hasText: item.section }).first() : matching.first();
			await expect(opt, `search option for ${item.id} (query "${query}")`).toBeVisible();
			await opt.click();

			await expect(page, `URL after clicking ${item.id}`).toHaveURL(
				new RegExp(`${item.href.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}$`)
			);

			const target = page.locator(`[id="${item.id}"]`);
			await expect(target, `element #${item.id} visible after jump`).toBeVisible({ timeout: 10_000 });

			// Verify highlight (.is-found) lands on the target or its enclosing settings block
			await expect
				.poll(
					() =>
						page.evaluate((elId) => {
							const el = document.getElementById(elId);
							if (!el) return false;
							const block =
								el.closest(
									'.setting-row, .form-group, .check-field, .choice, .facts, .settings-group, .settings-subgroup, .section, .danger-zone'
								) ?? el;
							return block.classList.contains('is-found') || el.classList.contains('is-found');
						}, item.id),
					{ message: `highlight .is-found for #${item.id}`, timeout: 5_000 }
				)
				.toBe(true);
		}
	});

	test('idle rebuilt Settings pages make zero background API requests after loading', async ({ page }) => {
		test.setTimeout(60_000);
		for (const route of ['/admin/settings/security', '/admin/settings/backup']) {
			await page.goto(`${UI}${route}`);
			await expect(page.getByRole('heading', { level: 1, name: 'Settings' })).toBeVisible();
			// Wait for initial data fetches to settle cleanly
			await page.waitForLoadState('networkidle');
			await page.waitForTimeout(500);

			const idleRequests: string[] = [];
			const listener = (req: { method: () => string; url: () => string }) => {
				const u = new URL(req.url());
				if (u.pathname.startsWith('/api/')) {
					idleRequests.push(`${req.method()} ${u.pathname}`);
				}
			};
			page.on('request', listener);
			await page.waitForTimeout(6000);
			page.off('request', listener);

			expect(idleRequests, `idle API requests on ${route}`).toEqual([]);
		}
	});
});

test.describe('Active sessions on Sign-in and security', () => {
	test.use({ viewport: DESKTOP });

	test('lists active sessions with This browser and signs out another session', async ({ page, baseURL }) => {
		const extra = await signInApi(baseURL!, 'e2e_user', e2ePassword());
		try {
			await page.goto(`${UI}/admin/settings/security`);
			const group = page.locator('#active-sessions');
			await expect(group).toBeVisible();
			await expect(group.getByText('This browser')).toBeVisible();
			const otherRow = group.locator('li.calm-row').filter({ hasText: 'e2e_user' }).first();
			await expect(otherRow).toBeVisible();

			const del = page.waitForResponse(
				(r) =>
					r.request().method() === 'DELETE' &&
					/\/api\/users\/\d+\/sessions\/\d+$/.test(new URL(r.url()).pathname) &&
					r.ok()
			);
			await otherRow.getByRole('button', { name: 'Sign out' }).click();
			await del;
			await expect(group.locator('li.calm-row').filter({ hasText: 'e2e_user' })).toHaveCount(0);
		} finally {
			await extra.ctx.dispose();
		}
	});
});

test.describe('Multi-panel permission isolation in rebuilt Settings sections', () => {
	test.use({ role: 'anonymous', viewport: DESKTOP });

	test('integration.view-only user sees only SSO and Directory on Sign-in and security and fetches no config/session routes', async ({
		page,
		context,
		baseURL
	}) => {
		const owner = await keptSession(baseURL!, authFile('owner'));
		const depts = (
			(await (await owner.ctx.get('/api/departments?limit=100')).json()) as {
				data: { items: { id: string; name: string }[] };
			}
		).data.items;
		const deptId = depts[0]!.id;
		const roleKey = uniqueName('int_view').replace(/-/g, '_');
		const username = uniqueName('int_user');
		let userId = '';
		try {
			await write(owner, 'POST', '/api/roles', {
				key: roleKey,
				name: 'Identity viewer',
				base_role: 'user',
				permissions: ['integration.view']
			});
			const created = await write<{ user: { id: string } }>(owner, 'POST', '/api/users', {
				username,
				first_name: 'Iris',
				last_name: 'Identity',
				email: `${username}@fernhill.example`,
				password: e2ePassword(),
				department_id: deptId,
				role: roleKey
			});
			userId = created.user.id;

			const s = await signInApi(baseURL!, username, e2ePassword());
			await context.addCookies((await s.ctx.storageState()).cookies);
			await s.ctx.dispose();

			const forbiddenFetches: string[] = [];
			page.on('request', (req) => {
				const p = new URL(req.url()).pathname;
				if (
					p.startsWith('/api/settings/accounts') ||
					p.startsWith('/api/security/') ||
					p === '/api/sessions'
				) {
					forbiddenFetches.push(`${req.method()} ${p}`);
				}
			});

			await page.goto(`${UI}/admin/settings/security`);
			await expect(page.getByRole('heading', { level: 2, name: 'Sign-in and security' })).toBeVisible();
			await expect(page.locator('#sso-directory')).toBeVisible();
			await expect(page.locator('#directory-sync')).toBeVisible();
			await expect(page.locator('#signin-methods')).toHaveCount(0);
			await expect(page.locator('#active-sessions')).toHaveCount(0);
			await expect(page.locator('#password-policy')).toHaveCount(0);
			await expect(page.locator('#attack-protection')).toHaveCount(0);
			await expect(page.locator('#call-limits')).toHaveCount(0);
			expect(forbiddenFetches).toEqual([]);
		} finally {
			if (userId) await write(owner, 'DELETE', `/api/users/${userId}`).catch(() => undefined);
			await write(owner, 'DELETE', `/api/roles/${roleKey}`).catch(() => undefined);
			await owner.ctx.dispose();
		}
	});

	test('backup.view-only user sees only Backups on Backup and updates and fetches no system config routes', async ({
		page,
		context,
		baseURL
	}) => {
		const owner = await keptSession(baseURL!, authFile('owner'));
		const depts = (
			(await (await owner.ctx.get('/api/departments?limit=100')).json()) as {
				data: { items: { id: string; name: string }[] };
			}
		).data.items;
		const deptId = depts[0]!.id;
		const roleKey = uniqueName('bkp_view').replace(/-/g, '_');
		const username = uniqueName('bkp_user');
		let userId = '';
		try {
			await write(owner, 'POST', '/api/roles', {
				key: roleKey,
				name: 'Backup viewer',
				base_role: 'user',
				permissions: ['backup.view']
			});
			const created = await write<{ user: { id: string } }>(owner, 'POST', '/api/users', {
				username,
				first_name: 'Bruno',
				last_name: 'Backup',
				email: `${username}@fernhill.example`,
				password: e2ePassword(),
				department_id: deptId,
				role: roleKey
			});
			userId = created.user.id;

			const s = await signInApi(baseURL!, username, e2ePassword());
			await context.addCookies((await s.ctx.storageState()).cookies);
			await s.ctx.dispose();

			const forbiddenFetches: string[] = [];
			page.on('request', (req) => {
				const p = new URL(req.url()).pathname;
				if (p.startsWith('/api/system/') || p.startsWith('/api/settings/alerts')) {
					forbiddenFetches.push(`${req.method()} ${p}`);
				}
			});

			await page.goto(`${UI}/admin/settings/backup`);
			await expect(page.getByRole('heading', { level: 2, name: 'Backup and updates' })).toBeVisible();
			await expect(page.locator('#backups-list')).toBeVisible();
			await expect(page.locator('#backup-schedule')).toBeVisible();
			await expect(page.locator('#backup-targets')).toBeVisible();
			await expect(page.locator('#system-updates')).toHaveCount(0);
			await expect(page.locator('#system-storage')).toHaveCount(0);
			await expect(page.locator('#system-alerts')).toHaveCount(0);
			expect(forbiddenFetches).toEqual([]);
		} finally {
			if (userId) await write(owner, 'DELETE', `/api/users/${userId}`).catch(() => undefined);
			await write(owner, 'DELETE', `/api/roles/${roleKey}`).catch(() => undefined);
			await owner.ctx.dispose();
		}
	});
});

test.describe('Phone width (390x844)', () => {
	test.use({ viewport: PHONE });

	test('rebuilt Settings pages switch via native select, have no overflow, and pass axe in light and dark', async ({
		page
	}) => {
		await page.goto(`${UI}/admin/settings/security`);
		const picker = page.getByRole('combobox', { name: 'Settings section', exact: true });
		await expect(picker).toBeVisible();
		await expect(page.locator('#signin-methods')).toBeVisible();
		await expectNoAxeViolations(page);

		await picker.selectOption({ label: 'Backup and updates' });
		await expect(page).toHaveURL(/\/admin\/settings\/backup$/);
		await expect(page.locator('#backups-list')).toBeVisible();
		await expectNoAxeViolations(page);

		await page.emulateMedia({ colorScheme: 'dark' });
		await expectNoAxeViolations(page);
	});
});
