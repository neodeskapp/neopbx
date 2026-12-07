import { expect, test, type Page } from '@playwright/test';
import { expectNoAxeViolations } from '../fixtures.ts';
import {
	BROWSER_TONE,
	browserHearsOnly,
	cutSockets,
	deviceState,
	expectCallState,
	logConsole,
	newestCallId,
	phone,
	shot,
	signIn,
	waitIdle,
	type PhoneCall
} from './harness.ts';

/**
 * The web caller app (/phone) in Chromium, driven through its buttons as a
 * person uses it, against NeoPBX's Asterisk and call engine with phones of
 * the phone farm (Ben 202 on b1, Cleo 203 on c1). Ada (201) is the
 * browser. Audio is checked by frequency on both ends, as in calls.spec.ts.
 */

test.beforeEach(async ({ page }) => {
	logConsole(page);
	await waitIdle();
	await signIn(page);
});

test.afterEach(async () => {
	await waitIdle();
});

/** Opens the app and waits until its softphone is registered and Asterisk sees the device. */
async function openApp(page: Page): Promise<void> {
	await page.goto('/phone');
	await expect(page.getByRole('heading', { level: 1, name: 'Phone' })).toBeVisible();
	await expect
		.poll(
			() =>
				page.evaluate(() => {
					const w = window as unknown as { neopbxWebCaller?: { snapshot: { registration: string } } };
					return w.neopbxWebCaller?.snapshot.registration ?? 'none';
				}),
			{ timeout: 30_000, message: 'the app registers' }
		)
		.toBe('registered');
	await expect
		.poll(() => deviceState('web1'), { timeout: 20_000, message: 'the web device is online' })
		.toBe('online');
	await expect(page.getByText('Ready for calls')).toBeVisible();
}

/** Dials a number on the pad and presses Call; the phone answers; both hear each other. */
async function dialFromPad(
	page: Page,
	number: string,
	device: string
): Promise<{ id: string; far: PhoneCall; farTone: number }> {
	const far = phone(device);
	const farTone = await far.tone();
	const pad = page.getByRole('group', { name: 'Dial pad' });
	for (const key of number)
		await pad.getByRole('button', { name: key === '0' ? '0, hold for plus' : key, exact: true }).click();
	await expect(page.getByRole('textbox', { name: 'Number or name' })).toHaveValue(number);
	await page.getByRole('button', { name: 'Call', exact: true }).click();
	const id = await newestCallId(page);
	const incoming = await far.waitCall();
	expect(incoming.from).toBe('201');
	await incoming.do('answer');
	await expectCallState(page, id, 'active');
	await browserHearsOnly(page, id, farTone);
	await incoming.do('hears-only', { hz: BROWSER_TONE });
	return { id, far: incoming, farTone };
}

test('the app calls a phone from the dial pad; mute, hold and End call work from the call screen', async ({
	page
}) => {
	await openApp(page);
	const { id, far, farTone } = await dialFromPad(page, '202', 'b1');
	await expect(page.getByRole('timer', { name: 'Call duration' })).toBeVisible();
	await expectNoAxeViolations(page);

	const mute = page.getByRole('button', { name: 'Mute' });
	await mute.click();
	await expect(mute).toHaveAttribute('aria-pressed', 'true');
	await far.do('hears-silence');
	await mute.click();
	await far.do('hears-only', { hz: BROWSER_TONE });

	const hold = page.getByRole('button', { name: 'Hold' });
	await hold.click();
	await expectCallState(page, id, 'held');
	await far.do('hears-other');
	await hold.click();
	await expectCallState(page, id, 'active');
	await browserHearsOnly(page, id, farTone);

	await page.getByRole('button', { name: 'End call' }).click();
	await far.do('wait-ended');
	await expect(page.getByRole('heading', { level: 1, name: 'Phone' })).toBeVisible();
});

test('an incoming call shows Answer and Decline; Answer takes it, the keypad sends keys', async ({
	page
}) => {
	await openApp(page);
	const ben = phone('b1');
	const benTone = await ben.tone();
	const out = await ben.dial('201');
	await expect(
		page.getByRole('heading', { name: 'Incoming call' }).or(page.getByText('Incoming call'))
	).toBeVisible();
	const answer = page.getByRole('button', { name: 'Answer' });
	await expect(answer).toBeFocused();
	await expect(page.getByRole('button', { name: 'Decline' })).toBeVisible();
	await out.do('wait-ringing');
	await page.keyboard.press('Enter');
	await out.do('wait-answered');
	const id = await newestCallId(page);
	await expectCallState(page, id, 'active');
	await browserHearsOnly(page, id, benTone);
	await out.do('hears-only', { hz: BROWSER_TONE });

	await page.getByRole('button', { name: 'Keypad' }).click();
	const pad = page.getByRole('group', { name: 'Keypad' });
	for (const key of ['1', '5', '#']) await pad.getByRole('button', { name: key, exact: true }).click();
	await out.do('wait-dtmf', { keys: '15#' });
	await out.do('hangup');
	await expectCallState(page, id, 'ended');
});

test('Decline refuses a ringing call', async ({ page }) => {
	await openApp(page);
	const out = await phone('b1').dial('201');
	await out.do('wait-ringing');
	await page.getByRole('button', { name: 'Decline' }).click();
	await out.do('wait-failed');
	await expect(page.getByRole('button', { name: 'Answer' })).toHaveCount(0);
});

test('a call that rings during another one is answered and the first waits on hold', async ({ page }) => {
	await openApp(page);
	const { id: first, far: ben } = await dialFromPad(page, '202', 'b1');
	const cleo = phone('c1');
	const cleoTone = await cleo.tone();
	const out = await cleo.dial('201');
	await expect(page.getByText('Answering puts your current call on hold.')).toBeVisible();
	await out.do('wait-ringing');
	await page.getByRole('button', { name: 'Answer' }).click();
	await out.do('wait-answered');
	const second = await newestCallId(page);
	await expectCallState(page, second, 'active');
	await expectCallState(page, first, 'held');
	await ben.do('hears-other');
	await browserHearsOnly(page, second, cleoTone);

	// Back to the first call: the second waits now
	await page.getByRole('button', { name: 'Switch' }).click();
	await expectCallState(page, first, 'active');
	await expectCallState(page, second, 'held');
	await out.do('hears-other');
	await ben.do('hears-only', { hz: BROWSER_TONE });
	await out.do('hangup');
	await ben.do('hangup');
	await expectCallState(page, first, 'ended');
});

test('Transfer now from the call screen hands the phone to another one', async ({ page }) => {
	await openApp(page);
	const { id, far, farTone } = await dialFromPad(page, '202', 'b1');
	const cleo = phone('c1');
	const cleoTone = await cleo.tone();
	await page.getByRole('button', { name: 'Transfer…' }).click();
	const dialog = page.getByRole('dialog', { name: /^Transfer / });
	await dialog.getByRole('textbox', { name: 'Number or name' }).fill('203');
	await dialog.getByRole('button', { name: 'Transfer now' }).click();
	const toCleo = await cleo.waitCall();
	await toCleo.do('answer');
	await expectCallState(page, id, 'ended');
	await far.do('hears-only', { hz: cleoTone });
	await toCleo.do('hears-only', { hz: farTone });
	await toCleo.do('hangup');
	await far.do('wait-ended');
});

// The REFER with Replaces reaches the engine as a blind transfer (#403)
test.fixme('Ask first calls the target while the first call waits, then Complete the transfer connects them', async ({
	page
}) => {
	await openApp(page);
	const { id, far, farTone } = await dialFromPad(page, '202', 'b1');
	const cleo = phone('c1');
	const cleoTone = await cleo.tone();
	await page.getByRole('button', { name: 'Transfer…' }).click();
	const dialog = page.getByRole('dialog', { name: /^Transfer / });
	await dialog.getByRole('textbox', { name: 'Number or name' }).fill('203');
	await dialog.getByRole('button', { name: 'Ask first' }).click();
	const toCleo = await cleo.waitCall();
	await toCleo.do('answer');
	const consult = await newestCallId(page);
	await expectCallState(page, consult, 'active');
	await expectCallState(page, id, 'held');
	await far.do('hears-other');
	await browserHearsOnly(page, consult, cleoTone);
	await page.getByRole('button', { name: 'Complete the transfer' }).click();
	await far.do('hears-only', { hz: cleoTone });
	await toCleo.do('hears-only', { hz: farTone });
	await expectCallState(page, id, 'ended');
	await toCleo.do('hangup');
	await far.do('wait-ended');
});

test('the call screen shows how good the connection is, and how long a call has been reconnecting', async ({
	page
}) => {
	await openApp(page);
	const { id, far, farTone } = await dialFromPad(page, '202', 'b1');
	const quality = page.getByTestId('call-quality');
	await expect(quality).toHaveAttribute('data-level', 'good', { timeout: 15_000 });
	await expect(quality).toHaveText('Good connection');
	await shot(page, 'phone-call-good');

	// The far end's audio drops in bursts: the connection turns poor
	await far.do('loss-start');
	await expect(quality).toHaveAttribute('data-level', 'poor', { timeout: 15_000 });
	await expect(quality).toHaveText('Poor connection: high packet loss');
	await shot(page, 'phone-call-poor');
	await far.do('loss-stop');
	await expect(quality).toHaveAttribute('data-level', 'good', { timeout: 15_000 });

	expect(await cutSockets(8)).toBe(1);
	const recovering = page.getByTestId('call-recovering');
	await expect(recovering).toHaveText(/^Trying again for 0:0\d$/);
	await expect(page.getByText('Reconnecting', { exact: true }).first()).toBeVisible();
	await expect(quality).toHaveCount(0);
	await expectNoAxeViolations(page);
	await shot(page, 'phone-call-recovering');

	await expect(recovering).toHaveCount(0, { timeout: 20_000 });
	await expectCallState(page, id, 'active');
	await expect(quality).toBeVisible({ timeout: 10_000 });
	await browserHearsOnly(page, id, farTone);
	await far.do('hangup');
	await expectCallState(page, id, 'ended');
});
