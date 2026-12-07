/**
 * Tracks network connectivity and interface changes so the desktop app can
 * inform web callers right away when Wi-Fi, Ethernet or VPN changes.
 */

import type { NetworkInterfaceInfo } from 'node:os';

export type NetworkMap = NodeJS.Dict<NetworkInterfaceInfo[]>;

/** Stable sorted fingerprint of active non-internal network interfaces. */
export function networkFingerprint(interfaces: NetworkMap): string {
	const parts: string[] = [];
	for (const [name, list] of Object.entries(interfaces)) {
		if (!list) continue;
		for (const info of list) {
			if (info.internal) continue;
			parts.push(`${name}:${info.family}:${info.address}`);
		}
	}
	parts.sort();
	return parts.join('|');
}

/** Whether at least one non-internal interface has an address. */
export function hasExternalNetwork(interfaces: NetworkMap): boolean {
	for (const list of Object.values(interfaces)) {
		if (!list) continue;
		if (list.some((i) => !i.internal)) return true;
	}
	return false;
}
