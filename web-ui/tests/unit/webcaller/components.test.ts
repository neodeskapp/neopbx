/**
 * The web caller's parts with the real English strings and a softphone on
 * fakes (tests/unit/softphone/fakes.ts): the dial pad, the incoming call,
 * the call screen's controls and the favourites.
 */
import { fireEvent, render, screen, waitFor } from '@testing-library/svelte';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import type { PresenceEntry } from '../../../src/lib/api/presence.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import { SoftphoneState } from '../../../src/lib/softphone/softphone.svelte.ts';
import type { CallSnapshot } from '../../../src/lib/softphone/types.ts';
import CallScreen from '../../../src/lib/webcaller/CallScreen.svelte';
import DialPad from '../../../src/lib/webcaller/DialPad.svelte';
import Favourites from '../../../src/lib/webcaller/Favourites.svelte';
import IncomingCall from '../../../src/lib/webcaller/IncomingCall.svelte';
import QualityBars from '../../../src/lib/webcaller/QualityBars.svelte';
import type { Quality } from '../../../src/lib/softphone/types.ts';
import { rig, type FakeSession, type Rig } from '../softphone/fakes.ts';

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
});

afterEach(() => {
	vi.useRealTimers();
});

const flush = () => new Promise((r) => setTimeout(r, 0));

function last(r: Rig): FakeSession {
	const s = r.ua().sessions.at(-1);
	if (!s) throw new Error('no session');
	return s;
}

function answered(s: FakeSession) {
	s.emit('accepted');
	s.emit('confirmed');
}

async function phoneInCall(realClock = false): Promise<{ r: Rig; phone: SoftphoneState }> {
	const r = rig();
	// The screen counts with the browser's clock, as the softphone does in a browser
	if (realClock) r.deps.now = () => Date.now();
	const phone = new SoftphoneState(r.deps);
	phone.start();
	await waitFor(() => expect(r.uas.length).toBe(1));
	r.ua().up();
	await waitFor(() => expect(phone.snapshot.registration).toBe('registered'));
	await phone.phone.call('202');
	answered(last(r));
	await waitFor(() => expect(phone.snapshot.calls[0]?.state).toBe('active'));
	return { r, phone };
}

describe('DialPad', () => {
	test('each key says itself; 0 held long gives plus', async () => {
		vi.useFakeTimers();
		const onkey = vi.fn();
		render(DialPad, { label: 'Dial pad', onkey });
		await fireEvent.click(screen.getByRole('button', { name: '5' }));
		await fireEvent.click(screen.getByRole('button', { name: '#' }));
		const zero = screen.getByRole('button', { name: '0, hold for plus' });
		await fireEvent.pointerDown(zero);
		vi.advanceTimersByTime(600);
		await fireEvent.pointerUp(zero);
		await fireEvent.click(zero);
		expect(onkey.mock.calls.map((c) => c[0])).toEqual(['5', '#', '+']);
	});
});

describe('IncomingCall', () => {
	const call: CallSnapshot = {
		id: 'x',
		direction: 'incoming',
		state: 'ringing_in',
		remote: { number: '202', name: 'Ben' },
		answered_at: null,
		ended_at: null,
		end: null,
		remote_hold: false,
		transferring: false,
		quality: null,
		recovering_since: null
	};

	test('shows the looked-up name, takes the focus and answers or declines', async () => {
		const onanswer = vi.fn();
		const ondecline = vi.fn();
		render(IncomingCall, { call, name: 'Ben Kohl', othersUp: true, onanswer, ondecline });
		expect(screen.getByRole('heading', { name: 'Ben Kohl' })).toBeInTheDocument();
		expect(screen.getByText('Answering puts your current call on hold.')).toBeInTheDocument();
		const answer = screen.getByRole('button', { name: 'Answer' });
		await waitFor(() => expect(answer).toHaveFocus());
		await fireEvent.click(answer);
		await fireEvent.click(screen.getByRole('button', { name: 'Decline' }));
		expect(onanswer).toHaveBeenCalledTimes(1);
		expect(ondecline).toHaveBeenCalledTimes(1);
	});
});

describe('QualityBars', () => {
	const q = (level: Quality['level'], reason: Quality['reason']): Quality => ({
		rtt_ms: 40,
		jitter_ms: 5,
		packets_lost_percent: 0,
		concealed_percent: 0,
		bitrate_kbps: 32,
		codec: 'opus',
		relayed: false,
		mos: 4.3,
		level,
		reason
	});

	test.each([
		['good', null, 3, 'Good connection'],
		['fair', 'latency', 2, 'Fair connection: long delay'],
		['poor', 'packet_loss', 1, 'Poor connection: high packet loss']
	] as const)('%s lights %i bars and says "%s"', (level, reason, bars, text) => {
		const { container } = render(QualityBars, { quality: q(level, reason) });
		const p = screen.getByTestId('call-quality');
		expect(p).toHaveAttribute('data-level', level);
		expect(p).toHaveTextContent(text);
		expect(container.querySelectorAll('.bar.on')).toHaveLength(bars);
		// The bars are decoration; the words carry the meaning
		expect(container.querySelector('.bars')).toHaveAttribute('aria-hidden', 'true');
	});

	test('nothing before the first stretch was measured', () => {
		render(QualityBars, { quality: null });
		expect(screen.queryByTestId('call-quality')).toBeNull();
	});
});

describe('CallScreen', () => {
	test('a call that recovers says for how long it tries', async () => {
		const { r, phone } = await phoneInCall(true);
		render(CallScreen, {
			phone,
			nameOf: () => 'Ben Kohl',
			canMerge: false,
			consult: null,
			onadd: () => {},
			ontransfer: () => {},
			onmerge: () => {},
			oncompletetransfer: () => {}
		});
		expect(screen.queryByTestId('call-recovering')).toBeNull();
		r.ua().emit('disconnected', 1006);
		await waitFor(() =>
			expect(screen.getByTestId('call-recovering')).toHaveTextContent(/^Trying again for 0:0\d$/)
		);
		// A line that changes every second is a timer, not a live region a screen reader reads out each time
		expect(screen.getByTestId('call-recovering')).toHaveAttribute('role', 'timer');
		expect(screen.getByText('Reconnecting')).toBeInTheDocument();
		r.ua().up();
		last(r).emit('renegotiated', true);
		await waitFor(() => expect(screen.queryByTestId('call-recovering')).toBeNull());
	});

	test('mute, hold and keys act on the softphone and say their state', async () => {
		const { r, phone } = await phoneInCall();
		render(CallScreen, {
			phone,
			nameOf: () => 'Ben Kohl',
			canMerge: false,
			consult: null,
			onadd: () => {},
			ontransfer: () => {},
			onmerge: () => {},
			oncompletetransfer: () => {}
		});
		expect(screen.getByRole('heading', { name: 'Ben Kohl' })).toBeInTheDocument();
		const mute = screen.getByRole('button', { name: 'Mute' });
		expect(mute).toHaveAttribute('aria-pressed', 'false');
		await fireEvent.click(mute);
		await waitFor(() => expect(mute).toHaveAttribute('aria-pressed', 'true'));
		expect(phone.snapshot.muted).toBe(true);

		await fireEvent.click(screen.getByRole('button', { name: 'Hold' }));
		await waitFor(() => expect(phone.snapshot.calls[0]?.state).toBe('held'));
		expect(last(r).did).toContain('hold');
		await fireEvent.click(screen.getByRole('button', { name: 'Hold' }));
		await waitFor(() => expect(phone.snapshot.calls[0]?.state).toBe('active'));

		await fireEvent.click(screen.getByRole('button', { name: 'Keypad' }));
		await fireEvent.click(screen.getByRole('button', { name: '7' }));
		expect(last(r).dtmf).toEqual(['7']);

		// No merge without the engine, no record without the server's route
		expect(screen.queryByRole('button', { name: 'Merge calls' })).toBeNull();
		expect(screen.queryByRole('button', { name: 'Record' })).toBeNull();

		await fireEvent.click(screen.getByRole('button', { name: 'End call' }));
		await flush();
		expect(last(r).did).toContain('hangup');
	});

	test('with two calls: switch, and merge when the server offers it', async () => {
		const { r, phone } = await phoneInCall();
		await phone.phone.call('203');
		answered(last(r));
		await waitFor(() => expect(phone.snapshot.calls.filter((c) => c.state === 'active')).toHaveLength(1));
		const onmerge = vi.fn();
		render(CallScreen, {
			phone,
			nameOf: (c: CallSnapshot) => (c.remote.number === '202' ? 'Ben Kohl' : 'Cleo Brandt'),
			canMerge: true,
			consult: null,
			onadd: () => {},
			ontransfer: () => {},
			onmerge,
			oncompletetransfer: () => {}
		});
		expect(screen.getByRole('heading', { name: 'Cleo Brandt' })).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('button', { name: 'Merge calls' }));
		expect(onmerge.mock.calls[0]?.[0].remote.number).toBe('202');
		expect(onmerge.mock.calls[0]?.[1].remote.number).toBe('203');
		await fireEvent.click(screen.getByRole('button', { name: 'Switch' }));
		await waitFor(() => expect(screen.getByRole('heading', { name: 'Ben Kohl' })).toBeInTheDocument());
	});
});

describe('Favourites', () => {
	const fav = (over: Partial<PresenceEntry>): PresenceEntry => ({
		extension_id: '2',
		number: '202',
		name: 'Ben Kohl',
		department_id: '1',
		status: 'available',
		status_message: '',
		line: 'idle',
		ringing: false,
		devices_online: 1,
		changed_at: '2026-12-05T09:00:00.000Z',
		...over
	});

	test('a free colleague is called, a ringing one is picked up', async () => {
		const oncall = vi.fn();
		const onpickup = vi.fn();
		render(Favourites, {
			favourites: [
				fav({}),
				fav({ extension_id: '3', number: '203', name: 'Cleo Brandt', ringing: true, line: 'ringing' })
			],
			disabled: false,
			oncall,
			onpickup
		});
		expect(screen.getByText('Free')).toBeInTheDocument();
		expect(screen.getByText('Ringing')).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('button', { name: 'Call Ben Kohl' }));
		await fireEvent.click(screen.getByRole('button', { name: 'Pick up the call ringing at Cleo Brandt' }));
		expect(oncall.mock.calls[0]?.[0].number).toBe('202');
		expect(onpickup.mock.calls[0]?.[0].number).toBe('203');
	});
});
