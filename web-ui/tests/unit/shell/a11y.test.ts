import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import {
	DEFAULTS,
	STORAGE_KEY,
	a11y,
	applies,
	applyAccountA11y,
	applyToRoot,
	initA11y,
	leaveAccountA11y,
	load,
	sanitize,
	setA11y
} from '../../../src/lib/shell/a11y.svelte.ts';
import { liveUpdates } from '../../../src/lib/state/live-updates.svelte.ts';
import { announcer, resetAnnouncer } from '../../../src/lib/ui/announce.svelte.ts';
import { toast } from '../../../src/lib/ui/toasts.svelte.ts';
import { writePref } from '../../../src/lib/util/storage.ts';

const root = document.documentElement;

/** The system's answers to the media queries the settings follow */
let system: Record<string, boolean> = {};
function stubSystem(answers: Record<string, boolean>) {
	system = answers;
	vi.stubGlobal('matchMedia', (query: string) => ({
		matches: system[query] ?? false,
		media: query,
		addEventListener: () => {},
		removeEventListener: () => {}
	}));
}

beforeEach(() => {
	localStorage.clear();
	// storage.ts keeps a copy for blocked storage too
	writePref(STORAGE_KEY, null);
	stubSystem({});
	leaveAccountA11y();
	a11y.settings = { ...DEFAULTS };
	applyToRoot(a11y.settings);
	resetAnnouncer();
});
afterEach(() => {
	vi.unstubAllGlobals();
	vi.useRealTimers();
});

describe('the settings', () => {
	test('six options; motion and contrast follow the system, the rest is off', () => {
		expect(STORAGE_KEY).toBe('neopbx_accessibility');
		expect(DEFAULTS).toEqual({
			reduceMotion: 'system',
			moreContrast: 'system',
			underlineLinks: false,
			readableFont: false,
			noSingleKeyShortcuts: false,
			pauseLiveUpdates: false
		});
		expect(sanitize(null)).toEqual(DEFAULTS);
		expect(
			sanitize({ reduceMotion: 'sometimes', moreContrast: 'off', readableFont: 'yes', fontScale: 140 })
		).toEqual({ ...DEFAULTS, moreContrast: 'off' });
	});

	test('"Follow system" takes the system setting, "On" and "Off" override it', () => {
		stubSystem({ '(prefers-reduced-motion: reduce)': true, '(prefers-contrast: more)': false });
		expect(applies(DEFAULTS, 'reduceMotion')).toBe(true);
		expect(applies({ ...DEFAULTS, reduceMotion: 'off' }, 'reduceMotion')).toBe(false);
		expect(applies(DEFAULTS, 'moreContrast')).toBe(false);
		expect(applies({ ...DEFAULTS, moreContrast: 'on' }, 'moreContrast')).toBe(true);
	});

	test('<html> gets what applies now', () => {
		stubSystem({ '(prefers-contrast: more)': true });
		applyToRoot({ ...DEFAULTS, reduceMotion: 'on', underlineLinks: true });
		expect(root.dataset.a11yReduceMotion).toBe('true');
		expect(root.dataset.a11yMoreContrast).toBe('true');
		expect(root.dataset.a11yUnderlineLinks).toBe('true');
		expect(root.dataset.a11yReadableFont).toBe('false');
		applyToRoot({ ...DEFAULTS, moreContrast: 'off', readableFont: true });
		expect(root.dataset.a11yReduceMotion).toBe('false');
		expect(root.dataset.a11yMoreContrast).toBe('false');
		expect(root.dataset.a11yReadableFont).toBe('true');
	});

	test('Pause live updates pauses the pollers', () => {
		applyToRoot({ ...DEFAULTS, pauseLiveUpdates: true });
		expect(liveUpdates.paused).toBe(true);
		applyToRoot(DEFAULTS);
		expect(liveUpdates.paused).toBe(false);
	});
});

describe('the browser copy', () => {
	test('load reads the stored copy; nothing or junk stored gives the defaults', () => {
		expect(load()).toEqual(DEFAULTS);
		localStorage.setItem(STORAGE_KEY, JSON.stringify({ reduceMotion: 'on', underlineLinks: true, x: 1 }));
		expect(load()).toEqual({ ...DEFAULTS, reduceMotion: 'on', underlineLinks: true });
		localStorage.setItem(STORAGE_KEY, '{broken');
		expect(load()).toEqual(DEFAULTS);
	});

	test('start applies the stored copy', () => {
		localStorage.setItem(STORAGE_KEY, JSON.stringify({ ...DEFAULTS, readableFont: true }));
		initA11y();
		expect(a11y.settings.readableFont).toBe(true);
		expect(root.dataset.a11yReadableFont).toBe('true');
	});
});

describe('saving a change', () => {
	test('signed out: kept in this browser and announced', async () => {
		vi.useFakeTimers();
		const fetchMock = vi.fn();
		vi.stubGlobal('fetch', fetchMock);
		expect(await setA11y('underlineLinks', true)).toBe(true);
		expect(fetchMock).not.toHaveBeenCalled();
		expect(JSON.parse(localStorage.getItem(STORAGE_KEY)!).underlineLinks).toBe(true);
		expect(root.dataset.a11yUnderlineLinks).toBe('true');
		await vi.advanceTimersByTimeAsync(200);
		expect(announcer.polite).toBe('accessibility.saved');
	});

	test('signed in: saved for the account, the whole set', async () => {
		vi.useFakeTimers();
		applyAccountA11y(null);
		const fetchMock = vi.fn(async () => Response.json({ success: true, data: {} }));
		vi.stubGlobal('fetch', fetchMock);
		expect(await setA11y('moreContrast', 'on')).toBe(true);
		const [url, init] = fetchMock.mock.calls[0] as unknown as [string, RequestInit];
		expect(url).toBe('/api/accessibility');
		expect(init.method).toBe('PUT');
		// The API writes members in snake_case
		expect(JSON.parse(String(init.body))).toEqual({
			reduce_motion: 'system',
			more_contrast: 'on',
			underline_links: false,
			readable_font: false,
			no_single_key_shortcuts: false,
			pause_live_updates: false
		});
		await vi.advanceTimersByTimeAsync(200);
		expect(announcer.polite).toBe('accessibility.saved');
	});

	test('a refused save brings the old value back and says so', async () => {
		vi.useFakeTimers();
		applyAccountA11y(null);
		vi.stubGlobal(
			'fetch',
			vi.fn(async () => Response.json({ success: false, error: 'no' }, { status: 500 }))
		);
		const error = vi.spyOn(toast, 'error');
		expect(await setA11y('readableFont', true)).toBe(false);
		expect(a11y.settings.readableFont).toBe(false);
		expect(root.dataset.a11yReadableFont).toBe('false');
		expect(JSON.parse(localStorage.getItem(STORAGE_KEY)!).readableFont).toBe(false);
		expect(error).toHaveBeenCalledWith('accessibility.save_failed');
		await vi.advanceTimersByTimeAsync(200);
		expect(announcer.polite).not.toBe('accessibility.saved');
		error.mockRestore();
	});
});

describe('after sign-in', () => {
	test("the account's settings win and replace the browser's copy", () => {
		localStorage.setItem(STORAGE_KEY, JSON.stringify({ ...DEFAULTS, underlineLinks: true }));
		initA11y();
		applyAccountA11y({
			reduce_motion: 'system',
			more_contrast: 'system',
			underline_links: false,
			readable_font: true,
			no_single_key_shortcuts: false,
			pause_live_updates: true
		});
		expect(a11y.settings).toEqual({ ...DEFAULTS, readableFont: true, pauseLiveUpdates: true });
		expect(root.dataset.a11yUnderlineLinks).toBe('false');
		expect(JSON.parse(localStorage.getItem(STORAGE_KEY)!)).toEqual({
			...DEFAULTS,
			readableFont: true,
			pauseLiveUpdates: true
		});
	});

	test('an account that never saved keeps the copy', () => {
		localStorage.setItem(STORAGE_KEY, JSON.stringify({ ...DEFAULTS, underlineLinks: true }));
		initA11y();
		applyAccountA11y(null);
		expect(a11y.settings.underlineLinks).toBe(true);
		expect(a11y.account).toBe(true);
	});
});
