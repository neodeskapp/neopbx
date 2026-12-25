// A picture of Admin Home, signed in as the owner. Reads {url, password, out}
// as JSON on stdin, so the password is on no command line.
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
const { chromium } = createRequire(process.env.PROOF_NODE + '/')('playwright-core');
const { url, password, out } = JSON.parse(fs.readFileSync(0, 'utf8'));
const browser = await chromium.launch({ channel: 'chrome' });
const ctx = await browser.newContext({ ignoreHTTPSErrors: true, viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
const api = ctx.request;
const state = await (await api.get(url + '/api/auth/state')).json();
const r = await api.post(url + '/api/auth/login', { data: { username: 'owner', password }, headers: { 'X-CSRF-Token': state.data.csrf_token } });
if (!r.ok()) throw new Error('sign-in answered ' + r.status());
const page = await ctx.newPage();
await page.goto(url + '/admin');
await page.waitForLoadState('networkidle', { timeout: 15000 }).catch(() => {});
await page.evaluate(() => document.fonts.ready);
await page.waitForTimeout(800);
fs.mkdirSync(path.dirname(out), { recursive: true });
await page.screenshot({ path: out });
await browser.close();
