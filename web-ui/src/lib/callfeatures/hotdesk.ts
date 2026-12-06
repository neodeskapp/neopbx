/**
 * The logic of the hot desking page without a DOM: which devices can be
 * shared, the logout time rule and who is logged in.
 */
import type { DeviceChoice, HotDeskDevice } from '#lib/api/hotdesk.ts';

/** The kinds of devices that can be shared (a web caller or an app belongs to its person) */
export const SHAREABLE = new Set(['desk_phone', 'adapter', 'sip']);

/** The devices that can be shared and are not yet, by name */
export function shareable(
	devices: readonly DeviceChoice[],
	shared: readonly HotDeskDevice[]
): DeviceChoice[] {
	const taken = new Set(shared.map((d) => d.device_id));
	return devices
		.filter((d) => SHAREABLE.has(d.kind) && !taken.has(d.id))
		.sort((a, b) => a.name.localeCompare(b.name));
}

/** A logout time is HH:MM, or empty for none */
export function logoutTimeValid(value: string): boolean {
	return value === '' || /^([01][0-9]|2[0-3]):[0-5][0-9]$/.test(value);
}

/** Who is logged in at a phone, as one line; '' for nobody */
export function loggedInText(d: HotDeskDevice): string {
	if (!d.extension_id) return '';
	return d.extension_name ? `${d.extension_name} (${d.extension})` : d.extension;
}
