/**
 * The logic of the Lines pages without a DOM (docs/lines.md): a line's
 * state in words and the tone it is shown in, what a connection test
 * found in one sentence, the calls of a line from the live events, and an
 * outgoing rule as a readable line. The state itself comes from the
 * server (GET /api/trunks/states, package lines), so the list, a line's
 * page and the admin home say the same. Unit tested in tests/unit/lines.
 */

import type { OutboundRule } from '#lib/api/callrules.ts';
import type { LineState } from '#lib/api/trunks.ts';
import type { Tone } from '#lib/util/display.ts';

/** A state's words: the label, its tone and the reason sentence ('' for none) */
export interface LineWords {
	key: string;
	tone: Tone;
	reasonKey: string;
}

const REASON_KEY: Readonly<Record<string, string>> = {
	rejected: 'lines.reason_rejected',
	not_registered: 'lines.reason_not_registered',
	unreachable: 'lines.reason_unreachable',
	engine_off: 'lines.reason_engine_off',
	engine_lost: 'lines.reason_engine_lost'
};

/** The words of a line's state (null while it loads) */
export function lineWords(s: Pick<LineState, 'state' | 'reason'> | null): LineWords {
	if (!s) return { key: 'lines.state_loading', tone: 'waiting', reasonKey: '' };
	switch (s.state) {
		case 'up':
			return {
				key: s.reason === 'registered' ? 'lines.state_registered' : 'lines.state_connected',
				tone: 'good',
				reasonKey: ''
			};
		case 'down':
			return { key: 'lines.state_down', tone: 'danger', reasonKey: REASON_KEY[s.reason] ?? '' };
		case 'off':
			return { key: 'lines.state_off', tone: 'neutral', reasonKey: '' };
		case 'no_engine':
			return {
				key: 'lines.state_no_engine',
				tone: s.reason === 'engine_lost' ? 'warning' : 'neutral',
				reasonKey: REASON_KEY[s.reason] ?? ''
			};
		default:
			return { key: 'lines.state_waiting', tone: 'waiting', reasonKey: '' };
	}
}

/** The sentence of a connection test's result and its tone */
export const TEST_RESULT: Readonly<Record<string, { key: string; tone: 'ok' | 'error' | 'neutral' }>> = {
	signed_in: { key: 'lines.test_signed_in', tone: 'ok' },
	answers: { key: 'lines.test_answers', tone: 'ok' },
	not_checked: { key: 'lines.test_not_checked', tone: 'neutral' },
	engine_off: { key: 'lines.test_engine_off', tone: 'error' },
	engine_lost: { key: 'lines.test_engine_lost', tone: 'error' },
	line_off: { key: 'lines.test_line_off', tone: 'error' },
	address_unknown: { key: 'lines.test_address_unknown', tone: 'error' },
	rejected: { key: 'lines.test_rejected', tone: 'error' },
	no_answer: { key: 'lines.test_no_answer', tone: 'error' }
};

export function testWords(result: string): { key: string; tone: 'ok' | 'error' | 'neutral' } {
	return TEST_RESULT[result] ?? { key: 'lines.test_failed', tone: 'error' };
}

/** How a "since" shows: the time alone on its own day, else the date and time */
export function sinceKind(value: string, now: Date = new Date()): 'time' | 'dateTime' {
	const at = new Date(value);
	return at.toDateString() === now.toDateString() ? 'time' : 'dateTime';
}

/** The live events that change a line's state: the page loads the states again */
export function changesState(type: string): boolean {
	return type === 'trunk.state' || type === 'pbx.link' || type === 'resync';
}

/**
 * The states with a line's calls from a trunk.calls or trunk.state event;
 * the same list when the event is about no line it holds.
 */
export function withCalls(states: readonly LineState[], event: Record<string, unknown>): LineState[] {
	const trunk = event.trunk as { id?: unknown; calls_up?: unknown } | undefined;
	if (!trunk || typeof trunk.id !== 'string' || typeof trunk.calls_up !== 'number') return [...states];
	const id = trunk.id;
	const calls = trunk.calls_up;
	let changed = false;
	const out = states.map((s) => {
		if (s.trunk_id !== id || s.calls_up === calls) return s;
		changed = true;
		return { ...s, calls_up: calls };
	});
	return changed ? out : [...states];
}

/** An outgoing rule as a sentence: which numbers, and the lines they go out over */
export function ruleSentence(
	r: Pick<OutboundRule, 'prefix' | 'trunk_ids'>,
	lineName: (id: string) => string,
	t: (key: string, values?: Record<string, string>) => string
): string {
	const lines = r.trunk_ids.map(lineName).join(t('lines.rule_then'));
	if (!r.trunk_ids.length)
		return r.prefix ? t('lines.rule_no_line_prefix', { prefix: r.prefix }) : t('lines.rule_no_line_any');
	return r.prefix
		? t('lines.rule_sentence_prefix', { prefix: r.prefix, lines })
		: t('lines.rule_sentence_any', { lines });
}
