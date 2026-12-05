/**
 * Per-browser preferences in localStorage. Never tokens or secrets.
 * Storage can be blocked (private windows, policies), so every access is
 * wrapped and falls back to a value kept for this page only.
 */

const memory = new Map<string, string>();

export function readPref(key: string): string | null {
	try {
		const v = window.localStorage.getItem(key);
		return v ?? memory.get(key) ?? null;
	} catch {
		return memory.get(key) ?? null;
	}
}

export function writePref(key: string, value: string | null): void {
	if (value === null) memory.delete(key);
	else memory.set(key, value);
	try {
		if (value === null) window.localStorage.removeItem(key);
		else window.localStorage.setItem(key, value);
	} catch {
		/* kept for this page only */
	}
}

export function readJsonPref<T>(key: string, fallback: T): T {
	const raw = readPref(key);
	if (!raw) return fallback;
	try {
		return JSON.parse(raw) as T;
	} catch {
		return fallback;
	}
}

export function writeJsonPref(key: string, value: unknown): void {
	writePref(key, JSON.stringify(value));
}

/** Keys the console uses. /console-boot.js reads a11y and sidebarWidth with the same names. The theme is the account's (PATCH /api/me), not the browser's. */
export const PREF = {
	a11y: 'neopbx_accessibility',
	sidebarWidth: 'neopbx_sidebar_width',
	lang: 'neopbx_lang',
	presence: 'neopbx_my_presence'
} as const;
