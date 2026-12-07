import { describe, expect, it } from 'vitest';
import { isMiniRequest, miniBounds, MINI_HEIGHT, MINI_WIDTH, readPoint } from '../../src/mini.ts';

const screenA = { x: 0, y: 0, width: 1920, height: 1040 };
const screenB = { x: 1920, y: 0, width: 1280, height: 1024 };

describe('the mini window', () => {
	it('is only the main window’s own blank window of that name', () => {
		expect(isMiniRequest('about:blank', 'neopbx-mini', true)).toBe(true);
		expect(isMiniRequest('', 'neopbx-mini', true)).toBe(true);
		expect(isMiniRequest('https://example.com/', 'neopbx-mini', true)).toBe(false);
		expect(isMiniRequest('about:blank', 'other', true)).toBe(false);
		expect(isMiniRequest('about:blank', 'neopbx-mini', false)).toBe(false);
	});

	it('opens at the bottom corner of the main screen, 320 by 120', () => {
		expect(miniBounds(null, [screenA], screenA)).toEqual({
			x: 1920 - MINI_WIDTH - 16,
			y: 1040 - MINI_HEIGHT - 16,
			width: 320,
			height: 120
		});
		expect(miniBounds(null, [screenA], screenA, true).x).toBe(16);
	});

	it('opens where it was moved to, also on a second screen, while that place still exists', () => {
		expect(miniBounds({ x: 2000, y: 40 }, [screenA, screenB], screenA)).toMatchObject({ x: 2000, y: 40 });
		// The second screen is gone: back to the corner
		expect(miniBounds({ x: 2000, y: 40 }, [screenA], screenA)).toMatchObject({ x: 1584, y: 904 });
		// Half off the screen
		expect(miniBounds({ x: 1800, y: 40 }, [screenA], screenA)).toMatchObject({ x: 1584 });
	});

	it('remembers only whole numbers', () => {
		expect(readPoint({ x: 10, y: 20 })).toEqual({ x: 10, y: 20 });
		expect(readPoint({ x: 1.5, y: 2 })).toBeNull();
		expect(readPoint({ x: '1', y: 2 })).toBeNull();
		expect(readPoint(null)).toBeNull();
	});
});
