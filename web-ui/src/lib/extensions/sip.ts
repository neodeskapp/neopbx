/**
 * How a device is set up by hand, from the answer that carries its
 * password (DeviceSecret), and the numbers of "Add several". Pure, unit
 * tested.
 */

import type { DeviceSecret, NewExtension } from '#lib/api/extensions.ts';

/** host:port for the settings of a phone, with brackets around an IPv6 address */
export function serverAddress(s: Pick<DeviceSecret, 'sip_server' | 'sip_port'>): string {
	const host = s.sip_server.includes(':') ? `[${s.sip_server}]` : s.sip_server;
	return s.sip_port ? `${host}:${s.sip_port}` : host;
}

/**
 * The account as a SIP URI with the password in it, for the QR code a
 * softphone scans: sip:dev-12:<password>@pbx.example.com:5060;transport=udp.
 * Softphones that read account QR codes take the user, password, server,
 * port and transport from it; the user name is also the auth name.
 */
export function softphoneUri(s: DeviceSecret): string {
	const enc = (v: string) => encodeURIComponent(v);
	return `sip:${enc(s.sip_username)}:${enc(s.sip_password)}@${serverAddress(s)};transport=${s.transport}`;
}

/** The largest number of extensions "Add several" makes at once */
export const MAX_SEVERAL = 100;

/**
 * The extensions of "Add several": count numbers from start, each named
 * with the pattern, where {number} stands for its number. null when start
 * is no number or count is out of 1 to MAX_SEVERAL. Numbers keep the
 * length of start ("0100" goes on "0101"), so the server's checks decide
 * on them as typed.
 */
export function severalItems(
	start: string,
	count: number,
	pattern: string,
	fields: Omit<NewExtension, 'number' | 'name'>
): NewExtension[] | null {
	const from = start.trim();
	if (!/^\d{1,8}$/.test(from) || !Number.isInteger(count) || count < 1 || count > MAX_SEVERAL) return null;
	const first = Number(from);
	const out: NewExtension[] = [];
	for (let i = 0; i < count; i++) {
		const number = String(first + i).padStart(from.length, '0');
		out.push({ ...fields, number, name: pattern.replaceAll('{number}', number).trim() || number });
	}
	return out;
}
