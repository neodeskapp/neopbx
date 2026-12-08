/**
 * The live board's people against the fixture server (NEOPBX_FIXTURES=1):
 * they load once and follow the events, and since no event says that
 * someone was added, renamed, moved or removed, a reload of the board
 * loads them again once they are a minute old.
 */
import type { WebSocketRoute } from '@playwright/test';
import { test, expect } from '../fixtures.ts';
import { open } from '../people/actions.ts';

test.skip(process.env.NEOPBX_FIXTURES !== '1', 'the sample data is the fixture server’s');

test('a reload of the board loads its people again once they are a minute old (#850)', async ({ page }) => {
	await page.clock.install();
	let socket: WebSocketRoute | undefined;
	await page.routeWebSocket(/\/ws\/console-events/, (ws) => {
		socket = ws;
	});
	let boards = 0;
	let people = 0;
	page.on('request', (r) => {
		const path = new URL(r.url()).pathname;
		if (path === '/api/supervisor/live') boards++;
		if (path === '/api/supervisor/live/people') people++;
	});
	await open(page, '/supervisor/live', 'Live');
	await expect.poll(() => people).toBe(1);
	await expect.poll(() => socket).toBeTruthy();
	const callEnds = () => socket!.send(JSON.stringify({ type: 'call.ended', call: { id: 'gone' } }));

	// A reload soon after keeps the people
	const first = boards;
	callEnds();
	await page.clock.runFor(1_000);
	await expect.poll(() => boards).toBe(first + 1);
	expect(people).toBe(1);

	// A minute later the reload brings them again
	await page.clock.fastForward(61_000);
	callEnds();
	await page.clock.runFor(1_000);
	await expect.poll(() => boards).toBe(first + 2);
	await expect.poll(() => people).toBe(2);
});
