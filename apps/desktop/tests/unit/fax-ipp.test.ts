import http from 'node:http';
import zlib from 'node:zlib';
import { afterEach, describe, expect, it } from 'vitest';
import { attr, decodeMessage, encodeMessage, findAttr, IppParseError, TAG, type IppAttr, type IppMessage } from '../../src/fax/ipp-codec.ts';
import { FaxPrinter, OP, STATUS, type ReceivedJob } from '../../src/fax/ipp-printer.ts';
import { basicAuthorized, FaxPrinterServer, loopbackHost, readPath } from '../../src/fax/ipp-server.ts';
import { framedPage, pwgRaster } from './fax-helpers.ts';

const SECRET = 'abcdefghijklmnopqrstuvwxyz0123456789ABCDEF';

function request(op: number, operation: IppAttr[] = [], job: IppAttr[] = [], data: Buffer = Buffer.alloc(0) as Buffer, id = 7): Buffer {
	const groups = [
		{
			tag: TAG.operation,
			attrs: [
				attr.charset('attributes-charset', 'utf-8'),
				attr.language('attributes-natural-language', 'en'),
				attr.uri('printer-uri', 'ipp://127.0.0.1/ipp/print'),
				attr.name('requesting-user-name', 'clara'),
				...operation
			]
		},
		...(job.length ? [{ tag: TAG.job, attrs: job }] : [])
	];
	return encodeMessage({ major: 2, minor: 0, code: op, requestId: id, groups, data });
}

function printer(jobs: ReceivedJob[] = [], maxBytes = 50 * 1024 * 1024): FaxPrinter {
	return new FaxPrinter({
		info: 'NeoPBX Fax',
		uuid: 'urn:uuid:00000000-0000-4000-8000-000000000001',
		maxBytes,
		defaultMedia: 'iso_a4_210x297mm',
		iconUri: (s) => `http://127.0.0.1:1/icon-${s}.png`,
		onJob: (j) => jobs.push(j)
	});
}

const ctx = { printerUri: 'ipp://127.0.0.1:1/ipp/print', user: 'clara', authorized: true };
const answer = (b: Buffer): IppMessage => decodeMessage(b);

describe('the IPP codec', () => {
	it('writes and reads every kind of value, collections inside collections too', () => {
		const m: IppMessage = {
			major: 2,
			minor: 0,
			code: 2,
			requestId: 42,
			groups: [
				{
					tag: TAG.operation,
					attrs: [
						attr.charset('attributes-charset', 'utf-8'),
						attr.int('copies', 1, 2),
						attr.bool('last-document', true),
						attr.resolution('printer-resolution', { x: 300, y: 300, units: 3 }),
						attr.range('copies-supported', { lower: 1, upper: 9 }),
						attr.date('date', new Date(Date.UTC(2026, 11, 10, 8, 30, 15, 300))),
						attr.collection('media-col', [attr.collection('media-size', [attr.int('x-dimension', 21000), attr.int('y-dimension', 29700)]), attr.keyword('media-source', 'auto')]),
						{ tag: TAG.nameWithLanguage, name: 'job-name', values: [{ language: 'de', text: 'Brief' }] },
						attr.noValue('nothing')
					]
				}
			],
			data: Buffer.from('DOC')
		};
		const back = decodeMessage(encodeMessage(m));
		expect(back.requestId).toBe(42);
		expect(back.data.toString()).toBe('DOC');
		expect(back.groups[0]!.attrs).toEqual(m.groups[0]!.attrs);
	});

	it('refuses messages that lie about their lengths, nest too deep or hold too many attributes', () => {
		const good = request(OP.getPrinterAttributes);
		expect(() => decodeMessage(good.subarray(0, good.length - 3))).toThrow(IppParseError);
		const deep: IppAttr = { tag: TAG.begCollection, name: 'a', values: [[]] };
		let cur = deep;
		for (let i = 0; i < 12; i++) {
			const next: IppAttr = { tag: TAG.begCollection, name: 'm', values: [[]] };
			(cur.values[0] as IppAttr[]).push(next);
			cur = next;
		}
		const nested = encodeMessage({ major: 2, minor: 0, code: 11, requestId: 1, groups: [{ tag: TAG.operation, attrs: [deep] }], data: Buffer.alloc(0) });
		expect(() => decodeMessage(nested)).toThrow(/nested too deep/);
		const many = encodeMessage({
			major: 2,
			minor: 0,
			code: 11,
			requestId: 1,
			groups: [{ tag: TAG.operation, attrs: Array.from({ length: 5000 }, (_, i) => attr.int(`a${i}`, i)) }],
			data: Buffer.alloc(0)
		});
		expect(() => decodeMessage(many)).toThrow(/too many/);
	});
});

describe('the fax printer', () => {
	it('says what it is: an IPP Everywhere printer of fax pages, A4 and Letter, raster and JPEG', () => {
		const a = answer(printer().handle(request(OP.getPrinterAttributes), ctx));
		expect(a.code).toBe(STATUS.ok);
		const v = (n: string) => findAttr(a, TAG.printer, n)?.values;
		expect(v('ipp-features-supported')).toContain('ipp-everywhere');
		expect(v('document-format-supported')).toEqual(['application/octet-stream', 'image/jpeg', 'image/pwg-raster', 'image/urf']);
		expect(v('media-supported')).toEqual(['iso_a4_210x297mm', 'na_letter_8.5x11in']);
		expect(v('printer-info')).toEqual(['NeoPBX Fax']);
		expect(v('media-left-margin-supported')).toEqual([423]);
		expect(v('printer-is-accepting-jobs')).toEqual([true]);
	});

	it('takes a printout and hands its document to the app', () => {
		const jobs: ReceivedJob[] = [];
		const doc = pwgRaster([framedPage(1, 1, 100)]);
		const a = answer(
			printer(jobs).handle(
				request(OP.printJob, [attr.name('job-name', 'Letter.odt'), attr.mime('document-format', 'image/pwg-raster')], [attr.keyword('media', 'na_letter_8.5x11in')], doc),
				ctx
			)
		);
		expect(a.code).toBe(STATUS.ok);
		expect(jobs).toHaveLength(1);
		expect(jobs[0]!.name).toBe('Letter.odt');
		expect(jobs[0]!.format).toBe('image/pwg-raster');
		expect(jobs[0]!.media).toBe('na_letter_8.5x11in');
		expect(Buffer.compare(jobs[0]!.data, doc)).toBe(0);
	});

	it('takes compressed documents and a job in two steps', () => {
		const jobs: ReceivedJob[] = [];
		const p = printer(jobs);
		const doc = pwgRaster([framedPage(1, 1, 100)]);
		answer(p.handle(request(OP.printJob, [attr.keyword('compression', 'gzip')], [], zlib.gzipSync(doc)), ctx));
		const created = answer(p.handle(request(OP.createJob), ctx));
		const id = findAttr(created, TAG.job, 'job-id')!.values[0] as number;
		const sent = answer(p.handle(request(OP.sendDocument, [attr.int('job-id', id), attr.bool('last-document', true), attr.keyword('compression', 'deflate')], [], zlib.deflateRawSync(doc)), ctx));
		expect(sent.code).toBe(STATUS.ok);
		expect(jobs.map((j) => Buffer.compare(j.data, doc))).toEqual([0, 0]);
	});

	it('refuses job requests without the secret, documents over the limit and documents of another kind', () => {
		const jobs: ReceivedJob[] = [];
		const p = printer(jobs, 1000);
		const doc = pwgRaster([framedPage(1, 1, 100)]);
		const noSecret = answer(p.handle(request(OP.printJob, [], [], doc), { ...ctx, authorized: false }));
		expect(noSecret.code).toBe(STATUS.notAuthorized);
		expect(answer(p.handle(request(OP.getPrinterAttributes), { ...ctx, authorized: false })).code).toBe(STATUS.ok);
		const big = answer(p.handle(request(OP.printJob, [], [], Buffer.alloc(5000, 1)), ctx));
		expect(big.code).toBe(STATUS.tooLarge);
		// A small gzip that grows past the limit is stopped while it grows
		const bomb = answer(p.handle(request(OP.printJob, [attr.keyword('compression', 'gzip')], [], zlib.gzipSync(Buffer.alloc(10_000_000))), ctx));
		expect(bomb.code).toBe(STATUS.tooLarge);
		const pdf = answer(p.handle(request(OP.printJob, [attr.mime('document-format', 'application/pdf')], [], Buffer.from('%PDF-1.7')), ctx));
		expect(pdf.code).toBe(STATUS.formatNotSupported);
		const junk = answer(p.handle(request(OP.printJob, [], [], Buffer.from('hello')), ctx));
		expect(junk.code).toBe(STATUS.formatError);
		expect(jobs).toHaveLength(0);
	});

	it('answers bad requests the way RFC 8011 asks', () => {
		const p = printer();
		expect(answer(p.handle(request(OP.getPrinterAttributes, [], [], Buffer.alloc(0), 0), ctx)).code).toBe(STATUS.badRequest);
		const v0 = request(OP.getPrinterAttributes);
		v0[0] = 0;
		expect(answer(p.handle(v0, ctx)).code).toBe(STATUS.versionNotSupported);
		const noCharset = encodeMessage({ major: 2, minor: 0, code: OP.getPrinterAttributes, requestId: 1, groups: [{ tag: TAG.operation, attrs: [attr.language('attributes-natural-language', 'en')] }], data: Buffer.alloc(0) });
		expect(answer(p.handle(noCharset, ctx)).code).toBe(STATUS.badRequest);
		expect(answer(p.handle(request(0x0003), ctx)).code).toBe(STATUS.operationNotSupported);
		expect(answer(p.handle(Buffer.from('nonsense!'), ctx)).code).toBe(STATUS.badRequest);
	});

	it('cancels only jobs still open and lists a person their own jobs', () => {
		const p = printer();
		const created = answer(p.handle(request(OP.createJob), ctx));
		const id = findAttr(created, TAG.job, 'job-id')!.values[0] as number;
		expect(answer(p.handle(request(OP.cancelJob, [attr.int('job-id', id)]), ctx)).code).toBe(STATUS.ok);
		expect(answer(p.handle(request(OP.cancelJob, [attr.int('job-id', id)]), ctx)).code).toBe(STATUS.notPossible);
		const all = answer(p.handle(request(OP.getJobs, [attr.keyword('which-jobs', 'all'), attr.bool('my-jobs', true)]), ctx));
		expect(all.groups.filter((g) => g.tag === TAG.job)).toHaveLength(1);
		const other = request(OP.getJobs, [attr.keyword('which-jobs', 'all'), attr.bool('my-jobs', true)]);
		const m = decodeMessage(other);
		m.groups[0]!.attrs[3] = attr.name('requesting-user-name', 'someone');
		expect(answer(p.handle(encodeMessage(m), ctx)).groups.filter((g) => g.tag === TAG.job)).toHaveLength(0);
	});
});

describe('the printer on the loopback address', () => {
	let server: FaxPrinterServer | null = null;
	afterEach(async () => {
		await server?.stop();
		server = null;
	});

	const post = (port: number, path: string, body: Buffer, headers: Record<string, string> = {}) =>
		new Promise<{ status: number; body: Buffer; headers: http.IncomingHttpHeaders }>((resolve, reject) => {
			const req = http.request({ host: '127.0.0.1', port, path, method: 'POST', headers: { 'Content-Type': 'application/ipp', ...headers } }, (res) => {
				const chunks: Buffer[] = [];
				res.on('data', (c: Buffer) => chunks.push(c));
				res.on('end', () => resolve({ status: res.statusCode ?? 0, body: Buffer.concat(chunks), headers: res.headers }));
			});
			req.on('error', reject);
			req.end(body);
		});

	it('listens on 127.0.0.1 only and takes printouts with the secret, in the path or as the password', async () => {
		const jobs: ReceivedJob[] = [];
		server = new FaxPrinterServer({ printer: printer(jobs), secret: SECRET, user: 'clara', port: 0, maxBody: 10 * 1024 * 1024, icons: new Map() });
		const port = await server.start();
		const addr = (server as unknown as { server: http.Server }).server.address() as { address: string };
		expect(addr.address).toBe('127.0.0.1');
		const doc = request(OP.printJob, [], [], pwgRaster([framedPage(1, 1, 100)]));

		const inPath = await post(port, `/ipp/print/${SECRET}`, doc);
		expect(inPath.status).toBe(200);
		expect(decodeMessage(inPath.body).code).toBe(STATUS.ok);

		const asPassword = await post(port, '/ipp/print', doc, { Authorization: `Basic ${Buffer.from(`fax:${SECRET}`).toString('base64')}` });
		expect(decodeMessage(asPassword.body).code).toBe(STATUS.ok);

		const without = await post(port, '/ipp/print', doc);
		expect(without.status).toBe(401);
		expect(without.headers['www-authenticate']).toMatch(/^Basic/);
		expect((await post(port, '/ipp/print', doc, { Authorization: `Basic ${Buffer.from('fax:wrong').toString('base64')}` })).status).toBe(401);
		expect((await post(port, `/ipp/print/${SECRET.slice(0, -1)}x`, doc)).status).toBe(404);
		expect(jobs).toHaveLength(2);
	});

	it('refuses requests for another host name and bodies over the limit', async () => {
		server = new FaxPrinterServer({ printer: printer(), secret: SECRET, user: 'clara', port: 0, maxBody: 2000, icons: new Map() });
		const port = await server.start();
		expect((await post(port, `/ipp/print/${SECRET}`, request(OP.getPrinterAttributes), { Host: 'evil.example' })).status).toBe(400);
		expect((await post(port, `/ipp/print/${SECRET}`, request(OP.printJob, [], [], Buffer.alloc(5000))).catch(() => ({ status: 413 }))).status).toBe(413);
	});

	it('checks paths, hosts and passwords as pure rules', () => {
		expect(readPath(`/ipp/print/${SECRET}`, SECRET)).toBe('printer-secret');
		expect(readPath('/ipp/print', SECRET)).toBe('printer');
		expect(readPath('/ipp/print/nope', SECRET)).toBe('wrong-secret');
		expect(readPath('/admin', SECRET)).toBe('other');
		expect(loopbackHost('127.0.0.1:631', 631)).toBe(true);
		expect(loopbackHost('localhost:631', 631)).toBe(true);
		expect(loopbackHost('127.0.0.1.nip.io:631', 631)).toBe(false);
		expect(basicAuthorized(`Basic ${Buffer.from(`x:${SECRET}`).toString('base64')}`, SECRET)).toBe(true);
		expect(basicAuthorized(`Basic ${Buffer.from(`${SECRET}:x`).toString('base64')}`, SECRET)).toBe(false);
	});
});
