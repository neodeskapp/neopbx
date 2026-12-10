/**
 * The printer's HTTP side: IPP over HTTP on the loopback address only.
 * Requests reach the printer with the person's secret, either in the path
 * (/ipp/print/<secret>, the address Windows keeps) or as the password of
 * HTTP Basic (ipp://fax:<secret>@127.0.0.1:<port>/ipp/print, the address
 * CUPS keeps and hides from other accounts). Without it a request may ask
 * what the printer is and nothing else. The Host header must name the
 * loopback address, so a web page cannot reach the printer through a name
 * that points there.
 */

import crypto from 'node:crypto';
import http from 'node:http';
import type { AddressInfo } from 'node:net';
import { OP, type FaxPrinter } from './ipp-printer.ts';

export interface ServerOptions {
	printer: FaxPrinter;
	/** The person's secret: 32 or more characters of [A-Za-z0-9_-] */
	secret: string;
	/** The account name the system sends with the person's jobs */
	user: string;
	/** The port to listen on, 0 for any free one */
	port: number;
	/** The largest request body, in bytes */
	maxBody: number;
	/** The printer's icons by size */
	icons: Map<number, Buffer>;
}

/** The operations a request without the secret may make: they tell what the printer is and change nothing. */
const ANONYMOUS = new Set<number>([OP.getPrinterAttributes, OP.validateJob, OP.identifyPrinter]);

export const SECRET_RE = /^[A-Za-z0-9_-]{32,128}$/;

/** A new secret: 32 bytes of randomness, base64url. */
export function newSecret(): string {
	return crypto.randomBytes(32).toString('base64url');
}

function sameSecret(a: string, b: string): boolean {
	const x = Buffer.from(a);
	const y = Buffer.from(b);
	return x.length === y.length && crypto.timingSafeEqual(x, y);
}

/** Whether a Host header names this machine's loopback address on the port. */
export function loopbackHost(host: string | undefined, port: number): boolean {
	if (!host) return false;
	return host === `127.0.0.1:${port}` || host === `localhost:${port}` || host === `[::1]:${port}`;
}

/** Reads a path: the printer's own, with or without the secret, or something else. */
export function readPath(url: string | undefined, secret: string): 'printer' | 'printer-secret' | 'wrong-secret' | 'other' {
	const path = (url ?? '').split('?')[0]!;
	if (path === '/ipp/print' || path === '/ipp/print/') return 'printer';
	const m = /^\/ipp\/print\/([^/]+)\/?$/.exec(path);
	if (!m) return 'other';
	return sameSecret(m[1]!, secret) ? 'printer-secret' : 'wrong-secret';
}

/** Whether HTTP Basic carries the secret as its password. */
export function basicAuthorized(header: string | undefined, secret: string): boolean {
	const m = /^Basic\s+([A-Za-z0-9+/=]+)$/i.exec(header ?? '');
	if (!m) return false;
	const plain = Buffer.from(m[1]!, 'base64').toString('utf8');
	const i = plain.indexOf(':');
	return i >= 0 && sameSecret(plain.slice(i + 1), secret);
}

export class FaxPrinterServer {
	private server: http.Server | null = null;
	private timer: NodeJS.Timeout | null = null;
	port = 0;
	private readonly o: ServerOptions;

	constructor(o: ServerOptions) {
		this.o = o;
	}

	/** Starts listening on 127.0.0.1; the port is the one asked for, or a free one. */
	async start(): Promise<number> {
		const server = http.createServer({ requestTimeout: 120_000, headersTimeout: 20_000 }, (req, res) =>
			this.onRequest(req, res)
		);
		server.maxHeadersCount = 64;
		await new Promise<void>((resolve, reject) => {
			server.once('error', reject);
			server.listen({ host: '127.0.0.1', port: this.o.port, exclusive: true }, () => resolve());
		});
		this.server = server;
		this.port = (server.address() as AddressInfo).port;
		this.timer = setInterval(() => this.o.printer.expireOpenJobs(), 15_000);
		this.timer.unref();
		return this.port;
	}

	async stop(): Promise<void> {
		if (this.timer) clearInterval(this.timer);
		this.timer = null;
		const s = this.server;
		this.server = null;
		if (s) {
			s.closeAllConnections();
			await new Promise<void>((resolve) => s.close(() => resolve()));
		}
	}

	private onRequest(req: http.IncomingMessage, res: http.ServerResponse): void {
		const plain = (status: number, text: string, extra: Record<string, string> = {}) => {
			res.writeHead(status, { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'no-store', ...extra });
			res.end(text);
		};
		if (!loopbackHost(req.headers.host, this.port)) return plain(400, 'Use the loopback address.');
		if (req.method === 'GET') {
			const icon = /^\/icon-(\d+)\.png$/.exec(req.url ?? '');
			const data = icon ? this.o.icons.get(Number(icon[1])) : undefined;
			if (data) {
				res.writeHead(200, { 'Content-Type': 'image/png', 'Cache-Control': 'max-age=3600' });
				res.end(data);
				return;
			}
			if (req.url === '/') return plain(200, 'NeoPBX Fax: print to send a fax from the NeoPBX app.');
			return plain(404, 'Not found.');
		}
		if (req.method !== 'POST') return plain(405, 'Not allowed.', { Allow: 'GET, POST' });
		const where = readPath(req.url, this.o.secret);
		if (where === 'other' || where === 'wrong-secret') return plain(404, 'Not found.');
		const type = (req.headers['content-type'] ?? '').split(';')[0]!.trim().toLowerCase();
		if (type !== 'application/ipp') return plain(415, 'IPP only.');
		const declared = Number(req.headers['content-length'] ?? '0');
		if (declared > this.o.maxBody) {
			plain(413, 'The document is larger than a fax may be.', { Connection: 'close' });
			req.destroy();
			return;
		}
		const authorized = where === 'printer-secret' || basicAuthorized(req.headers.authorization, this.o.secret);
		const chunks: Buffer[] = [];
		let size = 0;
		let checked = false;
		let refused = false;
		req.on('data', (c: Buffer) => {
			if (refused) return;
			size += c.length;
			if (size > this.o.maxBody) {
				refused = true;
				plain(413, 'The document is larger than a fax may be.', { Connection: 'close' });
				req.destroy();
				return;
			}
			chunks.push(c);
			// Refuse a job without the secret before its document arrives, so CUPS sends the password
			if (!checked && size >= 4) {
				checked = true;
				const head = Buffer.concat(chunks);
				const op = head.readUInt16BE(2);
				if (!authorized && !ANONYMOUS.has(op)) {
					refused = true;
					plain(401, 'This printer needs its password.', {
						'WWW-Authenticate': 'Basic realm="NeoPBX Fax", charset="UTF-8"',
						Connection: 'close'
					});
					req.resume();
				}
			}
		});
		req.on('end', () => {
			if (refused) return;
			const body = Buffer.concat(chunks);
			const printerUri =
				where === 'printer-secret'
					? `ipp://127.0.0.1:${this.port}/ipp/print/${this.o.secret}`
					: `ipp://127.0.0.1:${this.port}/ipp/print`;
			let answer: Buffer;
			try {
				answer = this.o.printer.handle(body, { printerUri, user: this.o.user, authorized });
			} catch {
				return plain(500, 'The printer failed.');
			}
			res.writeHead(200, { 'Content-Type': 'application/ipp', 'Content-Length': String(answer.length) });
			res.end(answer);
		});
		req.on('error', () => undefined);
	}
}
