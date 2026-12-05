/** /api/accessibility: the signed-in account's own accessibility settings */

import * as v from 'valibot';
import { Ok, api } from './client.ts';

const Choice = v.picklist(['system', 'on', 'off']);

/** The saved settings as the API sends them (Accessibility in openapi.json) */
export const AccessibilitySaved = v.object({
	reduce_motion: Choice,
	more_contrast: Choice,
	underline_links: v.boolean(),
	readable_font: v.boolean(),
	no_single_key_shortcuts: v.boolean(),
	pause_live_updates: v.boolean()
});

/** Each setting's name in the API, which writes members in snake_case (API-NEEDS.md) */
const WIRE = {
	reduceMotion: 'reduce_motion',
	moreContrast: 'more_contrast',
	underlineLinks: 'underline_links',
	readableFont: 'readable_font',
	noSingleKeyShortcuts: 'no_single_key_shortcuts',
	pauseLiveUpdates: 'pause_live_updates'
} as const;

type Settings = Partial<Record<keyof typeof WIRE, unknown>>;

/** The settings as the API takes them */
export function toWire(settings: Settings): Record<string, unknown> {
	const out: Record<string, unknown> = {};
	for (const [key, wire] of Object.entries(WIRE)) out[wire] = settings[key as keyof typeof WIRE];
	return out;
}

/** The settings the API sent (the bootstrap's user.accessibility), with the console's names; null stays null */
export function fromWire(saved: unknown): Settings | null {
	if (!saved || typeof saved !== 'object') return null;
	const src = saved as Record<string, unknown>;
	const out: Settings = {};
	for (const [key, wire] of Object.entries(WIRE)) out[key as keyof typeof WIRE] = src[wire];
	return out;
}

/** Store the settings for the account */
export function saveAccessibility(settings: Settings): Promise<unknown> {
	return api(Ok, '/api/accessibility', { method: 'PUT', body: toWire(settings) });
}
