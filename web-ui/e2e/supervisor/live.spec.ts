/**
 * Listen-in and the switchboard against a seeded server whose Asterisk is
 * simulated (E2E_LIVE_URL, E2E_LIVE_SECRETS_DIR; see call-pages/live.spec.ts):
 * the real call engine runs and every seeded device answers after a few
 * seconds. Jonas Weber (201) calls Lukas Meyer (203); Clara Fernhill (the
 * owner, 200) listens in from the live calls, changes the mode and stops
 * in the queue monitor, and sees the call on the switchboard.
 */
import type { BrowserContext } from '@playwright/test';
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { confirm } from '../people/actions.ts';
import { ROLES } from '../roles.ts';
import { signInApi, type ApiSession } from '../stack.ts';
import {
	LIVE,
	LIVE_PASSWORD,
	endAll,
	extensionId,
	liveCalls,
	makeCall,
	open
} from '../call-pages/actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.skip(
	!LIVE || !LIVE_PASSWORD,
	'E2E_LIVE_URL and E2E_LIVE_SECRETS_DIR name no server with a simulated Asterisk'
);
test.describe.configure({ mode: 'serial' });
test.use({ role: 'anonymous', baseURL: LIVE });

let owner: ApiSession;

test.beforeAll(async () => {
	owner = await signInApi(LIVE, ROLES.owner, LIVE_PASSWORD);
	await endAll(owner);
});

test.afterAll(async () => {
	await endAll(owner);
	await owner.ctx.dispose();
});

async function signIn(context: BrowserContext, role: keyof typeof ROLES): Promise<void> {
	const s = await signInApi(LIVE, ROLES[role], LIVE_PASSWORD);
	await context.addCookies((await s.ctx.storageState()).cookies);
	await s.ctx.dispose();
}

/** A call from 201 to 203 that both answer */
async function talkingCall(): Promise<string> {
	const id = await makeCall(owner, '203', await extensionId(owner, '201'));
	await expect
		.poll(async () => (await liveCalls(owner)).find((c) => c.id === id)?.state, { timeout: 30_000 })
		.toBe('talking');
	return id;
}

test('the owner listens in from the live calls, barges in and stops in the queue monitor', async ({
	page,
	context
}) => {
	await signIn(context, 'owner');
	await talkingCall();
	await open(page, '/supervisor/live', /^(Live|Calls)$/);
	const row = page.getByRole('row', { name: /Jonas Weber/ });
	await expect(row).toBeVisible();
	await row.getByRole('button', { name: /^Actions for/ }).click();
	await page.getByRole('menuitem', { name: 'Listen' }).click();
	await expect(page.getByText('Your phone rings. Answer it to listen to Lukas Meyer.').first()).toBeVisible();

	await open(page, '/supervisor/live/queues', /^(Live|Queues)$/);
	const sessions = page.getByRole('table', { name: 'Listening in now' });
	await expect(sessions.getByRole('row', { name: /Clara Fernhill/ })).toBeVisible({ timeout: 30_000 });
	await expectNoAxeViolations(page);
	await sessions
		.getByRole('group', { name: 'Mode for Lukas Meyer' })
		.getByRole('button', { name: 'Barge in' })
		.click();
	await expect(page.getByText('Barge in for Lukas Meyer now.').first()).toBeVisible();
	await expect(
		sessions.getByRole('group', { name: 'Mode for Lukas Meyer' }).getByRole('button', { name: 'Barge in' })
	).toHaveAttribute('aria-pressed', 'true');
	await sessions.getByRole('button', { name: 'Stop…' }).click();
	await confirm(page, 'Stop listening in?', 'Stop');
	await expect(page.getByText('Stopped listening to Lukas Meyer.').first()).toBeVisible();
	await expect(sessions).toHaveCount(0);
	// The call listened to goes on
	expect((await liveCalls(owner)).some((c) => c.state === 'talking')).toBe(true);
	await endAll(owner);
});

test('the switchboard shows who talks to whom and a waiting call to pick', async ({ page, context }) => {
	await signIn(context, 'owner');
	await talkingCall();
	await open(page, '/supervisor/live/switchboard', /^(Live|Switchboard)$/);
	const jonas = page.locator('.sb-ext').filter({ has: page.locator('.sb-name', { hasText: 'Jonas Weber' }) });
	await expect(jonas.getByText(/^Talking to Lukas Meyer for/)).toBeVisible({ timeout: 30_000 });
	await jonas.getByRole('button', { name: 'Pick' }).click();
	await expect(page.getByText(/is picked\. Choose Send to/)).toBeVisible();
	await expect(page.getByRole('button', { name: 'Send to Lea Brandt' })).toBeVisible();
	await page.keyboard.press('Escape');
	await expect(page.getByText(/is picked\. Choose Send to/)).toHaveCount(0);
	await expectNoAxeViolations(page);
	await endAll(owner);
	await expect(jonas.getByText(/^Talking to/)).toHaveCount(0, { timeout: 30_000 });
});

test('the wallboard follows the queue live', async ({ page, context }) => {
	await signIn(context, 'owner');
	await open(page, '/supervisor/wallboard', 'Wallboard');
	await page.getByRole('link', { name: 'Support floor' }).click();
	await expect(page.getByRole('heading', { level: 1, name: 'Support floor' })).toBeVisible();
	await expect(page.getByText('Nobody is waiting')).toBeVisible();
	await expect(page.getByRole('heading', { name: 'Agents' })).toBeVisible();
	await expectNoAxeViolations(page);
});
