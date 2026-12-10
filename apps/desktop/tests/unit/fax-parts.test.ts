import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { describe, expect, it } from 'vitest';
import { FaxApiError, FaxClient } from '../../src/fax/fax-client.ts';
import { checkFaxNumber, normalDial, numberFromPaste } from '../../src/fax/fax-numbers.ts';
import type { FaxPage } from '../../src/fax/fax-page.ts';
import { FaxQueue, MAX_WAITING_PAGES, type Printout } from '../../src/fax/fax-queue.ts';
import { FaxStore } from '../../src/fax/fax-store.ts';
import { queueName } from '../../src/fax/cups.ts';
import {
	cupsAdminGroup,
	cupsDeviceUri,
	printerSddl,
	windowsAddScript,
	windowsPrinterUrl,
	type PrinterRegistration
} from '../../src/fax/printer-setup.ts';
import { policyPath, readPolicy } from '../../src/managed-policy.ts';

const SECRET = 'abcdefghijklmnopqrstuvwxyz0123456789ABCDEF';

describe('fax numbers', () => {
	it('are read the way the server reads them before it dials', () => {
		expect(normalDial(' +49 (30) 23125-417 ')).toBe('+493023125417');
		expect(normalDial('030/23125.417')).toBe('03023125417');
		expect(normalDial('*31#0302')).toBe('*31#0302');
		expect(normalDial('49+30')).toBe('');
		expect(normalDial('030 2312 5x')).toBe('');
		expect(checkFaxNumber('')).toEqual({ ok: false, reason: 'empty' });
		expect(checkFaxNumber('call me')).toEqual({ ok: false, reason: 'characters' });
		expect(checkFaxNumber('1')).toEqual({ ok: false, reason: 'length' });
		expect(checkFaxNumber('1'.repeat(33))).toEqual({ ok: false, reason: 'length' });
		expect(checkFaxNumber('+49 30 23125 417')).toEqual({ ok: true, number: '+493023125417' });
	});

	it('come out of pasted text', () => {
		expect(numberFromPaste('tel:+493023125417')).toBe('+493023125417');
		expect(numberFromPaste('fax:%2B49%2030%2023125%20417')).toBe('+49 30 23125 417');
		expect(numberFromPaste('Fax: +49 30 23125-417 (office)')).toBe('+49 30 23125-417');
		expect(normalDial(numberFromPaste('Fernhill IT\nFax 030 23125 418'))).toBe('03023125418');
	});
});

const page = (): FaxPage => ({ width: 1728, height: 10, mh: new Uint8Array(1), preview: Buffer.alloc(1) });
const printout = (id: string, pages: number): Printout => ({ id, name: id, pages: Array.from({ length: pages }, page), receivedAt: 0 });

describe('the printouts waiting to go out', () => {
	it('show the first at once and let the next wait behind it', () => {
		const q = new FaxQueue();
		expect(q.add(printout('a', 2))).toBe('shown');
		expect(q.add(printout('b', 3))).toBe('waiting');
		expect(q.current?.id).toBe('a');
		expect(q.finishCurrent('a')?.id).toBe('b');
		expect(q.finishCurrent('b')).toBeNull();
	});

	it('join the next printout to the fax on screen when asked, within the pages a fax may have', () => {
		const q = new FaxQueue();
		q.add(printout('a', 2));
		q.add(printout('b', 3));
		q.add(printout('c', 1));
		expect(q.joinNext(4)).toBe('too_many_pages');
		expect(q.joinNext(50)).toBe('joined');
		expect(q.current?.pages).toHaveLength(5);
		expect(q.waiting.map((p) => p.id)).toEqual(['c']);
	});

	it('refuse a printout when too many pages wait', () => {
		const q = new FaxQueue();
		q.add(printout('a', MAX_WAITING_PAGES - 1));
		expect(q.add(printout('b', 2))).toBe('refused');
		expect(q.add(printout('c', 1))).toBe('waiting');
	});

	it('ignore a finish for a printout that is not on screen', () => {
		const q = new FaxQueue();
		q.add(printout('a', 1));
		q.add(printout('b', 1));
		expect(q.finishCurrent('b')?.id).toBe('a');
		expect(q.pageCount()).toBe(2);
	});
});

describe("the printer's own settings", () => {
	it('keep a secret and a port, in a file only the account reads, and replace what is broken', () => {
		const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'fax-store-'));
		const store = new FaxStore(dir);
		const first = store.load();
		expect(first.secret).toMatch(/^[A-Za-z0-9_-]{43}$/);
		expect(first.port).toBeGreaterThanOrEqual(20_000);
		expect(store.load()).toEqual(first);
		if (process.platform !== 'win32') expect(fs.statSync(path.join(dir, 'fax-printer.json')).mode & 0o777).toBe(0o600);
		fs.writeFileSync(path.join(dir, 'fax-printer.json'), JSON.stringify({ ...first, secret: 'short', port: 80 }));
		const fixed = store.load();
		expect(fixed.secret).not.toBe('short');
		expect(fixed.port).not.toBe(80);
		expect(fixed.uuid).toBe(first.uuid);
	});
});

describe("the administrator's policy", () => {
	it('turns the fax printer off with fax_printer false, and anything else is no policy', () => {
		expect(readPolicy('x', () => '{"fax_printer": false}')).toEqual({ faxPrinter: false });
		expect(readPolicy('x', () => '{"fax_printer": "no"}')).toEqual({});
		expect(readPolicy('x', () => 'not json')).toEqual({});
		expect(readPolicy('x', () => {
			throw new Error('missing');
		})).toEqual({});
		expect(policyPath('win32', { ProgramData: 'D:\\Data' })).toBe('D:\\Data\\NeoPBX\\policy.json');
		expect(policyPath('linux', {})).toBe('/etc/neopbx/desktop-policy.json');
	});
});

const reg: PrinterRegistration = { user: 'clara', sid: 'S-1-5-21-1-2-3-1001', port: 23456, secret: SECRET };

describe('putting the printer into the system', () => {
	it('gives CUPS the secret as the password, which CUPS hides from other accounts', () => {
		expect(cupsDeviceUri(reg)).toBe(`ipp://fax:${SECRET}@127.0.0.1:23456/ipp/print`);
		expect(queueName('clara')).toBe('NeoPBX_Fax_clara');
		expect(queueName('jonas.weber@fernhill')).toBe('NeoPBX_Fax_jonas_weber_fernhill');
	});

	it("asks CUPS's admin group, never one that brings sudo", () => {
		expect(cupsAdminGroup('SystemGroup lpadmin\n', 'linux')).toBe('lpadmin');
		expect(cupsAdminGroup('SystemGroup sys root wheel\n', 'linux')).toBe('sys');
		expect(cupsAdminGroup('SystemGroup root wheel\n', 'linux')).toBe('lpadmin');
		expect(cupsAdminGroup('', 'darwin')).toBe('_lpadmin');
	});

	it('lets only the account print to its Windows printer', () => {
		const sddl = printerSddl(reg.sid);
		expect(sddl).toContain(`(A;;SWRC;;;${reg.sid})`);
		expect(sddl).not.toContain(';;;WD)');
		expect(() => printerSddl('S-1-5-21; rm -rf')).toThrow();
		const script = windowsAddScript('NeoPBX Fax', reg);
		expect(script).toContain(`-IppURL $url`);
		expect(script).toContain(`'${windowsPrinterUrl(reg)}'`);
		expect(script).toContain('-PermissionSDDL');
		expect(windowsAddScript("NeoPBX Fax (o'brien)", reg)).toContain("'NeoPBX Fax (o''brien)'");
	});
});

describe('the phone system as the fax window asks it', () => {
	type Call = { url: string; init?: RequestInit };
	const fake = (answers: Record<string, { status?: number; body: unknown }>) => {
		const calls: Call[] = [];
		const fetch = async (url: string, init?: RequestInit) => {
			calls.push({ url, init });
			const key = Object.keys(answers).find((k) => url.includes(k));
			const a = key ? answers[key]! : { status: 404, body: { success: false, error: 'Not found.', code: 'not_found' } };
			return new Response(JSON.stringify(a.body), { status: a.status ?? 200, headers: { 'Content-Type': 'application/json' } });
		};
		return { calls, client: new FaxClient('https://pbx.fernhill.example', fetch) };
	};

	it('asks for the boxes the person may send from and keeps only well-formed ones', async () => {
		const { calls, client } = fake({
			'/api/fax/boxes': { body: { success: true, data: { items: [{ id: '3', name: 'Office fax', fax_number: '+493023125009' }, { id: 'x', name: 'Bad' }], total: 2 } } }
		});
		expect(await client.boxes()).toEqual([{ id: '3', name: 'Office fax', fax_number: '+493023125009' }]);
		expect(calls[0]!.url).toContain('sendable=true');
	});

	it('sends the pages as a TIFF file with the token, the number and the cover note', async () => {
		const { calls, client } = fake({
			'/api/faxes': { status: 201, body: { success: true, data: { id: '12', box_id: '3', status: 'queued', error: '', remote_number: '+493023125417', pages: 2 } } }
		});
		const sent = await client.send({ csrf: 'tok', boxId: '3', number: '+493023125417', cover: ' Please sign ', tiff: Buffer.from('II*\0'), fileName: 'printout.tif' });
		expect(sent.id).toBe('12');
		const init = calls[0]!.init!;
		expect(init.method).toBe('POST');
		expect((init.headers as Record<string, string>)['X-CSRF-Token']).toBe('tok');
		const form = init.body as FormData;
		expect(form.get('box_id')).toBe('3');
		expect(form.get('number')).toBe('+493023125417');
		expect(form.get('cover')).toBe('true');
		expect(form.get('note')).toBe('Please sign');
		expect((form.get('file') as File).type).toBe('image/tiff');
	});

	it("passes the server's refusal on with its code and sentence", async () => {
		const { client } = fake({ '/api/faxes': { status: 403, body: { success: false, error: 'You may not.', code: 'permission_denied' } } });
		const err = await client.send({ csrf: 't', boxId: '3', number: '1', cover: '', tiff: Buffer.alloc(1), fileName: 'f' }).catch((e: unknown) => e);
		expect(err).toBeInstanceOf(FaxApiError);
		expect((err as FaxApiError).code).toBe('permission_denied');
		expect((err as FaxApiError).message).toBe('You may not.');
	});

	it('offers recent fax numbers once each and contacts with a fax number', async () => {
		const { client } = fake({
			'/api/faxes?direction=out': {
				body: { success: true, data: { items: [{ remote_number: '+493023125417', remote_name: 'Hotel' }, { remote_number: '+493023125417' }, { remote_number: '+493023125418' }] } }
			},
			'/api/phonebook': {
				body: { success: true, data: { items: [{ display_name: 'Hotel am See', numbers: [{ kind: 'work', number: '+493023125400' }, { kind: 'fax', number: '+493023125401' }] }, { display_name: 'No fax', numbers: [{ kind: 'work', number: '+493023125402' }] }] } }
			}
		});
		expect((await client.recentNumbers()).map((r) => r.number)).toEqual(['+493023125417', '+493023125418']);
		expect(await client.contacts('hotel')).toEqual([{ number: '+493023125401', name: 'Hotel am See', source: 'contact' }]);
	});
});
