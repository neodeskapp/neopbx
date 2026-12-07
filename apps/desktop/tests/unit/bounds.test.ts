import { describe, expect, it } from 'vitest';
import { retryDelayMs, retrySecondsRemaining } from '../../src/backoff.ts';
import {
	clampToArea,
	defaultBounds,
	displayKey,
	readBounds,
	recordBounds,
	restoreBounds,
	type DisplayArea,
	type WindowBounds
} from '../../src/bounds.ts';

const primary: DisplayArea = { x: 0, y: 0, width: 1920, height: 1040 };
const secondary: DisplayArea = { x: 1920, y: 0, width: 2560, height: 1400 };

describe('window bounds per screen', () => {
	it('remembers bounds per display and clamps when a display is gone', () => {
		let saved: Record<string, WindowBounds> = {};
		saved = recordBounds(saved, primary, { x: 100, y: 80, width: 1000, height: 700, maximized: false });
		saved = recordBounds(saved, secondary, { x: 2100, y: 120, width: 1200, height: 800, maximized: true });

		expect(restoreBounds(saved, [primary, secondary], primary)).toEqual({
			x: 100,
			y: 80,
			width: 1000,
			height: 700,
			maximized: false
		});
		expect(restoreBounds(saved, [primary, secondary], secondary)).toEqual({
			x: 2100,
			y: 120,
			width: 1200,
			height: 800,
			maximized: true
		});

		// Only the secondary monitor was saved, then unplugged: falls back to centered on primary
		const onlySecond = { [displayKey(secondary)]: saved[displayKey(secondary)]! };
		expect(restoreBounds(onlySecond, [primary], primary)).toEqual(defaultBounds(primary));
	});

	it('clamps oversized and off-screen bounds inside the display work area', () => {
		const small: DisplayArea = { x: 0, y: 0, width: 800, height: 600 };
		expect(clampToArea({ x: -200, y: 500, width: 1200, height: 900, maximized: false }, small)).toEqual({
			x: 0,
			y: 0,
			width: 800,
			height: 600,
			maximized: false
		});
	});

	it('rejects malformed bounds values', () => {
		expect(readBounds(null)).toBeNull();
		expect(readBounds({ x: 0, y: 0, width: 100, height: 700 })).toBeNull();
		expect(readBounds({ x: Number.NaN, y: 0, width: 500, height: 700 })).toBeNull();
		expect(readBounds({ x: 10, y: 20, width: 900, height: 700, maximized: true })).toEqual({
			x: 10,
			y: 20,
			width: 900,
			height: 700,
			maximized: true
		});
	});
});

describe('reconnect backoff', () => {
	it('doubles from 2 s and caps at 30 s', () => {
		expect(retryDelayMs(0)).toBe(2_000);
		expect(retryDelayMs(1)).toBe(4_000);
		expect(retryDelayMs(2)).toBe(8_000);
		expect(retryDelayMs(3)).toBe(16_000);
		expect(retryDelayMs(4)).toBe(30_000);
		expect(retryDelayMs(9)).toBe(30_000);
		expect(retrySecondsRemaining(15_200, 10_000)).toBe(6);
		expect(retrySecondsRemaining(9_000, 10_000)).toBe(0);
	});
});
