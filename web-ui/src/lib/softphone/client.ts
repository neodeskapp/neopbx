/**
 * Who asks for the web caller's credentials (docs/own-devices.md). Every
 * browser, desktop app install and phone app is a device of its own on
 * the server: the client keeps a random id and sends it with each request,
 * so the server hands it its own device and login. The id lives in this
 * browser's storage; a browser without storage gets a new one per page,
 * which the server counts as a new device.
 */

import { desktopBridge } from '#lib/desktop/bridge.ts';
import { readPref, writePref } from '#lib/util/storage.ts';

/** The storage key of the client's id. */
export const CLIENT_ID_KEY = 'neopbx_client_id';

export interface ClientIdentity {
	client_id: string;
	client_kind: 'web' | 'desktop' | 'mobile';
	/** Helps name a new device; a browser sends none and the server reads its User-Agent. */
	client_name?: string;
}

const ID = /^[A-Za-z0-9_-]{16,64}$/;

/** 32 random characters a client id may hold. */
export function newClientId(
	random: (n: number) => Uint8Array = (n) => crypto.getRandomValues(new Uint8Array(n))
): string {
	const abc = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-';
	return [...random(32)].map((b) => abc[b % 64]).join('');
}

/** This client: its kept id, made once, and whether it is the desktop app. */
export function clientIdentity(
	read: (key: string) => string | null = readPref,
	write: (key: string, v: string) => void = writePref,
	bridge: { deviceName?: string } | null = desktopBridge(),
	makeId: () => string = () => newClientId()
): ClientIdentity {
	let id = read(CLIENT_ID_KEY);
	if (!id || !ID.test(id)) {
		id = makeId();
		write(CLIENT_ID_KEY, id);
	}
	if (bridge) {
		const name = typeof bridge.deviceName === 'string' ? bridge.deviceName.slice(0, 40) : '';
		return name
			? { client_id: id, client_kind: 'desktop', client_name: name }
			: { client_id: id, client_kind: 'desktop' };
	}
	return { client_id: id, client_kind: 'web' };
}
