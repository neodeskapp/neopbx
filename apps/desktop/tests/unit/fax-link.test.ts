import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { afterEach, describe, expect, it } from 'vitest';
import { PrinterLink, type PrinterEvent } from '../../src/fax/fax-printer-link.ts';

// A stand-in for neopbx-fax-printer: prints its first line, serves the
// app's channel with one event, and ends when its input closes
const FAKE = `
const http = require('node:http');
const srv = http.createServer((req, res) => {
	if (req.headers.authorization !== 'Bearer tok') { res.writeHead(401); return res.end(); }
	if (req.url === '/app/events') {
		res.writeHead(200, { 'Content-Type': 'text/event-stream' });
		res.write('data: {"type":"printouts"}\\n\\n');
		return;
	}
	res.writeHead(200, { 'Content-Type': 'application/json' });
	res.end(req.url === '/app/printer' ? '{"state":"ready","name":"NeoPBX Fax"}' : '[]');
});
srv.listen(0, '127.0.0.1', () => console.log(JSON.stringify({ port: srv.address().port, token: 'tok' })));
process.stdin.on('end', () => process.exit(0));
process.stdin.resume();
`;

let link: PrinterLink | null = null;
afterEach(() => link?.stop());

describe('the link to the printer program', () => {
	it('starts the program, follows its events, and starts again after a stop', async () => {
		const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'fax-link-'));
		const script = path.join(dir, 'fake.cjs');
		fs.writeFileSync(script, FAKE);
		const prog = path.join(dir, 'prog');
		fs.writeFileSync(prog, `#!/bin/sh\nexec "${process.execPath}" "${script}"\n`, { mode: 0o755 });
		const events: PrinterEvent[] = [];
		link = new PrinterLink(prog, path.join(dir, 'state'), [], (e) => events.push(e), () => undefined);
		// Stopped before it ever ran, as the app does while nobody is signed in
		link.stop();
		expect(await link.start()).toBe(true);
		expect((await link.status()).state).toBe('ready');
		await expect.poll(() => events.length, { timeout: 10_000 }).toBeGreaterThan(0);
		expect(events[0]).toEqual({ type: 'printouts' });
		link.stop();
		expect(await link.start()).toBe(true);
		await expect.poll(() => events.length, { timeout: 10_000 }).toBeGreaterThan(1);
	});
});
