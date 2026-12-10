/**
 * The printer of print to fax on its own, without the app: for the IPP
 * conformance tests (ipptool with ipp-everywhere.test) in CI and for trying
 * the printer by hand. It prints each document's pages as a line of JSON.
 *
 *   node tools/fax-printer.ts --port=8631 --secret=<32+ characters>
 */

import { FaxPrinter } from '../src/fax/ipp-printer.ts';
import { FaxPrinterServer, newSecret, SECRET_RE } from '../src/fax/ipp-server.ts';
import { readDocument } from '../src/fax/raster.ts';
import { toFaxPage } from '../src/fax/fax-page.ts';

const arg = (name: string) => process.argv.find((a) => a.startsWith(`--${name}=`))?.slice(name.length + 3);
const secret = arg('secret') ?? newSecret();
if (!SECRET_RE.test(secret)) throw new Error('--secret: 32 to 128 characters of A-Z, a-z, 0-9, _ and -');

const printer = new FaxPrinter({
	info: 'NeoPBX Fax',
	uuid: 'urn:uuid:00000000-0000-4000-8000-000000000001',
	maxBytes: 512 * 1024 * 1024,
	defaultMedia: 'iso_a4_210x297mm',
	iconUri: (size) => `http://127.0.0.1:${server.port}/icon-${size}.png`,
	onJob: (job) => {
		const pages: { width: number; height: number }[] = [];
		try {
			readDocument(job.format, job.data, () => null, (g) => {
				const p = toFaxPage(g);
				pages.push({ width: p.width, height: p.height });
			});
		} catch (e) {
			console.log(JSON.stringify({ job: job.id, format: job.format, error: String(e) }));
			return;
		}
		console.log(JSON.stringify({ job: job.id, name: job.name, format: job.format, media: job.media, pages }));
	}
});
const server = new FaxPrinterServer({
	printer,
	secret,
	user: process.env.USER ?? 'fax',
	port: Number(arg('port') ?? '0'),
	maxBody: 600 * 1024 * 1024,
	icons: new Map()
});
const port = await server.start();
console.log(JSON.stringify({ listening: `ipp://127.0.0.1:${port}/ipp/print/${secret}` }));
