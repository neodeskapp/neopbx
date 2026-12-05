import { afterEach, describe, expect, test, vi } from 'vitest';
import { i18n } from '#lib/i18n/i18n.svelte.ts';
import { dropEarlySession, publicPage, startPublic } from '#lib/public/boot.svelte.ts';

// /console-boot.js (boot/console-boot.js) leaves the requests it started
// in window.__NEOPBX_BOOT__; the pages outside the console take them from
// there instead of asking again.
type BootWindow = { __NEOPBX_BOOT__?: Record<string, unknown> };
const w = window as unknown as BootWindow;

const ok = (body: unknown) => new Response(JSON.stringify(body), { status: 200 });

afterEach(() => {
	delete w.__NEOPBX_BOOT__;
	vi.unstubAllGlobals();
});

describe('the pages outside the console use what the boot script started', () => {
	test('a public page takes the early strings request', async () => {
		const fetchMock = vi.fn(() => Promise.resolve(ok({ from: 'fetch' })));
		vi.stubGlobal('fetch', fetchMock);
		w.__NEOPBX_BOOT__ = {
			lang: 'de',
			dir: 'ltr',
			strings_url: '/api/console/strings/de?v=1',
			strings: Promise.resolve(ok({ from: 'boot' }))
		};

		await startPublic();
		expect(fetchMock).not.toHaveBeenCalled();
		expect(publicPage.ready).toBe(true);
		expect(i18n.lang).toBe('de');
		expect(i18n.strings).toEqual({ from: 'boot' });
	});

	test('without the boot script a public page asks for the strings itself', async () => {
		const fetchMock = vi.fn(() => Promise.resolve(ok({ from: 'fetch' })));
		vi.stubGlobal('fetch', fetchMock);
		document.documentElement.lang = 'en';

		await startPublic();
		expect(fetchMock).toHaveBeenCalledWith('/api/console/strings/en', expect.anything());
		expect(i18n.strings).toEqual({ from: 'fetch' });
	});

	test('a public page ends the early session request', async () => {
		const text = vi.fn(() => Promise.resolve(''));
		w.__NEOPBX_BOOT__ = { session: Promise.resolve({ text } as unknown as Response) };

		dropEarlySession();
		await vi.waitFor(() => expect(text).toHaveBeenCalled());
		expect(w.__NEOPBX_BOOT__.session).toBeUndefined();
	});
});
