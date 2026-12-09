/**
 * A call that ends says why in one line when the person needs to know: a
 * call they placed that never came about (busy, no such number, declined,
 * nobody reached) and any call the network or the microphone cut short.
 * Ends the person caused or expects (hung up here or there, answered on
 * another device) say nothing.
 */
import { beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import type { CallSnapshot, EndReason, Snapshot } from '../../../src/lib/softphone/types.ts';

const caller = vi.hoisted(() => ({ phone: null, profile: null, nameOf: (_n: string, f: string) => f }));
vi.mock('#lib/webcaller/caller.svelte.ts', () => ({ caller }));

const { ui, failedText } = await import('../../../src/lib/caller/ui.svelte.ts');

type Strings = Parameters<typeof setStrings>[2];

let n = 0;
function call(state: CallSnapshot['state'], direction: CallSnapshot['direction'], end: EndReason | null) {
	return {
		id: `c${n}`,
		direction,
		state,
		remote: { number: '299', name: '' },
		answered_at: null,
		ended_at: end ? 1 : null,
		end,
		remote_hold: false,
		transferring: false,
		quality: null,
		recovering_since: null
	} as CallSnapshot;
}

function play(...states: CallSnapshot[]) {
	for (const c of states) ui.follow({ calls: [c] } as unknown as Snapshot);
}

describe('a call that ends', () => {
	beforeEach(() => {
		setStrings('en', 'ltr', en as unknown as Strings);
		ui.notice = '';
		ui.failure = '';
		n++;
	});

	test('a number nobody has: the reason in plain words', () => {
		play(call('dialing', 'outgoing', null), call('ended', 'outgoing', 'not_found'));
		expect(ui.failure).toBe(en.softphone.end.not_found);
		// Not a notice that goes by itself: it stays until the next key
		expect(ui.notice).toBe('');
		ui.type('2');
		expect(ui.failure).toBe('');
		ui.number = '';
	});

	test('a busy line and a lost connection say so too', () => {
		play(call('ringing_out', 'outgoing', null), call('ended', 'outgoing', 'busy'));
		expect(ui.failure).toBe(en.softphone.end.busy);
		n++;
		play(call('active', 'incoming', null), call('ended', 'incoming', 'network'));
		expect(ui.failure).toBe(en.softphone.end.network);
	});

	test('ends the person caused or expects say nothing', () => {
		for (const [dir, end] of [
			['outgoing', 'local'],
			['incoming', 'remote'],
			['incoming', 'answered_elsewhere'],
			['incoming', 'no_answer']
		] as const) {
			n++;
			play(call('active', dir, null), call('ended', dir, end));
			expect(ui.failure).toBe('');
			expect(failedText({ direction: dir, end })).toBe('');
		}
	});
});
