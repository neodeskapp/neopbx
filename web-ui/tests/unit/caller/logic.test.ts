/**
 * The caller's pure parts: how numbers are written, the typed number's
 * size steps, the keyboard map, the dial pad's matches, call quality,
 * initials and presence marks, the address of each tab, the layouts by
 * width, the search and the call views.
 */
import { beforeEach, describe, expect, test } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import type { PhonebookEntry } from '../../../src/lib/api/phonebook.ts';
import type { PresenceEntry } from '../../../src/lib/api/presence.ts';
import { pickStep, stepByLength } from '../../../src/lib/caller/fit.ts';
import { HANGUP_CONFIRM_MS, keyAction, type KeyState } from '../../../src/lib/caller/keyboard.ts';
import { dialMatches, t9 } from '../../../src/lib/caller/matches.ts';
import { miniKind } from '../../../src/lib/caller/mini.ts';
import { initials, presenceOf, statusMark } from '../../../src/lib/caller/people.ts';
import { qualityLevel, weakReason } from '../../../src/lib/caller/quality.ts';
import { searchAll } from '../../../src/lib/caller/search.ts';
import { tabOf } from '../../../src/lib/caller/tabs.ts';
import { layoutFor } from '../../../src/lib/caller/viewport.svelte.ts';
import { callView, inSentence, ringingView, type ViewContext } from '../../../src/lib/caller/views.ts';
import { formatClock, formatPhone } from '../../../src/lib/i18n/format.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import type { CallSnapshot } from '../../../src/lib/softphone/types.ts';
import type { HistoryRow } from '../../../src/lib/webcaller/history.ts';

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => setStrings('en', 'ltr', en as unknown as Strings));

function colleague(over: Partial<PresenceEntry>): PresenceEntry {
	return {
		extension_id: '1',
		number: '201',
		name: 'Jonas Weber',
		department_id: '1',
		status: 'available',
		status_message: '',
		line: 'idle',
		ringing: false,
		devices_online: 1,
		changed_at: '2026-12-07T09:00:00.000Z',
		...over
	} as PresenceEntry;
}

function entry(over: Partial<PhonebookEntry>): PhonebookEntry {
	return {
		id: '9',
		scope: 'company',
		first_name: '',
		last_name: '',
		display_name: 'Praxis Dr. Albrecht',
		company: '',
		email: '',
		numbers: [{ kind: 'work', number: '+493023125234' }],
		...over
	} as unknown as PhonebookEntry;
}

describe('phone numbers', () => {
	test('are written with one space between groups, German numbers with their area code', () => {
		expect(formatPhone('+493023125417')).toBe('+49 30 23125 417');
		expect(formatPhone('03023125417')).toBe('030 23125 417');
		expect(formatPhone('030 23125 234')).toBe('030 23125 234');
		expect(formatPhone('0049 30 23125417')).toBe('+49 30 23125 417');
		expect(formatPhone('+49 (0)30 23125 417')).toBe('+49 30 23125 417');
		expect(formatPhone('051211234567')).toBe('05121 1234 567');
		expect(formatPhone('+491701234567')).toBe('+49 170 1234 567');
	});

	test('extensions, short numbers and codes stay plain; other countries get groups of three', () => {
		expect(formatPhone('202')).toBe('202');
		expect(formatPhone('*20*202')).toBe('*20*202');
		expect(formatPhone('Lea')).toBe('Lea');
		expect(formatPhone('+33612345678')).toBe('+33 612 345 678');
		expect(formatPhone('+12025550123')).toBe('+1 202 555 0123');
	});

	test('lengths and timers have two-digit minutes in the caller', () => {
		expect(formatClock(198, { pad: true })).toBe('03:18');
		expect(formatClock(198)).toBe('3:18');
		expect(formatClock(3723, { pad: true })).toBe('1:02:03');
	});
});

describe('the typed number', () => {
	test('steps down from 44 to 32 to 24 px, the first step that fits wins', () => {
		const width = { 6: 400, 5: 290, 4: 220 } as const;
		expect(pickStep((s) => width[s], 420)).toBe(6);
		expect(pickStep((s) => width[s], 300)).toBe(5);
		expect(pickStep((s) => width[s], 230)).toBe(4);
		// Nothing fits: the smallest step, never a wrap
		expect(pickStep((s) => width[s], 100)).toBe(4);
	});

	test('without layout it steps by length', () => {
		expect(stepByLength('030 23125')).toBe(6);
		expect(stepByLength('030 23125 417')).toBe(5);
		expect(stepByLength('+49 30 23125 417 99')).toBe(4);
	});
});

describe('the keyboard map', () => {
	const idle: KeyState = {
		desktop: true,
		layer: false,
		typing: false,
		onButton: false,
		ringing: false,
		inCall: false,
		dialing: true,
		hasNumber: false,
		escapeAt: 0,
		now: 10_000
	};
	const key = (k: string, s: Partial<KeyState> = {}, mods: Partial<{ ctrl: boolean; meta: boolean }> = {}) =>
		keyAction({ key: k, ctrl: !!mods.ctrl, meta: !!mods.meta, alt: false }, { ...idle, ...s });

	test('digits dial, Backspace deletes, Enter calls the best match once something is typed', () => {
		expect(key('5')).toEqual({ do: 'digit', key: '5' });
		expect(key('#')).toEqual({ do: 'digit', key: '#' });
		expect(key('Backspace')).toEqual({ do: 'erase' });
		expect(key('Enter')).toEqual({ do: 'none' });
		expect(key('Enter', { hasNumber: true })).toEqual({ do: 'call' });
		expect(key('Enter', { hasNumber: true, onButton: true })).toEqual({ do: 'none' });
	});

	test('letters search on the desktop only; nothing reaches the pad while a field has the focus', () => {
		expect(key('l')).toEqual({ do: 'letter', key: 'l' });
		expect(key('l', { desktop: false })).toEqual({ do: 'none' });
		expect(key('5', { typing: true })).toEqual({ do: 'none' });
		expect(key('5', { dialing: false })).toEqual({ do: 'none' });
	});

	test('Ctrl+K and Cmd+K open the search on the desktop', () => {
		expect(key('k', {}, { ctrl: true })).toEqual({ do: 'search' });
		expect(key('K', {}, { meta: true })).toEqual({ do: 'search' });
		expect(key('k', { desktop: false }, { ctrl: true })).toEqual({ do: 'none' });
	});

	test('in a call M mutes, H holds and digits send tones on the desktop', () => {
		const call = { inCall: true };
		expect(key('m', call)).toEqual({ do: 'mute' });
		expect(key('H', call)).toEqual({ do: 'hold' });
		expect(key('3', call)).toEqual({ do: 'tone', key: '3' });
		expect(key('3', { ...call, desktop: false })).toEqual({ do: 'none' });
	});

	test('Escape declines a ringing call, and hangs up only when pressed twice within two seconds', () => {
		expect(key('Escape', { ringing: true })).toEqual({ do: 'decline' });
		expect(key('Escape', { inCall: true })).toEqual({ do: 'arm_hangup' });
		expect(key('Escape', { inCall: true, escapeAt: 9_000 })).toEqual({ do: 'hangup' });
		expect(key('Escape', { inCall: true, escapeAt: 10_000 - HANGUP_CONFIRM_MS - 1 })).toEqual({
			do: 'arm_hangup'
		});
		expect(key('Escape', { inCall: true, typing: true })).toEqual({ do: 'none' });
		expect(key('Escape')).toEqual({ do: 'none' });
	});

	test('Enter answers a ringing call; an open sheet takes every key itself', () => {
		expect(key('Enter', { ringing: true })).toEqual({ do: 'answer' });
		expect(key('Enter', { ringing: true, onButton: true })).toEqual({ do: 'none' });
		expect(key('Escape', { layer: true, inCall: true })).toEqual({ do: 'none' });
		expect(key('m', { layer: true, inCall: true })).toEqual({ do: 'none' });
	});
});

describe('the dial pad matches', () => {
	const colleagues = [
		colleague({ extension_id: '1', name: 'Jonas Weber', number: '201' }),
		colleague({ extension_id: '2', name: 'Lea Brandt', number: '202', line: 'in_call' }),
		colleague({ extension_id: '3', name: 'Lukas Meyer', number: '203' })
	];
	const sources = { colleagues, entries: [entry({})], recents: [] };

	test('spells names on the keys', () => {
		expect(t9('Lea')).toBe('532');
		expect(t9('Müller')).toBe('685537');
		expect(dialMatches('532', sources).map((m) => m.name)).toEqual(['Lea Brandt']);
	});

	test('an exact extension comes first, then extensions that start with the digits, at most three', () => {
		const m = dialMatches('20', sources);
		expect(m).toHaveLength(3);
		expect(dialMatches('202', sources)[0]?.name).toBe('Lea Brandt');
	});

	test('finds outside numbers whichever way they are written, and names by letters', () => {
		expect(dialMatches('030231252', sources)[0]?.name).toBe('Praxis Dr. Albrecht');
		expect(dialMatches('praxis', sources)[0]?.number).toBe('+493023125234');
		expect(dialMatches('weber', sources)[0]?.name).toBe('Jonas Weber');
		expect(dialMatches('zzz', sources)).toEqual([]);
		expect(dialMatches('', sources)).toEqual([]);
	});

	test('a recent call lifts a match, and one number counts once', () => {
		const recents = [{ name: 'Lukas Meyer', number: '203' }];
		const m = dialMatches('20', { ...sources, recents });
		expect(m[0]?.name).toBe('Lukas Meyer');
		expect(m.filter((x) => x.number === '203')).toHaveLength(1);
	});
});

describe('call quality', () => {
	test('is unknown without numbers, weak with loss or delay, good otherwise', () => {
		expect(qualityLevel(null)).toBe('unknown');
		expect(qualityLevel({ rtt_ms: null, jitter_ms: null, packets_lost_percent: null, codec: null })).toBe(
			'unknown'
		);
		expect(qualityLevel({ rtt_ms: 40, jitter_ms: 5, packets_lost_percent: 0.5, codec: 'opus' })).toBe('good');
		const loss = { rtt_ms: 40, jitter_ms: 5, packets_lost_percent: 8, codec: 'opus' };
		expect(qualityLevel(loss)).toBe('weak');
		expect(weakReason(loss)).toBe('loss');
		const late = { rtt_ms: 700, jitter_ms: 5, packets_lost_percent: 0, codec: 'opus' };
		expect(weakReason(late)).toBe('delay');
	});
});

describe('people', () => {
	test('initials leave out titles and numbers', () => {
		expect(initials('Lea Brandt')).toBe('LB');
		expect(initials('Praxis Dr. Albrecht')).toBe('PA');
		expect(initials('Nordlicht Bäckerei')).toBe('NB');
		expect(initials('+49 30 23125 417')).toBe('');
		expect(initials('ölaf')).toBe('Ö');
	});

	test('presence marks: lime only for available, shapes for the rest', () => {
		expect(presenceOf(colleague({})).mark).toBe('available');
		expect(presenceOf(colleague({ line: 'in_call' })).mark).toBe('busy');
		expect(presenceOf(colleague({ status: 'dnd' })).mark).toBe('dnd');
		expect(presenceOf(colleague({ status: 'away' })).mark).toBe('away');
		expect(presenceOf(colleague({ line: 'offline' })).mark).toBe('offline');
		expect(statusMark('custom_1')).toBe('away');
	});
});

describe('places and layouts', () => {
	test('the address says the tab; /phone is the dial pad only on the phone', () => {
		expect(tabOf('/phone', 'phone')).toBe('dial');
		expect(tabOf('/phone', 'wide')).toBe('recent');
		expect(tabOf('/console/phone/team', 'wide')).toBe('team');
		expect(tabOf('/phone/history', 'phone')).toBe('recent');
		expect(tabOf('/phone/settings/', 'split')).toBe('settings');
	});

	test('widths pick the layout', () => {
		expect(layoutFor(320)).toBe('phone');
		expect(layoutFor(719)).toBe('phone');
		expect(layoutFor(720)).toBe('split');
		expect(layoutFor(1099)).toBe('split');
		expect(layoutFor(1100)).toBe('wide');
		expect(layoutFor(2560)).toBe('wide');
	});

	test('the mini window is Picture-in-Picture in a browser that has it, the app window in the desktop app', () => {
		expect(miniKind({})).toBeNull();
		expect(miniKind({ documentPictureInPicture: { requestWindow: () => Promise.resolve() } })).toBe('pip');
		expect(miniKind({}, true)).toBe('desktop');
	});
});

describe('the search', () => {
	const row = (over: Partial<HistoryRow>): HistoryRow => ({
		id: 'c1',
		kind: 'missed',
		name: 'Praxis Dr. Albrecht',
		number: '+493023125234',
		callback: '+493023125234',
		at: '2026-12-07T09:18:00.000Z',
		talk_seconds: 0,
		elsewhere: false,
		...over
	});
	const s = {
		colleagues: [colleague({}), colleague({ extension_id: '2', name: 'Lea Brandt', number: '202' })],
		favourites: [colleague({ extension_id: '2', name: 'Lea Brandt', number: '202' })],
		entries: [],
		rows: [row({})]
	};

	test('offers the favourites and recent calls with nothing typed', () => {
		const hits = searchAll('', s);
		expect(hits.map((h) => h.group)).toEqual(['people', 'recent']);
	});

	test('a number can be called as typed; names find people and recent calls', () => {
		expect(searchAll('030 23125', s)[0]).toMatchObject({ group: 'numbers', number: '03023125' });
		expect(searchAll('praxis', s).map((h) => h.group)).toEqual(['recent']);
		expect(searchAll('lea', s).map((h) => h.group)).toEqual(['people']);
	});
});

describe('call views', () => {
	const call = (over: Partial<CallSnapshot>): CallSnapshot => ({
		id: 'a',
		direction: 'incoming',
		state: 'active',
		remote: { number: '+493023125417', name: '' },
		answered_at: 1_000,
		ended_at: null,
		end: null,
		remote_hold: false,
		transferring: false,
		quality: null,
		...over
	});
	const ctx = (over: Partial<ViewContext> = {}): ViewContext => ({
		now: 98_000,
		nameOf: () => 'Nordlicht Bäckerei',
		muted: false,
		heldSince: {},
		recoveringSince: {},
		recordingSince: {},
		...over
	});

	test('names the caller and says how the call came, with the number written one way', () => {
		const v = callView(call({}), ctx());
		expect(v.name).toBe('Nordlicht Bäckerei');
		expect(v.meta).toBe('Called you from +49 30 23125 417');
		expect(v.seconds).toBe(97);
		expect(v.talking).toBe(true);
		expect(callView(call({ direction: 'outgoing' }), ctx()).meta).toBe('You called +49 30 23125 417');
	});

	test('without a name the number is the name; before the answer a word says where the call is', () => {
		const v = callView(
			call({ state: 'ringing_out', answered_at: null, direction: 'outgoing' }),
			ctx({ nameOf: () => '' })
		);
		expect(v.name).toBe('+49 30 23125 417');
		expect(v.meta).toBe('Outgoing call');
		expect(v.stateWord).toBe('Ringing');
		expect(v.seconds).toBeNull();
	});

	test('on hold, reconnecting and recording count from when they began', () => {
		const held = callView(call({ state: 'held' }), ctx({ heldSince: { a: 56_000 } }));
		expect(held.held).toBe(true);
		expect(held.heldSeconds).toBe(42);
		const rec = callView(
			call({ state: 'recovering' }),
			ctx({ recoveringSince: { a: 94_000 }, recordingSince: { a: 86_000 } })
		);
		expect(rec.reconnectingSeconds).toBe(4);
		expect(rec.recordingSeconds).toBe(12);
	});

	test('a weak call says why', () => {
		const v = callView(
			call({ quality: { rtt_ms: 50, jitter_ms: 4, packets_lost_percent: 9, codec: 'opus' } }),
			ctx()
		);
		expect(v.quality).toBe('weak');
		expect(v.weakText).toBe('Weak connection: your network is losing audio');
	});

	test('a ringing call shows the name and the number apart', () => {
		const r = ringingView(call({ state: 'ringing_in', answered_at: null }), () => 'Praxis Dr. Albrecht');
		expect(r).toMatchObject({
			name: 'Praxis Dr. Albrecht',
			detail: '+49 30 23125 417',
			line: 'Incoming call'
		});
		expect(ringingView(call({ remote: { number: '', name: '' } }), () => '').name).toBe('Hidden number');
	});
});

describe('numbers in right-to-left sentences', () => {
	test('keep their order inside an isolate, and stay plain in left-to-right languages', () => {
		expect(inSentence('+49 30 23125 417')).toBe('+49 30 23125 417');
		setStrings('ar', 'rtl', en as unknown as Strings);
		expect(inSentence('+49 30 23125 417')).toBe('⁦+49 30 23125 417⁩');
		expect(inSentence('')).toBe('');
	});
});
