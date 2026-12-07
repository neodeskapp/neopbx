import type { NetworkInterfaceInfoIPv4 } from 'node:os';
import { describe, expect, it } from 'vitest';
import { hasExternalNetwork, networkFingerprint, type NetworkMap } from '../../src/network.ts';

const iface = (address: string, internal = false): NetworkInterfaceInfoIPv4 => ({
	address,
	netmask: '255.255.255.0',
	family: 'IPv4',
	mac: '00:00:00:00:00:00',
	internal,
	cidr: `${address}/24`
});

describe('network change detection', () => {
	it('ignores loopback interfaces and changes fingerprint when IP or interface changes', () => {
		const loopbackOnly: NetworkMap = { lo: [iface('127.0.0.1', true)] };
		expect(hasExternalNetwork(loopbackOnly)).toBe(false);
		expect(networkFingerprint(loopbackOnly)).toBe('');

		const wifi: NetworkMap = { lo: [iface('127.0.0.1', true)], wlan0: [iface('192.0.2.10')] };
		const ethernet: NetworkMap = { lo: [iface('127.0.0.1', true)], eth0: [iface('198.51.100.20')] };
		expect(hasExternalNetwork(wifi)).toBe(true);
		expect(networkFingerprint(wifi)).not.toBe(networkFingerprint(ethernet));
	});
});
