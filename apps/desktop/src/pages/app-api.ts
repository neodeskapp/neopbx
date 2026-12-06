/** What the app's own pages get from pages-preload.ts, and the texts. */

export interface Texts {
	lang: string;
	dir: 'ltr' | 'rtl';
	texts: Record<string, string>;
}

export type CheckResult =
	| { ok: true; origin: string; version: string }
	| { ok: false; error: 'address' | 'unreachable' | 'not_neopbx' };

export interface AppSettings {
	server: string;
	launchAtLogin: boolean;
	protocols: boolean;
	hotkey: string;
	callPage: string;
	/** The shortcut reads the selection (Linux), not the clipboard */
	selection: boolean;
	version: string;
}

export interface RingingCall {
	call_id: string;
	number: string;
	name: string;
}

export interface AppApi {
	texts(): Promise<Texts>;
	check(address: string): Promise<CheckResult>;
	connect(origin: string): Promise<{ ok: boolean }>;
	settings(): Promise<AppSettings>;
	saveSettings(
		v: Partial<AppSettings>
	): Promise<{ ok: boolean; error?: string; hotkey?: string; callPage?: string }>;
	onRinging(listener: (calls: RingingCall[]) => void): void;
	callAction(a: { action: 'answer' | 'decline'; call_id: string }): void;
}

export const appApi = (window as unknown as { neopbxApp: AppApi }).neopbxApp;

/** Loads the texts, sets the page's language and direction, fills data-t elements; answers the translator. */
export async function setUpTexts(): Promise<(key: string, vars?: Record<string, string>) => string> {
	const { lang, dir, texts } = await appApi.texts();
	document.documentElement.lang = lang;
	document.documentElement.dir = dir;
	const t = (key: string, vars?: Record<string, string>) => {
		let s = texts[key] ?? key;
		for (const [k, v] of Object.entries(vars ?? {})) s = s.split(`{${k}}`).join(v);
		return s;
	};
	for (const el of document.querySelectorAll<HTMLElement>('[data-t]')) el.textContent = t(el.dataset.t!);
	return t;
}
