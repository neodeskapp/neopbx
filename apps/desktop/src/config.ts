/**
 * The app's settings, in one file in the app's data folder. The server's
 * address is sealed with the system's key store through Electron's
 * safeStorage (Keychain, the Windows data protection API, the Secret
 * Service or KWallet on Linux). Where the system has none, the file says
 * the address is plain: it is no secret, only private. The app keeps no
 * password and no token: the session is the web caller's own cookie.
 */

import fs from 'node:fs';
import path from 'node:path';

export interface Settings {
	/** The server's origin, "" before the first start */
	server: string;
	launchAtLogin: boolean;
	/** Open tel: and callto: links */
	protocols: boolean;
	/** The shortcut that calls the selected number, an Electron accelerator; "" for none */
	hotkey: string;
}

export const DEFAULTS: Settings = {
	server: '',
	launchAtLogin: false,
	protocols: true,
	hotkey: 'CommandOrControl+Shift+D'
};

/** The part of safeStorage the settings use. */
export interface Sealer {
	isEncryptionAvailable(): boolean;
	encryptString(text: string): Buffer;
	decryptString(data: Buffer): string;
}

interface FileShape {
	version: 1;
	/** base64 of the sealed address, or the address itself when plain */
	server: string;
	sealed: boolean;
	launchAtLogin: boolean;
	protocols: boolean;
	hotkey: string;
}

export class Config {
	private readonly file: string;

	constructor(
		dir: string,
		private readonly sealer: Sealer
	) {
		this.file = path.join(dir, 'settings.json');
	}

	load(): Settings {
		let raw: Partial<FileShape>;
		try {
			raw = JSON.parse(fs.readFileSync(this.file, 'utf8')) as Partial<FileShape>;
		} catch {
			return { ...DEFAULTS };
		}
		const out = { ...DEFAULTS };
		if (typeof raw.launchAtLogin === 'boolean') out.launchAtLogin = raw.launchAtLogin;
		if (typeof raw.protocols === 'boolean') out.protocols = raw.protocols;
		if (typeof raw.hotkey === 'string') out.hotkey = raw.hotkey;
		if (typeof raw.server === 'string' && raw.server) {
			try {
				out.server = raw.sealed ? this.sealer.decryptString(Buffer.from(raw.server, 'base64')) : raw.server;
			} catch {
				// The key store changed (another user, a new system): ask again
				out.server = '';
			}
		}
		return out;
	}

	save(s: Settings): void {
		const sealed = !!s.server && this.sealer.isEncryptionAvailable();
		const shape: FileShape = {
			version: 1,
			server: sealed ? this.sealer.encryptString(s.server).toString('base64') : s.server,
			sealed,
			launchAtLogin: s.launchAtLogin,
			protocols: s.protocols,
			hotkey: s.hotkey
		};
		fs.mkdirSync(path.dirname(this.file), { recursive: true, mode: 0o700 });
		const tmp = `${this.file}.tmp`;
		fs.writeFileSync(tmp, JSON.stringify(shape, null, 2), { mode: 0o600 });
		fs.renameSync(tmp, this.file);
	}
}
