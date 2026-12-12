/**
 * Reading a fax before it goes (#1214): a page of the preview opens large,
 * the large pages are asked once at the viewer's width (the fax's 1728 px
 * at most), moving through them asks nothing, closing loses nothing, and
 * a change of the fields drops the large pages that no longer fit them.
 */
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { FaxSend } from '../../../src/lib/fax/send.svelte.ts';
import { FaxStore } from '../../../src/lib/fax/store.svelte.ts';
import { setStrings } from '#lib/i18n/i18n.svelte.ts';

type Strings = Parameters<typeof setStrings>[2];

let previews: number[];

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	previews = [];
	vi.stubGlobal(
		'fetch',
		vi.fn(async (url: string, init?: RequestInit) => {
			const json = (data: unknown) =>
				new Response(JSON.stringify({ success: true, data }), {
					headers: { 'content-type': 'application/json' }
				});
			if (String(url).includes('/api/fax/limits'))
				return json({
					max_upload_bytes: 20_000_000,
					max_pages: 50,
					pdf: true,
					types: [],
					cover_placeholders: [],
					forward: 'any',
					forward_domains: [],
					forward_addresses: 5
				});
			const width = Number((init?.body as FormData).get('width'));
			previews.push(width);
			return json({
				pages: 3,
				width,
				images: ['a', 'b', 'c'].map((p) => `data:image/png;base64,${p}${width}`)
			});
		})
	);
});

afterEach(() => vi.unstubAllGlobals());

function writing(): FaxSend {
	const send = new FaxSend(
		{
			number: '03023125951',
			name: '',
			boxId: '2',
			files: [new File(['x'], 'one.png', { type: 'image/png' })]
		},
		new FaxStore({ mine: true })
	);
	send.preview = { pages: 3, width: 640, images: ['s1', 's2', 's3'] };
	return send;
}

describe('a page of a fax being written, opened large', () => {
	test('asks the large pages once, at the viewer width, and not again while moving or reopening', async () => {
		const send = await writing();
		send.openPage(2, 1200);
		expect(send.viewing).toBe(2);
		await vi.waitFor(() => expect(send.large).not.toBeNull());
		expect(previews.filter((w) => w > 640)).toEqual([1200]);
		expect(send.large?.[1]).toBe('data:image/png;base64,b1200');
		send.closePage();
		expect(send.viewing).toBeNull();
		send.openPage(3, 900);
		await send.loadLarge(1100);
		expect(previews.filter((w) => w > 640)).toEqual([1200]);
		send.stop();
	});

	test('draws at most at the fax width, and at least at the preview width', () => {
		expect(FaxSend.largeWidth(3000)).toBe(1728);
		expect(FaxSend.largeWidth(300)).toBe(640);
		expect(FaxSend.largeWidth(1000.4)).toBe(1000);
	});

	test('a change of the fields drops the large pages', async () => {
		const send = await writing();
		send.openPage(1, 1200);
		await vi.waitFor(() => expect(send.large).not.toBeNull());
		// The same fields again keep them; another number drops them
		await send.refresh();
		expect(send.large).not.toBeNull();
		send.to = '030 23125952';
		send.contact = null;
		await send.refresh();
		expect(send.large).toBeNull();
		send.stop();
	});
});
