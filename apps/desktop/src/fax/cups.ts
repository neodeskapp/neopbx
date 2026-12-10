/**
 * The fax printer in CUPS (Linux and macOS): one queue per account, added
 * and removed by IPP over cupsd's local socket, so the printer's secret
 * never shows on a command line. cupsd knows the account from the socket
 * (peer credentials) and lets members of its admin group (lpadmin on
 * Debian and Ubuntu, _lpadmin on macOS, where every admin is one) add
 * printers without a password. The queue:
 *
 * - is named NeoPBX_Fax_<account> and shows as "NeoPBX Fax" in print dialogs;
 * - sends to ipp://fax:<secret>@127.0.0.1:<port>/ipp/print: CUPS shows the
 *   address to other accounts without the password;
 * - takes jobs only from its account (requesting-user-name-allowed), is
 *   never shared, and keeps jobs while the app is not running
 *   (printer-error-policy retry-job);
 * - gets its PPD from the printer itself (ppd-name everywhere).
 */

import http from 'node:http';
import fs from 'node:fs';
import { attr, decodeMessage, encodeMessage, findAttr, TAG, textOf, type IppAttr } from './ipp-codec.ts';

const CUPS_ADD_MODIFY_PRINTER = 0x4003;
const CUPS_DELETE_PRINTER = 0x4004;
const CUPS_GET_PRINTERS = 0x4002;

/** cupsd's local socket: Debian, Ubuntu and Fedora put it in /run/cups, macOS in /private/var/run. */
export const CUPS_SOCKETS = ['/run/cups/cups.sock', '/var/run/cups/cups.sock', '/private/var/run/cupsd', '/var/run/cupsd'];

/** cupsd's socket: CUPS_SERVER when it names one (as for CUPS's own tools), else the system's. */
export function findCupsSocket(exists: (p: string) => boolean = fs.existsSync, env: NodeJS.ProcessEnv = process.env): string | null {
	const named = env.CUPS_SERVER ?? '';
	if (named.startsWith('/')) return exists(named) ? named : null;
	return CUPS_SOCKETS.find((p) => exists(p)) ?? null;
}

/** A CUPS queue name of an account: letters, digits and underscores, at most 127 characters. */
export function queueName(account: string): string {
	const safe = account.replace(/[^A-Za-z0-9_]/g, '_').slice(0, 100) || 'user';
	return `NeoPBX_Fax_${safe}`;
}

export interface CupsAnswer {
	status: number;
	message: string;
	groups: IppAttr[][];
}

let requestId = 1;

function post(socketPath: string, path: string, body: Buffer, auth: string | null): Promise<{ status: number; scheme: string; body: Buffer }> {
	return new Promise((resolve, reject) => {
		const headers: Record<string, string | number> = {
			'Content-Type': 'application/ipp',
			'Content-Length': body.length,
			Host: 'localhost'
		};
		if (auth) headers.Authorization = auth;
		const req = http.request({ socketPath, path, method: 'POST', headers, timeout: 60_000 }, (res) => {
			const chunks: Buffer[] = [];
			res.on('data', (c: Buffer) => chunks.push(c));
			res.on('end', () =>
				resolve({
					status: res.statusCode ?? 0,
					scheme: String(res.headers['www-authenticate'] ?? ''),
					body: Buffer.concat(chunks)
				})
			);
		});
		req.on('timeout', () => req.destroy(new Error('cupsd did not answer')));
		req.on('error', reject);
		req.end(body);
	});
}

/**
 * Sends one IPP request to cupsd over its socket. When cupsd asks who is
 * there, the answer is the account the socket proves (CUPS's PeerCred).
 */
export async function cupsRequest(
	socketPath: string,
	path: string,
	op: number,
	user: string,
	operation: IppAttr[],
	printer: IppAttr[] = []
): Promise<CupsAnswer> {
	const body = encodeMessage({
		major: 2,
		minor: 0,
		code: op,
		requestId: requestId++,
		groups: [
			{
				tag: TAG.operation,
				attrs: [
					attr.charset('attributes-charset', 'utf-8'),
					attr.language('attributes-natural-language', 'en'),
					...operation,
					attr.name('requesting-user-name', user)
				]
			},
			...(printer.length ? [{ tag: TAG.printer, attrs: printer }] : [])
		],
		data: Buffer.alloc(0)
	});
	let res = await post(socketPath, path, body, null);
	if (res.status === 401 && /PeerCred/i.test(res.scheme)) res = await post(socketPath, path, body, `PeerCred ${user}`);
	if (res.status === 401 || res.status === 403) return { status: 0x0403, message: 'not-authorized', groups: [] };
	if (res.status !== 200) throw new Error(`cupsd answered HTTP ${res.status}`);
	const m = decodeMessage(res.body);
	return {
		status: m.code,
		message: textOf(findAttr(m, TAG.operation, 'status-message')?.values[0]),
		groups: m.groups.filter((g) => g.tag === TAG.printer).map((g) => g.attrs)
	};
}

export interface CupsQueue {
	name: string;
	info: string;
	/** The address as CUPS shows it, without the password */
	deviceUri: string;
}

/** The fax queues on this computer, of every account. */
export async function listFaxQueues(socketPath: string, user: string): Promise<CupsQueue[]> {
	const a = await cupsRequest(socketPath, '/', CUPS_GET_PRINTERS, user, [
		attr.keyword('requested-attributes', 'printer-name', 'printer-info', 'device-uri')
	]);
	if (a.status > 0x00ff) return [];
	return a.groups
		.map((g) => ({
			name: textOf(g.find((x) => x.name === 'printer-name')?.values[0]),
			info: textOf(g.find((x) => x.name === 'printer-info')?.values[0]),
			deviceUri: textOf(g.find((x) => x.name === 'device-uri')?.values[0])
		}))
		.filter((q) => q.name.startsWith('NeoPBX_Fax_'));
}

export type CupsResult = { ok: true } | { ok: false; reason: 'needs-admin' | 'failed'; message: string };

/** Adds or changes the account's queue. */
export async function addFaxQueue(o: {
	socketPath: string;
	user: string;
	queue: string;
	info: string;
	deviceUri: string;
}): Promise<CupsResult> {
	const a = await cupsRequest(
		o.socketPath,
		`/admin/`,
		CUPS_ADD_MODIFY_PRINTER,
		o.user,
		[attr.uri('printer-uri', `ipp://localhost/printers/${o.queue}`), attr.name('ppd-name', 'everywhere')],
		[
			attr.uri('device-uri', o.deviceUri),
			attr.text('printer-info', o.info),
			attr.text('printer-location', ''),
			attr.bool('printer-is-accepting-jobs', true),
			attr.enum('printer-state', 3),
			attr.bool('printer-is-shared', false),
			attr.name('requesting-user-name-allowed', o.user),
			attr.name('printer-error-policy', 'retry-job')
		]
	);
	if (a.status <= 0x00ff) return { ok: true };
	if (a.status === 0x0403 || a.status === 0x0401 || a.status === 0x0402)
		return { ok: false, reason: 'needs-admin', message: a.message };
	return { ok: false, reason: 'failed', message: a.message || `IPP status 0x${a.status.toString(16)}` };
}

/** Removes a queue. */
export async function removeFaxQueue(socketPath: string, user: string, queue: string): Promise<CupsResult> {
	const a = await cupsRequest(socketPath, '/admin/', CUPS_DELETE_PRINTER, user, [
		attr.uri('printer-uri', `ipp://localhost/printers/${queue}`)
	]);
	if (a.status <= 0x00ff || a.status === 0x0406) return { ok: true };
	if (a.status === 0x0403 || a.status === 0x0401 || a.status === 0x0402)
		return { ok: false, reason: 'needs-admin', message: a.message };
	return { ok: false, reason: 'failed', message: a.message };
}
