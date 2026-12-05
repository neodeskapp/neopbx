/**
 * Settings › Appearance without DOM (unit tested): the page's values from
 * the server's answer and the changed ones back, the palettes the values
 * would show (for the contrast warnings while the admin picks), and the
 * checks of a picked file before it is sent. The server checks all of it
 * again.
 */

import type { Appearance, AppearanceChange, PictureKind, Theme, ThemePalette } from '#lib/api/appearance.ts';
import { check, derive, withAccent, type Problem, type ThemeName } from './contrast.ts';

export interface AppearanceValues {
	[field: string]: unknown;
	app_name: string;
	app_description: string;
	footer_text: string;
	theme_mode: string;
	/** '' for the built-in theme */
	theme_id: string;
	accent_light: string;
	accent_dark: string;
}

export const TEXT_LIMITS = { app_name: 50, app_description: 120, footer_text: 200 } as const;

export function appearanceValues(a: Appearance | null): AppearanceValues {
	return {
		app_name: a?.app_name ?? '',
		app_description: a?.app_description ?? '',
		footer_text: a?.footer_text ?? '',
		theme_mode: a?.theme_mode ?? 'system',
		theme_id: a?.theme_id ?? '',
		accent_light: a?.accent_light ?? '',
		accent_dark: a?.accent_dark ?? ''
	};
}

/** The request for the changed fields only */
export function appearanceChange(v: AppearanceValues, changed: readonly string[]): AppearanceChange {
	const out: AppearanceChange = {};
	for (const f of Object.keys(v) as (keyof AppearanceValues & string)[])
		if (changed.includes(f)) (out as Record<string, string>)[f] = String(v[f]).trim();
	return out;
}

/** The editable colours of the theme the values name: the admin's, else the built-in */
export function baseColors(a: Appearance, themeId: string): { light: ThemePalette; dark: ThemePalette } {
	const own = themeId ? a.themes.find((t) => t.id === themeId) : undefined;
	return own ? { light: own.light, dark: own.dark } : a.builtin;
}

/** The contrast problems of what the values would show, both themes */
export function previewProblems(a: Appearance, v: AppearanceValues): Problem[] {
	const base = baseColors(a, v.theme_id);
	const one = (theme: ThemeName, accent: string) =>
		check(theme, withAccent(derive(base[theme], theme === 'dark'), accent, theme === 'dark'));
	return [...one('light', v.accent_light), ...one('dark', v.accent_dark)];
}

/** The problems of the two palettes of a theme being edited */
export function themeProblems(light: ThemePalette, dark: ThemePalette): Problem[] {
	return [...check('light', derive(light, false)), ...check('dark', derive(dark, true))];
}

/** The theme a new one starts from: the colours of the one in use */
export function startColors(a: Appearance, themeId: string): { light: ThemePalette; dark: ThemePalette } {
	const base = baseColors(a, themeId);
	return { light: { ...base.light }, dark: { ...base.dark } };
}

/** A name for a copy that no theme has: "Fernhill (2)" */
export function freeName(name: string, themes: readonly Theme[]): string {
	const taken = new Set(themes.map((t) => t.name.toLowerCase()));
	if (!taken.has(name.toLowerCase())) return name;
	for (let n = 2; ; n++) if (!taken.has(`${name} (${n})`.toLowerCase())) return `${name} (${n})`;
}

/** The types and largest size of each picture, as the server takes them */
export const PICTURE_TYPES: Readonly<Record<PictureKind, readonly string[]>> = {
	logo: ['image/svg+xml', 'image/png', 'image/jpeg', 'image/webp'],
	logo_dark: ['image/svg+xml', 'image/png', 'image/jpeg', 'image/webp'],
	favicon: ['image/svg+xml', 'image/png']
};
export const PICTURE_MAX_BYTES: Readonly<Record<PictureKind, number>> = {
	logo: 512 * 1024,
	logo_dark: 512 * 1024,
	favicon: 128 * 1024
};

/** Why a picked file cannot be sent ('type', 'size') or '' */
export function pictureProblem(
	kind: PictureKind,
	file: { type: string; size: number }
): '' | 'type' | 'size' {
	if (!PICTURE_TYPES[kind].includes(file.type)) return 'type';
	if (file.size > PICTURE_MAX_BYTES[kind]) return 'size';
	return '';
}

/** A file's bytes as base64, for the upload's JSON body */
export async function toBase64(file: Blob): Promise<string> {
	const bytes = new Uint8Array(await file.arrayBuffer());
	let text = '';
	for (let i = 0; i < bytes.length; i += 0x8000)
		text += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
	return btoa(text);
}
