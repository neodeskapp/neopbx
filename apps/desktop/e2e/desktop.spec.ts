/**
 * The desktop app in Electron against a seeded server (docs/test-stack.md):
 * the first start checks the address, the web caller opens and signs Ben
 * Schulz in, a tel: link confirms and reaches the dial field through the
 * bridge, the incoming call window answers through the bridge, other sites
 * open in the browser, microphone and camera are granted while other
 * permissions are denied, and a ringing call opens the page set for incoming
 * calls.
 *
 *   node build.ts
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> xvfb-run -a npx playwright test e2e/desktop.spec.ts
 */
import { _electron as electron, expect, test, type ElectronApplication, type Page } from '@playwright/test';
import fs from 'node:fs';
import http from 'node:http';
import type { AddressInfo } from 'node:net';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const appDir = path.resolve(here, '..');
const server = process.env.NEOPBX_URL ?? '';
const secrets = process.env.E2E_SECRETS_DIR ?? '';

test.skip(!server || !secrets, 'needs NEOPBX_URL and E2E_SECRETS_DIR (the main instance of the test stack)');
test.describe.configure({ mode: 'serial' });

const CRM = 'https://crm.fernhill.example/search?phone={number}';

let app: ElectronApplication;
let profile: string;
let phone: Page;
let other: http.Server;
let otherURL: string;

test.beforeAll(async () => {
	expect(fs.existsSync(path.join(appDir, 'dist/main.cjs')), 'run node build.ts first').toBe(true);
	// A server that answers like something else entirely
	other = http.createServer((_req, res) => {
		res.writeHead(200, { 'Content-Type': 'application/json' });
		res.end('{"success":true,"data":{"status":"ok"}}');
	});
	await new Promise<void>((r) => other.listen(0, '127.0.0.1', r));
	otherURL = `http://127.0.0.1:${(other.address() as AddressInfo).port}`;
	// A v1 profile with a page for incoming calls set and no shortcut, migrated on load
	profile = fs.mkdtempSync(path.join(os.tmpdir(), 'neopbx-desktop-'));
	fs.writeFileSync(
		path.join(profile, 'settings.json'),
		JSON.stringify({
			version: 1,
			server: '',
			sealed: false,
			launchAtLogin: false,
			protocols: true,
			hotkey: '',
			callPage: CRM
		})
	);
	const cleanEnv: Record<string, string> = {};
	for (const [k, v] of Object.entries(process.env)) {
		if (v !== undefined && k !== 'ELECTRON_RUN_AS_NODE') cleanEnv[k] = v;
	}
	cleanEnv.LANG = 'en_US.UTF-8';
	cleanEnv.LANGUAGE = 'en';
	app = await electron.launch({
		args: [appDir, `--profile=${profile}`, '--use-fake-device-for-media-stream', '--lang=en-US'],
		env: cleanEnv
	});
	// Links to other sites go to the default browser: record them instead
	await app.evaluate(({ shell }) => {
		const g = globalThis as unknown as { opened: string[] };
		g.opened = [];
		shell.openExternal = async (url: string) => {
			g.opened.push(url);
		};
	});
});

test.afterAll(async () => {
	await app?.close();
	other?.close();
	if (profile) fs.rmSync(profile, { recursive: true, force: true });
});

const password = () => fs.readFileSync(path.join(secrets, 'e2e_password'), 'utf8').trim();
const opened = () => app.evaluate(() => (globalThis as unknown as { opened: string[] }).opened);

test('the first start checks the address and opens the server’s web caller', async () => {
	const setup = await app.firstWindow();
	await expect(setup.getByRole('heading', { level: 1, name: 'Connect to your phone system' })).toBeVisible();
	const field = setup.getByLabel('Server address');
	await field.fill('http://pbx.fernhill.example');
	await setup.getByRole('button', { name: 'Connect' }).click();
	await expect(setup.getByText(/starts with https/)).toBeVisible();
	await expect(field).toHaveAttribute('aria-invalid', 'true');

	await field.fill(otherURL);
	await setup.getByRole('button', { name: 'Connect' }).click();
	await expect(setup.getByText('This address is no NeoPBX server.')).toBeVisible();

	await field.fill(server);
	const next = app.waitForEvent('window');
	await setup.getByRole('button', { name: 'Connect' }).click();
	phone = await next;
	await phone.waitForURL(/\/login/);
	await phone.getByLabel('Username').fill('e2e_user');
	await phone.getByLabel('Password', { exact: false }).first().fill(password());
	await phone.getByRole('button', { name: 'Sign in', exact: true }).click();
	await phone.waitForURL(/\/phone/);
	await expect(phone.getByRole('heading', { level: 1, name: 'Phone' })).toBeVisible();
	expect(
		await phone.evaluate(
			() => (window as unknown as { neopbxDesktop?: { version: number } }).neopbxDesktop?.version
		)
	).toBe(1);
});

test('a tel: link puts its number into the dial field', async () => {
	const confirmPromise = app.waitForEvent('window');
	await app.evaluate(({ app: a }) => {
		a.emit('open-url', { preventDefault() {} }, 'tel:+49-30-23125000');
	});
	const confirmWin = await confirmPromise;
	await expect(confirmWin.getByRole('heading', { level: 1, name: 'Call from phone link' })).toBeVisible();
	await confirmWin.getByRole('button', { name: 'Put in dial pad' }).click();
	await expect(phone.locator('#dial-number')).toHaveValue('+493023125000');
});

test('other sites open in the browser, never in the app', async () => {
	expect(await phone.evaluate(() => window.open('https://example.com/elsewhere'))).toBeNull();
	await phone.evaluate(() => {
		location.href = 'https://example.com/away';
	});
	await expect.poll(opened).toEqual(['https://example.com/elsewhere', 'https://example.com/away']);
	expect(new URL(phone.url()).origin).toBe(server);
});

test('the server gets the microphone and camera while other permissions are denied', async () => {
	const audio = await phone.evaluate(async () => {
		const s = await navigator.mediaDevices.getUserMedia({ audio: true });
		s.getTracks().forEach((t) => t.stop());
		return s.getAudioTracks().length;
	});
	expect(audio).toBe(1);
	const video = await phone.evaluate(async () => {
		const s = await navigator.mediaDevices.getUserMedia({ video: true });
		s.getTracks().forEach((t) => t.stop());
		return s.getVideoTracks().length;
	});
	expect(video).toBe(1);
	const geo = await phone.evaluate(async () => {
		const st = await navigator.permissions.query({ name: 'geolocation' });
		return st.state;
	});
	expect(geo).toBe('denied');
});

test('the incoming call window answers through the bridge', async () => {
	// On the console's start page the web caller does not report its own state
	await phone.goto(`${server}/`);
	await phone.evaluate(() => {
		const w = window as unknown as {
			actions: unknown[];
			neopbxDesktop: { onCallAction(l: (a: unknown) => void): void; reportState(s: unknown): void };
		};
		w.actions = [];
		w.neopbxDesktop.onCallAction((a) => w.actions.push(a));
	});
	await app.evaluate(({ BrowserWindow }) => {
		for (const w of BrowserWindow.getAllWindows()) if (w.webContents.getURL().startsWith('http')) w.hide();
	});
	const shown = app.waitForEvent('window');
	await phone.evaluate(() =>
		(window as unknown as { neopbxDesktop: { reportState(s: unknown): void } }).neopbxDesktop.reportState({
			registration: 'registered',
			in_call: false,
			ringing: [{ call_id: 'c1', number: '+493023125000', name: 'Lena Vogt' }]
		})
	);
	const incoming = await shown;
	await expect(incoming.getByText('Lena Vogt')).toBeVisible();
	// The page for incoming calls opens in the browser with the caller's number, once
	await expect.poll(opened).toContain('https://crm.fernhill.example/search?phone=%2B493023125000');
	await expect(incoming.getByText('+493023125000')).toBeVisible();
	await incoming.getByRole('button', { name: 'Answer' }).click();
	await expect
		.poll(() => phone.evaluate(() => (window as unknown as { actions: unknown[] }).actions))
		.toEqual([{ action: 'answer', call_id: 'c1' }]);
	expect(
		await app.evaluate(({ BrowserWindow }) =>
			BrowserWindow.getAllWindows().some((w) => w.webContents.getURL().startsWith('http') && w.isVisible())
		)
	).toBe(true);
	// A state of the wrong shape changes nothing
	await phone.evaluate(() =>
		(window as unknown as { neopbxDesktop: { reportState(s: unknown): void } }).neopbxDesktop.reportState({
			registration: 'registered',
			in_call: false,
			ringing: [{ call_id: 'c 2 <script>', number: '1', name: 'x' }]
		})
	);
	await expect(incoming.getByText('Lena Vogt')).toBeVisible();
});
