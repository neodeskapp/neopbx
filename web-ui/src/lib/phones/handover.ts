/**
 * A new phone set up by hand comes with its SIP password once, in the
 * answer that made its device. The add sheet hands it to the phone's
 * by-hand page, which shows it and forgets it; nothing is stored.
 */
import type { DeviceSecret } from '#lib/api/extensions.ts';

let pending: DeviceSecret | null = null;

export function handOver(secret: DeviceSecret): void {
	pending = secret;
}

/** The password of the device just made, once; null for any other */
export function takeOver(deviceId: string): DeviceSecret | null {
	if (!pending || pending.id !== deviceId) return null;
	const s = pending;
	pending = null;
	return s;
}
