/**
 * /api/settings/appearance: Settings › Appearance (product name, footer,
 * the console's default theme, the theme in use, the accents), the
 * uploaded logos and favicon (/files/{kind}) and the admin's own themes
 * (/themes). Everything needs server.config. A palette that breaks the
 * console's contrast rule is refused with 422 contrast_too_low. Shapes as
 * in openapi.json (Appearance, AppearancePicture, Theme).
 */

import * as v from 'valibot';
import { Ok, api, wrapped } from './client.ts';

/** The colours of one theme an admin sets, #rrggbb */
export const ThemePalette = v.record(v.string(), v.string());
export type ThemePalette = v.InferOutput<typeof ThemePalette>;

export const Picture = v.object({
	kind: v.picklist(['logo', 'logo_dark', 'favicon']),
	content_type: v.string(),
	size_bytes: v.number(),
	url: v.string(),
	updated_at: v.string()
});
export type Picture = v.InferOutput<typeof Picture>;
export type PictureKind = Picture['kind'];

export const Theme = v.object({
	id: v.string(),
	name: v.string(),
	light: ThemePalette,
	dark: ThemePalette,
	created_at: v.string(),
	updated_at: v.string()
});
export type Theme = v.InferOutput<typeof Theme>;

export const Appearance = v.object({
	app_name: v.string(),
	app_description: v.string(),
	footer_text: v.string(),
	theme_mode: v.picklist(['light', 'dark', 'system']),
	theme_id: v.nullable(v.string()),
	accent_light: v.string(),
	accent_dark: v.string(),
	files: v.array(Picture),
	themes: v.array(Theme),
	builtin: v.object({ light: ThemePalette, dark: ThemePalette }),
	palettes: v.object({ light: v.record(v.string(), v.string()), dark: v.record(v.string(), v.string()) }),
	revision: v.string()
});
export type Appearance = v.InferOutput<typeof Appearance>;

export interface AppearanceChange {
	app_name?: string;
	app_description?: string;
	footer_text?: string;
	theme_mode?: string;
	/** '' for the built-in theme */
	theme_id?: string;
	accent_light?: string;
	accent_dark?: string;
}

export interface ThemeInput {
	name?: string;
	light?: ThemePalette;
	dark?: ThemePalette;
}

export function getAppearance(signal?: AbortSignal): Promise<Appearance> {
	return api(wrapped(Appearance), '/api/settings/appearance', { signal });
}

export function saveAppearance(body: AppearanceChange): Promise<Appearance> {
	return api(wrapped(Appearance), '/api/settings/appearance', { method: 'PATCH', body });
}

export function uploadPicture(kind: PictureKind, contentType: string, dataBase64: string): Promise<Picture> {
	return api(wrapped(Picture), `/api/settings/appearance/files/${kind}`, {
		method: 'PUT',
		body: { content_type: contentType, data_base64: dataBase64 }
	});
}

export function removePicture(kind: PictureKind): Promise<unknown> {
	return api(Ok, `/api/settings/appearance/files/${kind}`, { method: 'DELETE' });
}

export function createTheme(body: ThemeInput): Promise<Theme> {
	return api(wrapped(Theme), '/api/settings/appearance/themes', { method: 'POST', body });
}

export function updateTheme(id: string, body: ThemeInput): Promise<Theme> {
	return api(wrapped(Theme), `/api/settings/appearance/themes/${encodeURIComponent(id)}`, {
		method: 'PATCH',
		body
	});
}

export function deleteTheme(id: string): Promise<unknown> {
	return api(Ok, `/api/settings/appearance/themes/${encodeURIComponent(id)}`, { method: 'DELETE' });
}
