/**
 * The web caller's favourites are the BLF keys of its own web device
 * (PUT /api/devices/{id}/keys): the same model desk phones use, so a
 * person's favourites live on the server and follow them to every
 * browser.
 */

import type { DeviceKey, KeyInput } from '#lib/api/presence.ts';

/** The extensions the favourites show, in key order. */
export function favouriteIds(keys: readonly DeviceKey[]): string[] {
	return keys.filter((k) => k.kind === 'blf' && k.extension_id).map((k) => k.extension_id as string);
}

function asInput(k: DeviceKey): KeyInput {
	return { kind: k.kind, label: k.label, extension_id: k.extension_id, value: k.value, line: k.line };
}

/**
 * The keys after adding or removing a favourite: other keys stay as they
 * are, a new favourite goes last, and at most max keys are kept.
 */
export function toggleFavourite(
	keys: readonly DeviceKey[],
	extensionId: string,
	label: string,
	max: number
): KeyInput[] {
	const has = keys.some((k) => k.kind === 'blf' && k.extension_id === extensionId);
	const out = keys.filter((k) => !(k.kind === 'blf' && k.extension_id === extensionId)).map(asInput);
	if (!has && out.length < max)
		out.push({ kind: 'blf', label, extension_id: extensionId, value: '', line: 1 });
	return out;
}
