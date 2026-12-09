/**
 * Smart paste on the dial pad (lib/caller/clipboard.ts): a number on the
 * clipboard is offered only when the page may read it without asking; a
 * click on Paste reads it and keeps only the number.
 */
import { describe, expect, test, vi } from 'vitest';
import {
	canPaste,
	offeredNumber,
	readNumber,
	type ClipboardHost
} from '../../../src/lib/caller/clipboard.ts';

function host(text: string, state: string | 'throws'): ClipboardHost & { reads: () => number } {
	const readText = vi.fn(async () => text);
	return {
		clipboard: { readText },
		permissions: {
			query: async () => {
				if (state === 'throws') throw new TypeError('clipboard-read is not a permission here');
				return { state };
			}
		},
		reads: () => readText.mock.calls.length
	};
}

describe('smart paste', () => {
	test('a number on the clipboard is offered, written as one number', async () => {
		expect(await offeredNumber(host('+49 (0)30 231 25-000', 'granted'))).toBe('+493023125000');
		expect(await offeredNumber(host('tel:030-23125-417', 'granted'))).toBe('03023125417');
	});

	test('nothing is offered, and nothing read, while the browser would have to ask', async () => {
		for (const state of ['prompt', 'denied', 'throws']) {
			const h = host('030 23125 417', state);
			expect(await offeredNumber(h)).toBe('');
			expect(h.reads()).toBe(0);
		}
	});

	test('text that is no number is not offered', async () => {
		expect(await offeredNumber(host('Meeting at 3 with Lea', 'granted'))).toBe('');
		// A date or a single digit is written like a number, but is none to call
		for (const text of ['09.12.2026', '2026-12-09', '12/9/26', '1', '42'])
			expect(await offeredNumber(host(text, 'granted'))).toBe('');
		// The phone app's rules (#973): an extension or a sign-in code is not offered by itself
		for (const text of ['201', '482913']) expect(await offeredNumber(host(text, 'granted'))).toBe('');
	});

	test('Paste reads the clipboard on a click and keeps only the number', async () => {
		expect(await readNumber(host(' +49 30 23125 000 ', 'prompt'))).toBe('+493023125000');
		expect(await readNumber(host('no number here', 'prompt'))).toBeNull();
		expect(canPaste({})).toBe(false);
		expect(await readNumber({})).toBeNull();
	});
});
