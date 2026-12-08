/**
 * The logic of the Lines pages (src/lib/lines/lines.ts): a line's state in
 * words, a connection test's sentence, the calls of a line from the live
 * events and an outgoing rule as a sentence, with the real English texts.
 */
import { describe, expect, test } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import type { LineState } from '../../../src/lib/api/trunks.ts';
import {
	TEST_RESULT,
	changesState,
	lineWords,
	ruleSentence,
	sinceKind,
	testWords,
	withCalls
} from '../../../src/lib/lines/lines.ts';

/** The English text of a key, with its values filled in */
function t(key: string, values: Record<string, string> = {}): string {
	let x: unknown = en;
	for (const part of key.split('.')) x = (x as Record<string, unknown>)?.[part];
	if (typeof x !== 'string') throw new Error(`no text for ${key}`);
	return x.replace(/\{(\w+)\}/g, (_, k: string) => values[k] ?? `{${k}}`);
}

const state = (s: Partial<LineState>): LineState => ({
	trunk_id: '1',
	state: 'up',
	reason: 'registered',
	since: '2026-12-08T06:02:00.000Z',
	calls_up: 0,
	...s
});

describe('a line in words', () => {
	test.each([
		[{ state: 'up', reason: 'registered' }, 'Registered', 'good', ''],
		[{ state: 'up', reason: 'reached' }, 'Connected', 'good', ''],
		[{ state: 'down', reason: 'rejected' }, 'Down', 'danger', 'The provider refused the sign-in'],
		[{ state: 'down', reason: 'not_registered' }, 'Down', 'danger', 'No answer to the sign-in'],
		[{ state: 'down', reason: 'unreachable' }, 'Down', 'danger', 'The provider does not answer'],
		[{ state: 'off', reason: '' }, 'Off', 'neutral', ''],
		[
			{ state: 'no_engine', reason: 'engine_off' },
			'Not known',
			'neutral',
			'The phone engine is off on this server'
		],
		[
			{ state: 'no_engine', reason: 'engine_lost' },
			'Not known',
			'warning',
			'The phone engine is not connected'
		],
		[{ state: 'waiting', reason: '' }, 'Waiting for the phone engine', 'waiting', '']
	])('%o is %s', (s, label, tone, reason) => {
		const w = lineWords(state(s));
		expect(t(w.key)).toBe(label);
		expect(w.tone).toBe(tone);
		expect(w.reasonKey ? t(w.reasonKey) : '').toBe(reason);
	});

	test('while it loads it is checking', () => {
		expect(t(lineWords(null).key)).toBe('Checking');
	});

	test('red only for a line that is down', () => {
		for (const s of ['up', 'off', 'waiting', 'no_engine'])
			expect(lineWords(state({ state: s, reason: '' })).tone).not.toBe('danger');
	});
});

describe('what a connection test found', () => {
	test('every result the server names has a sentence that names the address where it helps', () => {
		for (const [result, w] of Object.entries(TEST_RESULT)) {
			expect(testWords(result)).toBe(w);
			expect(t(w.key, { host: 'sip.provider.example.com' })).not.toContain('{');
		}
		expect(t(testWords('rejected').key)).toContain('user name and the password');
		expect(t(testWords('no_answer').key, { host: 'sip.provider.example.com' })).toContain(
			'does not answer at sip.provider.example.com'
		);
		expect(testWords('rejected').tone).toBe('error');
		expect(testWords('signed_in').tone).toBe('ok');
	});

	test('a result it does not know says the test could not run', () => {
		expect(t(testWords('something_new').key)).toBe('The test could not run.');
	});
});

describe('the live events', () => {
	test('a trunk.calls event changes the calls of its line only', () => {
		const states = [state({ trunk_id: '1' }), state({ trunk_id: '2', calls_up: 1 })];
		const next = withCalls(states, { type: 'trunk.calls', trunk: { id: '2', calls_up: 3, state: 'up' } });
		expect(next.map((s) => s.calls_up)).toEqual([0, 3]);
		expect(next[0]).toBe(states[0]);
		expect(states[1]!.calls_up).toBe(1);
	});

	test('an event about another line, or without a count, changes nothing', () => {
		const states = [state({ trunk_id: '1', calls_up: 2 })];
		expect(withCalls(states, { type: 'trunk.calls', trunk: { id: '9', calls_up: 5 } })).toEqual(states);
		expect(withCalls(states, { type: 'trunk.calls', trunk: { id: '1' } })).toEqual(states);
		expect(withCalls(states, { type: 'trunk.calls' })).toEqual(states);
	});

	test('a change of state, of the phone engine or a resync loads the states again', () => {
		expect(changesState('trunk.state')).toBe(true);
		expect(changesState('pbx.link')).toBe(true);
		expect(changesState('resync')).toBe(true);
		expect(changesState('trunk.calls')).toBe(false);
		expect(changesState('call.started')).toBe(false);
	});
});

describe('since when', () => {
	test('the time alone on its own day, else the date as well', () => {
		const now = new Date('2026-12-08T15:00:00');
		expect(sinceKind(new Date('2026-12-08T06:02:00').toISOString(), now)).toBe('time');
		expect(sinceKind(new Date('2026-12-07T23:59:00').toISOString(), now)).toBe('dateTime');
	});
});

describe('an outgoing rule as a sentence', () => {
	const names: Record<string, string> = { '1': 'Main line', '2': 'Backup line' };
	const name = (id: string) => names[id] ?? id;

	test('numbers with a prefix go out over their lines in order', () => {
		expect(ruleSentence({ prefix: '00', trunk_ids: ['1', '2'] }, name, t)).toBe(
			'Numbers starting with 00 go out over Main line, then Backup line'
		);
	});

	test('a rule without a prefix speaks of every number', () => {
		expect(ruleSentence({ prefix: '', trunk_ids: ['2'] }, name, t)).toBe(
			'Every number goes out over Backup line'
		);
	});

	test('a rule without lines says the numbers are refused', () => {
		expect(ruleSentence({ prefix: '0', trunk_ids: [] }, name, t)).toBe(
			'Numbers starting with 0 have no line to go out over and are refused'
		);
		expect(ruleSentence({ prefix: '', trunk_ids: [] }, name, t)).toBe(
			'Every number has no line to go out over and is refused'
		);
	});
});
