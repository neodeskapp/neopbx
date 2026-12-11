/**
 * Print to fax on Linux, like a customer: the app from dist/ in Electron
 * with two phone systems (the seeded server of the test stack and the fake
 * one of fake-pbx.ts), the printer put into a real CUPS, documents printed
 * with lp, the fax window driven like a person, and the faxes checked where
 * they arrive: page by page in the server's PDF of the fax, and in the fake
 * system's copy of what was sent.
 *
 *   node build.ts
 *   NEOPBX_URL=... E2E_SECRETS_DIR=... FAX_E2E=cups xvfb-run -a npx playwright test e2e/fax-printer.spec.ts
 *
 * FAX_E2E_LP and FAX_E2E_LPSTAT replace lp and lpstat (a cupsd in a container
 * on a developer's machine), CUPS_SERVER names cupsd's socket.
 */
import { _electron as electron, expect, test, type ElectronApplication, type Page } from '@playwright/test';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { startFakePbx } from './fake-pbx.ts';
import { barAt, pdfImages, testPdf } from './fax-docs.ts';

const here = path.dirname(fileURLToPath(import.meta.url));
const appDir = path.resolve(here, '..');
const server = process.env.NEOPBX_URL ?? '';
const secrets = process.env.E2E_SECRETS_DIR ?? '';

test.skip(!server || !secrets || process.env.FAX_E2E !== 'cups', 'needs NEOPBX_URL, E2E_SECRETS_DIR and FAX_E2E=cups (a CUPS this account may add printers to)');
test.describe.configure({ mode: 'serial' });

const cmd = (env: string, fallback: string) => (process.env[env] ?? fallback).split(' ');
/** The queue the printer program made: its name and port, from its state in the profile. */
const ours = (): { queue: string; port: number } => {
	try {
		const st = JSON.parse(fs.readFileSync(path.join(profile, 'fax-printer', 'state.json'), 'utf8')) as { queue?: string; port?: number };
		return { queue: st.queue ?? '', port: st.port ?? 0 };
	} catch {
		return { queue: '', port: 0 };
	}
};
/** Prints a file on the paper a person picks in the print dialog (A4 unless said). */
const lp = (file: string, media = 'A4') => {
	const [bin, ...pre] = cmd('FAX_E2E_LP', 'lp');
	return execFileSync(bin!, [...pre, '-d', ours().queue, '-o', `media=${media}`, file], { encoding: 'utf8' });
};
/** The line of lpstat -v of the account's queue, "" while it is not there with its address. */
const ourLine = () => {
	const { queue, port } = ours();
	return (queue && lpstat().split('\n').find((l) => l.startsWith(`device for ${queue}:`) && l.includes(`127.0.0.1:${port}/`))) || '';
};
const lpstat = () => {
	const [bin, ...pre] = cmd('FAX_E2E_LPSTAT', 'lpstat');
	try {
		return execFileSync(bin!, [...pre, '-v'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
	} catch {
		return '';
	}
};

/** The height in millimetres between the first and the last row with a long black run (the frame's top and bottom). */
function frameHeightMm(p: { bars: number[]; yres: number }): number {
	const long = p.bars.map((b, i) => (b > 100 ? i : -1)).filter((i) => i >= 0);
	if (!long.length) return 0;
	return ((long[long.length - 1]! - long[0]!) * 4 * 25.4) / p.yres;
}

let app: ElectronApplication;
let profile: string;
let docs: string;
let phone: Page;
let fake: Awaited<ReturnType<typeof startFakePbx>>;
const STACK_ID = 'sys-stack';
const FAKE_ID = 'sys-fake';

test.beforeAll(async () => {
	expect(fs.existsSync(path.join(appDir, 'dist/main.cjs')), 'run node build.ts first').toBe(true);
	fake = await startFakePbx();
	// Signed out of both systems at first, as on a first start: the app stops the printer, then starts it on Ben's sign-in
	fake.state.signedIn = false;
	profile = fs.mkdtempSync(path.join(os.tmpdir(), 'neopbx-fax-'));
	// The documents go where cupsd reads them (a shared folder when cupsd runs in a container)
	docs = process.env.FAX_E2E_DOCS ?? fs.mkdtempSync(path.join(os.tmpdir(), 'neopbx-fax-docs-'));
	fs.chmodSync(docs, 0o755);
	fs.writeFileSync(path.join(docs, 'letter-2.pdf'), testPdf(2));
	fs.writeFileSync(path.join(docs, 'note-1.pdf'), testPdf(1));
	fs.writeFileSync(path.join(docs, 'landscape-1.pdf'), testPdf(1, { landscape: true }));
	fs.writeFileSync(path.join(docs, 'us-letter-1.pdf'), testPdf(1, { letter: true }));
	for (const f of fs.readdirSync(docs)) fs.chmodSync(path.join(docs, f), 0o644);
	fs.writeFileSync(
		path.join(profile, 'settings.json'),
		JSON.stringify({
			version: 2,
			sealed: false,
			systems: [
				{ id: STACK_ID, name: 'Fernhill IT', origin: new URL(server).origin, partition: `persist:neopbx-system-${STACK_ID}` },
				{ id: FAKE_ID, name: 'Branch office', origin: fake.url, partition: `persist:neopbx-system-${FAKE_ID}` }
			],
			activeSystemId: STACK_ID,
			defaultLinkSystemId: '',
			launchAtLogin: false,
			protocols: false,
			confirmLinks: true,
			hotkeys: { dial: '', answer: '', hangup: '' },
			callPage: '',
			callPageTrigger: 'ringing',
			windowBounds: {}
		})
	);
	const env: Record<string, string> = {};
	for (const [k, v] of Object.entries(process.env)) if (v !== undefined && k !== 'ELECTRON_RUN_AS_NODE') env[k] = v;
	env.LANG = 'en_US.UTF-8';
	env.LANGUAGE = 'en';
	app = await electron.launch({ args: [appDir, `--profile=${profile}`, '--manage-printer', '--lang=en-US'], env });
	// Notifications are kept to be read; the system's own stay quiet
	await app.evaluate(({ Notification }) => {
		const g = globalThis as unknown as { notes: { title: string; body: string }[] };
		g.notes = [];
		// A virtual display has no notification service: these are read, not shown
		Notification.isSupported = () => true;
		Notification.prototype.show = function (this: Electron.Notification) {
			g.notes.push({ title: this.title, body: this.body });
		};
	});
	// Both systems open a window: Ben signs in to the stack's
	const origin = new URL(server).origin;
	await expect.poll(() => app.windows().some((w) => w.url().startsWith(origin)), { timeout: 60_000 }).toBe(true);
	phone = app.windows().find((w) => w.url().startsWith(origin))!;
	await phone.waitForURL(/\/login/);
	await phone.getByLabel('Username').fill('e2e_user');
	await phone.getByLabel('Password', { exact: false }).first().fill(fs.readFileSync(path.join(secrets, 'e2e_password'), 'utf8').trim());
	await phone.getByRole('button', { name: 'Sign in', exact: true }).click();
	await phone.waitForURL(/\/phone/);
});

test.afterAll(async () => {
	await app?.close();
	fake?.server.close();
	if (profile) fs.rmSync(profile, { recursive: true, force: true });
});

const notes = () => app.evaluate(() => (globalThis as unknown as { notes: { title: string; body: string }[] }).notes);

/** Waits for the window to go after a send (it closes when nothing else waits). */
const gone = () => expect.poll(() => app.windows().some((x) => !x.isClosed() && x.url().endsWith('/fax.html')), { timeout: 60_000 }).toBe(false);

async function faxWindow(): Promise<Page> {
	const find = () => app.windows().filter((w) => !w.isClosed() && w.url().endsWith('/fax.html')).pop();
	await expect.poll(() => !!find(), { timeout: 60_000 }).toBe(true);
	const w = find()!;
	await expect(w.getByRole('heading', { level: 1, name: 'Send as fax' })).toBeVisible();
	return w;
}

test('the printer goes into CUPS once Ben is signed in, its secret hidden', async () => {
	await expect.poll(ourLine, { timeout: 60_000 }).not.toBe('');
	const line = ourLine();
	expect(line).toMatch(/^device for NeoPBX_Fax[A-Za-z0-9_]*: ipp:\/\/127\.0\.0\.1:\d+\/ipp\/print$/);
	expect(line).not.toContain('fax:');
});

test('a document printed with lp opens the window with its pages', async () => {
	fake.state.signedIn = true;
	lp(path.join(docs, 'letter-2.pdf'));
	const w = await faxWindow();
	await expect(w.locator('.fax-pages img')).toHaveCount(2);
	await expect(w.getByText(/2 pages/)).toBeVisible();
	await expect(w.getByLabel('Phone system')).toHaveValue(STACK_ID);
});

test('a page opens large enough to read, page by page, and closing it keeps the fax', async () => {
	const w = await faxWindow();
	// Drawn at the fax's own resolution, shown wider than a column of thumbnails
	const first = w.locator('.fax-pages img').first();
	await expect.poll(() => first.evaluate((img: HTMLImageElement) => img.naturalWidth)).toBe(1728);
	expect((await first.boundingBox())!.width).toBeGreaterThan(450);
	await w.getByRole('button', { name: 'Page 1 of 2' }).click();
	const viewer = w.getByRole('dialog', { name: 'Page 1 of 2' });
	await expect(viewer).toBeVisible();
	const big = w.locator('#viewer-img');
	const width = await w.evaluate(() => window.innerWidth);
	expect((await big.boundingBox())!.width).toBeGreaterThan(width * 0.8);
	if (process.env.FAX_SHOTS_DIR) {
		for (const colorScheme of ['light', 'dark'] as const) {
			await w.emulateMedia({ colorScheme });
			await w.screenshot({ path: path.join(process.env.FAX_SHOTS_DIR, `viewer-${colorScheme}.png`) });
		}
		await w.emulateMedia({ colorScheme: null });
	}
	await w.keyboard.press('ArrowRight');
	await expect(w.getByRole('dialog', { name: 'Page 2 of 2' })).toBeVisible();
	await expect(w.getByRole('button', { name: 'Next page' })).toBeDisabled();
	await w.getByRole('button', { name: 'Whole page' }).click();
	const box = (await big.boundingBox())!;
	expect(box.y + box.height).toBeLessThanOrEqual(await w.evaluate(() => window.innerHeight));
	await w.keyboard.press('Escape');
	await expect(w.locator('#viewer')).toBeHidden();
	if (process.env.FAX_SHOTS_DIR) {
		for (const colorScheme of ['light', 'dark'] as const) {
			await w.emulateMedia({ colorScheme });
			await w.screenshot({ path: path.join(process.env.FAX_SHOTS_DIR, `window-${colorScheme}.png`) });
		}
		await w.emulateMedia({ colorScheme: null });
	}
	await expect(w.getByRole('heading', { level: 1, name: 'Send as fax' })).toBeVisible();
	await expect(w.locator('.fax-pages img')).toHaveCount(2);
});

test('the number is checked as the server checks it', async () => {
	const w = await faxWindow();
	await w.getByLabel('Fax number').fill('fax the hotel');
	await w.getByRole('button', { name: 'Send fax' }).click();
	await expect(w.getByText('A fax number has digits, and a + only at the start.')).toBeVisible();
	await w.getByLabel('Fax number').fill('');
	await w.getByRole('button', { name: 'Send fax' }).click();
	await expect(w.getByText('Enter a fax number.')).toBeVisible();
});

test('a second printout waits behind the first and joins it when asked', async () => {
	const w = await faxWindow();
	lp(path.join(docs, 'note-1.pdf'));
	await expect(w.getByText('Another printout is waiting.')).toBeVisible({ timeout: 60_000 });
	await w.getByRole('button', { name: 'Add its pages to this fax' }).click();
	await expect(w.locator('.fax-pages img')).toHaveCount(3);
	await expect(w.getByText('Another printout is waiting.')).toBeHidden();
});

test('the fax goes to the phone system with every page as printed', async () => {
	const w = await faxWindow();
	await w.getByLabel('Fax number').fill('+49 30 23125 941');
	await w.getByLabel('Note on a cover page').fill('Please sign and send back.');
	await w.getByRole('button', { name: 'Send fax' }).click();
	await gone();
	await expect.poll(notes).toContainEqual({ title: 'Fax to +493023125941', body: 'Waiting to be sent.' });
	// The server keeps the fax as it will send it: the cover page, then the printed pages
	const sent = await phone.evaluate(async () => {
		const list = (await (await fetch('/api/faxes?direction=out&limit=1')).json()) as { data: { items: { id: string; pages: number; remote_number: string; cover: boolean }[] } };
		const f = list.data.items[0]!;
		const pdf = new Uint8Array(await (await fetch(`/api/faxes/${f.id}/document`)).arrayBuffer());
		let bin = '';
		for (const b of pdf) bin += String.fromCharCode(b);
		return { ...f, pdf: btoa(bin) };
	});
	expect(sent.remote_number).toBe('+493023125941');
	expect(sent.cover).toBe(true);
	expect(sent.pages).toBe(4);
	const pages = pdfImages(Buffer.from(sent.pdf, 'base64'));
	expect(pages).toHaveLength(4);
	expect(pages.map((p) => p.width)).toEqual([1728, 1728, 1728, 1728]);
	// Pages 2 to 4: the two pages of the letter, then the note's page
	const bars = pages.slice(1).map((p) => barAt(p, 37, 47));
	[30, 60, 30].forEach((want, i) => expect(Math.abs(bars[i]! - want), `page ${i + 2}: ${bars[i]} mm`).toBeLessThanOrEqual(3));
	// The frame 15 mm inside the edges came through on every side
	for (const p of pages.slice(1)) {
		expect(barAt(p, 14, 18)).toBeGreaterThan(160);
		expect(barAt(p, 278, 283)).toBeGreaterThan(160);
	}
});

test('a landscape page and a US Letter page arrive whole, upright and within the fax line', async () => {
	lp(path.join(docs, 'landscape-1.pdf'));
	let w = await faxWindow();
	await w.getByLabel('Phone system').selectOption(FAKE_ID);
	await expect(w.getByLabel('Phone system')).toHaveValue(FAKE_ID);
	await w.getByLabel('Fax number').fill('+49 30 23125 942');
	await w.getByRole('button', { name: 'Send fax' }).click();
	await expect.poll(() => fake.faxes.length, { timeout: 60_000 }).toBe(1);
	await gone();
	const land = fake.faxes[0]!.pages[0]!;
	expect(land.width).toBe(1728);
	// Upright: the frame runs most of the fax page's height; a page left on its side would be shrunk to the width (about 150 mm)
	expect(frameHeightMm(land)).toBeGreaterThan(170);
	expect(Math.max(...land.bars)).toBeGreaterThan(170);

	lp(path.join(docs, 'us-letter-1.pdf'), 'Letter');
	w = await faxWindow();
	await w.getByLabel('Phone system').selectOption(FAKE_ID);
	await w.getByLabel('Fax number').fill('+49 30 23125 943');
	await w.getByRole('button', { name: 'Send fax' }).click();
	await expect.poll(() => fake.faxes.length, { timeout: 60_000 }).toBe(2);
	await gone();
	const letter = fake.faxes[1]!.pages[0]!;
	expect(letter.width).toBe(1728);
	// The whole frame came through: 30 mm less than Letter's 11 inches high, and nearly the fax line's width
	expect(Math.abs(frameHeightMm(letter) - (279.4 - 30))).toBeLessThanOrEqual(6);
	expect(Math.max(...letter.bars)).toBeGreaterThan(180);
});

test('a phone system the person is signed out of asks to sign in and keeps the pages', async () => {
	fake.state.signedIn = false;
	lp(path.join(docs, 'note-1.pdf'));
	const w = await faxWindow();
	await w.getByLabel('Phone system').selectOption(FAKE_ID);
	await expect(w.getByText('Sign in to Branch office to send this fax. The pages stay here.')).toBeVisible();
	await expect(w.getByRole('button', { name: 'Send fax' })).toBeDisabled();
	await w.getByRole('button', { name: 'Sign in' }).click();
	const branch = app.windows().find((x) => x.url().startsWith(fake.url))!;
	await expect(branch.getByRole('heading', { name: 'Sign in' })).toBeVisible();
	// Signed in again: the same printout goes
	fake.state.signedIn = true;
	await w.getByLabel('Phone system').selectOption(STACK_ID);
	await w.getByLabel('Phone system').selectOption(FAKE_ID);
	await expect(w.getByRole('button', { name: 'Send fax' })).toBeEnabled();
	await w.getByLabel('Fax number').fill('+49 30 23125 944');
	await w.getByRole('button', { name: 'Send fax' }).click();
	await expect.poll(() => fake.faxes.length, { timeout: 60_000 }).toBe(3);
	expect(fake.faxes[2]!.pages).toHaveLength(1);
	await expect.poll(notes).toContainEqual({ title: 'Fax to +493023125944', body: 'Sent, 1 page.' });
});

test('signing out of every phone system takes the printer out of CUPS', async () => {
	fake.state.signedIn = false;
	await phone.evaluate(async () => {
		const st = (await (await fetch('/api/auth/state')).json()) as { data: { csrf_token: string } };
		await fetch('/api/auth/logout', { method: 'POST', headers: { 'X-CSRF-Token': st.data.csrf_token } });
	});
	const { queue } = ours();
	await phone.reload();
	await expect.poll(() => lpstat().includes(`device for ${queue}:`), { timeout: 60_000 }).toBe(false);
});
