/**
 * The fax printer's own settings, in fax-printer.json of the app's data
 * folder, readable by the account only (0600 in a 0700 folder; on Windows
 * the folder is the account's own): the secret in the printer's address, the
 * port on the loopback address, the printer's UUID and whether the app put
 * the printer into the system. Nothing of a print job is ever written.
 */

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { newSecret, SECRET_RE } from './ipp-server.ts';

export interface FaxPrinterFile {
	secret: string;
	port: number;
	uuid: string;
	/** The app added the printer to the system and has not removed it */
	registered: boolean;
	/** The phone system and box the window starts with */
	lastSystemId: string;
	lastBoxId: string;
}

/** Ports above the usual service ports and below the systems' ephemeral range. */
export const PORT_RANGE = { low: 20_000, high: 32_000 };

export function randomPort(): number {
	return PORT_RANGE.low + crypto.randomInt(PORT_RANGE.high - PORT_RANGE.low);
}

const UUID_RE = /^urn:uuid:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const ID_RE = /^[A-Za-z0-9_-]{0,64}$/;

export function freshFile(): FaxPrinterFile {
	return {
		secret: newSecret(),
		port: randomPort(),
		uuid: `urn:uuid:${crypto.randomUUID()}`,
		registered: false,
		lastSystemId: '',
		lastBoxId: ''
	};
}

export class FaxStore {
	private readonly file: string;

	constructor(dir: string) {
		this.file = path.join(dir, 'fax-printer.json');
	}

	load(): FaxPrinterFile {
		let raw: Partial<FaxPrinterFile> = {};
		try {
			raw = JSON.parse(fs.readFileSync(this.file, 'utf8')) as Partial<FaxPrinterFile>;
		} catch {
			const f = freshFile();
			this.save(f);
			return f;
		}
		const f = freshFile();
		const out: FaxPrinterFile = {
			secret: typeof raw.secret === 'string' && SECRET_RE.test(raw.secret) ? raw.secret : f.secret,
			port:
				typeof raw.port === 'number' && Number.isInteger(raw.port) && raw.port >= 1024 && raw.port <= 65535 ? raw.port : f.port,
			uuid: typeof raw.uuid === 'string' && UUID_RE.test(raw.uuid) ? raw.uuid : f.uuid,
			registered: raw.registered === true,
			lastSystemId: typeof raw.lastSystemId === 'string' && ID_RE.test(raw.lastSystemId) ? raw.lastSystemId : '',
			lastBoxId: typeof raw.lastBoxId === 'string' && /^\d{0,19}$/.test(raw.lastBoxId) ? raw.lastBoxId : ''
		};
		if (out.secret !== raw.secret || out.port !== raw.port || out.uuid !== raw.uuid) this.save(out);
		return out;
	}

	save(f: FaxPrinterFile): void {
		fs.mkdirSync(path.dirname(this.file), { recursive: true, mode: 0o700 });
		const tmp = `${this.file}.tmp`;
		fs.writeFileSync(tmp, JSON.stringify(f, null, 2), { mode: 0o600 });
		fs.renameSync(tmp, this.file);
		try {
			fs.chmodSync(this.file, 0o600);
		} catch {
			/* Windows keeps the folder's rights */
		}
	}
}
