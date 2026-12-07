/**
 * Screenshots of console pages from a running server, for pull requests
 * and docs: each page at each width, in light and dark, in one language.
 * docs/test-stack.md says how to start a seeded server for it.
 *
 *   node scripts/shots.ts --url http://127.0.0.1:<port> --out /tmp/shots \
 *     --pages /login,/setup [--role owner] [--secrets <dir>] [--lang de] \
 *     [--widths 390,768,1440] [--themes light,dark] [--full] [--local key=value]
 *
 * --role signs that e2e account in through the API first (the password
 * from --secrets, the test stack's secrets folder); without it the pages
 * are seen signed out. --local puts a value into the pages' local storage
 * before they load, such as the web caller's client id, so every shot is
 * the same browser (one device, docs/own-devices.md). Files are named
 * <page>-<width>-<theme>[-<lang>].png.
 * The pages show the seeded sample company, never real data.
 */
import { chromium, request } from '@playwright/test';
import fs from 'node:fs';
import path from 'node:path';
import { parseArgs } from 'node:util';
import { ROLES, type Role } from '../e2e/roles.ts';

const { values } = parseArgs({
	options: {
		url: { type: 'string' },
		out: { type: 'string' },
		pages: { type: 'string' },
		role: { type: 'string' },
		secrets: { type: 'string', default: process.env.E2E_SECRETS_DIR ?? '' },
		lang: { type: 'string', default: '' },
		widths: { type: 'string', default: '390,768,1440' },
		themes: { type: 'string', default: 'light,dark' },
		full: { type: 'boolean', default: false },
		local: { type: 'string', multiple: true, default: [] }
	}
});

const { url, out, pages, secrets = '', lang = '', widths = '', themes = '' } = values;
if (!url || !out || !pages) {
	console.error('usage: node scripts/shots.ts --url <server> --out <dir> --pages /a,/b [--role owner]');
	process.exit(2);
}
const base = url.replace(/\/$/, '');
fs.mkdirSync(out, { recursive: true });

/** The cookies of a signed-in e2e account, or none */
async function cookiesOf(role: string | undefined) {
	if (!role) return [];
	const username = ROLES[role as Role];
	if (!username) throw new Error(`unknown role ${role}`);
	const password = fs.readFileSync(path.join(secrets, 'e2e_password'), 'utf8').trim();
	const ctx = await request.newContext({ baseURL: base, extraHTTPHeaders: { Accept: 'application/json' } });
	const state = (await (await ctx.get('/api/auth/state')).json()) as { data: { csrf_token: string } };
	const r = await ctx.post('/api/auth/login', {
		data: { username, password },
		headers: { 'X-CSRF-Token': state.data.csrf_token }
	});
	if (!r.ok()) throw new Error(`${username} did not sign in: ${r.status()}`);
	const { cookies } = await ctx.storageState();
	await ctx.dispose();
	return cookies;
}

const cookies = await cookiesOf(values.role);
const browser = await chromium.launch();
for (const theme of themes.split(',')) {
	for (const width of widths.split(',').map(Number)) {
		const ctx = await browser.newContext({
			viewport: { width, height: width < 600 ? 844 : 900 },
			colorScheme: theme === 'dark' ? 'dark' : 'light',
			reducedMotion: 'reduce'
		});
		await ctx.addCookies(cookies);
		for (const kv of values.local ?? []) {
			const at = kv.indexOf('=');
			const pair = { key: kv.slice(0, at), value: kv.slice(at + 1) };
			await ctx.addInitScript((p) => window.localStorage.setItem(p.key, p.value), pair);
		}
		if (lang) await ctx.addCookies([{ name: 'neopbx_lang', value: lang, url: base }]);
		const page = await ctx.newPage();
		for (const p of pages.split(',')) {
			await page.goto(base + p);
			await page.waitForLoadState('networkidle');
			// The fonts and the first focus ring settle
			await page.evaluate(() => document.fonts.ready);
			await page.waitForTimeout(300);
			const name = (p.replace(/[^a-z0-9]+/gi, '-').replace(/^-|-$/g, '') || 'start') + `-${width}-${theme}`;
			const file = path.join(out, `${name}${lang ? '-' + lang : ''}.png`);
			await page.screenshot({ path: file, fullPage: values.full });
			process.stdout.write(file + '\n');
		}
		await ctx.close();
	}
}
await browser.close();
