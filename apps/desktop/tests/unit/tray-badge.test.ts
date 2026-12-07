import { describe, expect, it } from 'vitest';
import { renderOverlayBadgeBitmap, renderTrayIconBitmap, trayDotColor } from '../../src/badge.ts';
import type { DesktopState } from '../../src/bridge.ts';
import type { PhoneSystem } from '../../src/systems.ts';
import {
	aggregateTrayState,
	badgeTotal,
	formatBadgeLabel,
	mergeRecentNumbers,
	trayStatus
} from '../../src/tray-model.ts';

const s1: PhoneSystem = {
	id: 's1',
	name: 'Fernhill IT',
	origin: 'https://one.example.com',
	partition: 'persist:neopbx-s1'
};
const s2: PhoneSystem = {
	id: 's2',
	name: 'Branch',
	origin: 'https://two.example.org',
	partition: 'persist:neopbx-s2'
};

describe('tray and badge models', () => {
	it('computes single-system unread state and multi-system aggregate state', () => {
		expect(
			trayStatus({ registration: 'registered', in_call: false, ringing: [], missed_calls: 2 })
		).toBe('unread');
		expect(
			trayStatus({ registration: 'registered', in_call: false, ringing: [], unread_chats: 1 })
		).toBe('unread');
		expect(
			trayStatus({ registration: 'registered', in_call: true, ringing: [], unread_voicemails: 4 })
		).toBe('in_call');

		const states = new Map<string, DesktopState | null>([
			['s1', { registration: 'registered', in_call: false, ringing: [], missed_calls: 1, unread_chats: 2 }],
			['s2', { registration: 'registered', in_call: false, ringing: [], unread_voicemails: 3 }]
		]);
		expect(badgeTotal(states.values())).toBe(6);
		expect(aggregateTrayState([s1, s2], states)).toEqual({
			status: 'unread',
			callSystemName: '',
			callSystemId: '',
			badgeCount: 6
		});

		states.set('s2', {
			registration: 'registered',
			in_call: false,
			ringing: [{ call_id: 'c1', number: '202', name: 'Lea Brandt' }],
			unread_voicemails: 3
		});
		expect(aggregateTrayState([s1, s2], states)).toEqual({
			status: 'ringing',
			callSystemName: 'Branch',
			callSystemId: 's2',
			badgeCount: 6
		});
	});

	it('formats dock badges and merges up to three unique recent numbers for redial', () => {
		expect(formatBadgeLabel(0)).toBe('');
		expect(formatBadgeLabel(5)).toBe('5');
		expect(formatBadgeLabel(120)).toBe('99+');

		expect(
			mergeRecentNumbers(
				[
					{ number: '202', name: 'Lea Brandt' },
					{ number: '+493023125417', name: 'Nordlicht' },
					{ number: '203', name: 'Lukas Meyer' }
				],
				[
					{ number: '+493023125234', name: '' },
					{ number: '202', name: 'Lea Brandt' }
				]
			)
		).toEqual([
			{ number: '+493023125234', name: '' },
			{ number: '202', name: 'Lea Brandt' },
			{ number: '+493023125417', name: 'Nordlicht' }
		]);
	});

	it('renders Windows taskbar overlay badges and tray state dots as BGRA bitmaps', () => {
		expect(renderOverlayBadgeBitmap(0)).toBeNull();
		const one = renderOverlayBadgeBitmap(3, 16);
		expect(one).toBeInstanceOf(Buffer);
		expect(one!.length).toBe(16 * 16 * 4);
		// Center has non-zero alpha pixels (red circle + white digit)
		const centerOffset = (8 * 16 + 8) * 4;
		expect(one![centerOffset + 3]).toBe(255);
		// Count > 9 renders "9+" without throwing
		const many = renderOverlayBadgeBitmap(42, 16);
		expect(many?.length).toBe(16 * 16 * 4);
		expect(many?.equals(one!)).toBe(false);

		// Tray icon dot: ready leaves base buffer untouched; ringing paints lime dot
		const base = Buffer.alloc(16 * 16 * 4);
		expect(trayDotColor('ready')).toBeNull();
		expect(renderTrayIconBitmap(base, 16, 16, 'ready').equals(base)).toBe(true);
		const ringing = renderTrayIconBitmap(base, 16, 16, 'ringing');
		expect(ringing.equals(base)).toBe(false);
		const unread = renderTrayIconBitmap(base, 16, 16, 'unread');
		expect(unread.equals(ringing)).toBe(false);
	});
});
