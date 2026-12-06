/**
 * Settings › Fax as the page edits it (no DOM, unit tested): the values of
 * GET /api/fax/settings with the largest file in MB, and the change PATCH
 * takes for the fields that changed.
 */

import type { FaxSettings } from '#lib/api/fax.ts';

export const FAX_RATES = [2400, 4800, 7200, 9600, 12000, 14400] as const;

const MB = 1_000_000;

export interface FaxValues {
	[field: string]: unknown;
	ecm: boolean;
	t38: boolean;
	adapter_t38: boolean;
	min_rate_bps: number;
	max_rate_bps: number;
	resolution: 'fine' | 'normal';
	attempts: number;
	retry_minutes: number;
	max_upload_mb: number;
	max_pages: number;
	cover_template: string;
	detect_seconds: number;
	retention_days: number;
}

/** The page's values from the settings; null gives the server's defaults */
export function faxValues(s: FaxSettings | null): FaxValues {
	return {
		ecm: s?.ecm ?? true,
		t38: s?.t38 ?? true,
		adapter_t38: s?.adapter_t38 ?? true,
		min_rate_bps: s?.min_rate_bps ?? 2400,
		max_rate_bps: s?.max_rate_bps ?? 14400,
		resolution: s?.resolution ?? 'fine',
		attempts: s?.attempts ?? 3,
		retry_minutes: s?.retry_minutes ?? 5,
		max_upload_mb: Math.round((s?.max_upload_bytes ?? 20 * MB) / MB),
		max_pages: s?.max_pages ?? 50,
		cover_template: s?.cover_template ?? '',
		detect_seconds: s?.detect_seconds ?? 5,
		retention_days: s?.retention_days ?? 365
	};
}

/** The body of PATCH /api/fax/settings for the fields that changed */
export function faxChange(v: FaxValues, fields: readonly (keyof FaxValues)[]): Partial<FaxSettings> {
	const out: Partial<FaxSettings> = {};
	for (const f of fields) {
		if (f === 'max_upload_mb') out.max_upload_bytes = Math.round(v.max_upload_mb) * MB;
		else (out as Record<string, unknown>)[f] = v[f];
	}
	return out;
}
