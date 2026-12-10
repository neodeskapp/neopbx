import path from 'node:path';
import { describe, expect, it } from 'vitest';
import { FaxApiError, FaxClient } from '../../src/fax/fax-client.ts';
import { checkFaxNumber, normalDial, numberFromPaste } from '../../src/fax/fax-numbers.ts';
import { programPath } from '../../src/fax/fax-printer-link.ts';
import { faxReadyKey } from '../../src/fax/fax-view.ts';
import { policyPath, readPolicy } from '../../src/managed-policy.ts';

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

describe('the printer program', () => {
	it('is found next to the packaged app, in the build folder while developing, or where NEOPBX_FAX_PRINTER says', () => {
		const base = { packaged: true, resources: '/opt/NeoPBX/resources', appDir: '/src/apps/desktop', env: {}, arch: 'x64' };
		expect(programPath({ ...base, platform: 'linux' })).toBe(path.join('/opt/NeoPBX/resources', 'fax-printer', 'neopbx-fax-printer'));
		expect(programPath({ ...base, platform: 'win32' })).toBe(path.join('/opt/NeoPBX/resources', 'fax-printer', 'neopbx-fax-printer.exe'));
		expect(programPath({ ...base, packaged: false, platform: 'darwin', arch: 'arm64' })).toBe(
			path.join('/src/apps/desktop', 'build', 'fax-printer', 'mac-arm64', 'neopbx-fax-printer')
		);
		expect(programPath({ ...base, env: { NEOPBX_FAX_PRINTER: '/tmp/p' }, platform: 'linux' })).toBe('/tmp/p');
	});
});

describe('the ready printer in the settings', () => {
	it('promises the print queue only where the system keeps printouts', () => {
		expect(faxReadyKey('Win32')).toBe('desktop.fax_state_ready_open');
		expect(faxReadyKey('MacIntel')).toBe('desktop.fax_state_ready');
		expect(faxReadyKey('Linux x86_64')).toBe('desktop.fax_state_ready');
	});
});
