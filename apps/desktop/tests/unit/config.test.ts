import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { afterAll, describe, expect, it } from 'vitest';
import { callPageUrl, Config, DEFAULTS, readCallPage, type Sealer } from '../../src/config.ts';

/** A key store that turns text around, so sealed text is not the address */
const sealer = (available = true): Sealer => ({
	isEncryptionAvailable: () => available,
	encryptString: (t) => Buffer.from([...t].reverse().join('') + '#sealed'),
	decryptString: (b) => {
		const s = b.toString();
		if (!s.endsWith('#sealed')) throw new Error('not sealed by this key');
		return [...s.slice(0, -7)].reverse().join('');
	}
});

const made: string[] = [];
const dir = () => {
	const d = fs.mkdtempSync(path.join(os.tmpdir(), 'neopbx-config-'));
	made.push(d);
	return d;
};
afterAll(() => {
	for (const d of made) fs.rmSync(d, { recursive: true, force: true });
});

describe('the settings', () => {
	it('start with the defaults', () => {
		expect(new Config(dir(), sealer()).load()).toEqual(DEFAULTS);
	});

	it('keep the server address sealed by the system’s key store', () => {
		const d = dir();
		const c = new Config(d, sealer());
		c.save({ ...DEFAULTS, server: 'https://pbx.fernhill.example', launchAtLogin: true });
		const file = fs.readFileSync(path.join(d, 'settings.json'), 'utf8');
		expect(file).not.toContain('pbx.fernhill.example');
		expect(JSON.parse(file).sealed).toBe(true);
		expect(c.load()).toMatchObject({ server: 'https://pbx.fernhill.example', launchAtLogin: true });
		if (process.platform !== 'win32')
			expect(fs.statSync(path.join(d, 'settings.json')).mode & 0o777).toBe(0o600);
	});

	it('say plainly when the system has no key store, and ask again when the key changed', () => {
		const d = dir();
		new Config(d, sealer(false)).save({ ...DEFAULTS, server: 'https://pbx.fernhill.example' });
		expect(JSON.parse(fs.readFileSync(path.join(d, 'settings.json'), 'utf8'))).toMatchObject({
			sealed: false,
			server: 'https://pbx.fernhill.example'
		});
		const other = dir();
		new Config(other, sealer()).save({ ...DEFAULTS, server: 'https://pbx.fernhill.example' });
		const broken: Sealer = {
			...sealer(),
			decryptString: () => {
				throw new Error('other key');
			}
		};
		expect(new Config(other, broken).load().server).toBe('');
	});
});

describe('the page for incoming calls', () => {
	it('is a web address that holds {number} once', () => {
		expect(readCallPage('https://crm.fernhill.example/search?phone={number}')).toBe(
			'https://crm.fernhill.example/search?phone={number}'
		);
		expect(readCallPage('  ')).toBe('');
		expect(readCallPage('https://crm.fernhill.example/search')).toBeNull();
		expect(readCallPage('https://crm.fernhill.example/{number}/{number}')).toBeNull();
		expect(readCallPage('http://crm.fernhill.example/?q={number}')).toBeNull();
		expect(readCallPage('javascript:alert({number})')).toBeNull();
		expect(readCallPage('file:///tmp/{number}')).toBeNull();
	});

	it('gets the caller’s number, encoded', () => {
		expect(callPageUrl('https://crm.fernhill.example/search?phone={number}', '+493023125000')).toBe(
			'https://crm.fernhill.example/search?phone=%2B493023125000'
		);
	});
});

describe('the mini window’s place', () => {
	it('is kept across starts, and a broken one is forgotten', () => {
		const d = dir();
		const c = new Config(d, sealer());
		c.save({ ...DEFAULTS, mini: { x: 1200, y: 640 } });
		expect(c.load().mini).toEqual({ x: 1200, y: 640 });
		const file = path.join(d, 'settings.json');
		const raw = JSON.parse(fs.readFileSync(file, 'utf8'));
		fs.writeFileSync(file, JSON.stringify({ ...raw, mini: { x: 'left', y: 3 } }));
		expect(c.load().mini).toBeNull();
	});
});
