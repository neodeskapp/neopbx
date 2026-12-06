import { describe, expect, it, vi } from 'vitest';
import {
	connectDesktop,
	desktopBridge,
	desktopState,
	type CallAction,
	type DesktopBridge,
	type DesktopState,
	type DialRequest
} from '#lib/desktop/bridge.ts';
import type { CallSnapshot, Snapshot } from '#lib/softphone/types.ts';

function call(id: string, state: CallSnapshot['state'], number = '+493023125000', name = ''): CallSnapshot {
	return {
		id,
		direction: state === 'ringing_in' ? 'incoming' : 'outgoing',
		state,
		remote: { number, name },
		answered_at: null,
		ended_at: null,
		end: null,
		remote_hold: false,
		transferring: false,
		quality: null
	} as CallSnapshot;
}

function snap(calls: CallSnapshot[], registration: Snapshot['registration'] = 'registered'): Snapshot {
	return { registration, calls } as unknown as Snapshot;
}

/** A bridge as the desktop app's preload makes it, with handles for the test. */
function fakeBridge() {
	let dial: ((r: DialRequest) => void) | null = null;
	let action: ((a: CallAction) => void) | null = null;
	const reports: DesktopState[] = [];
	const bridge: DesktopBridge = {
		version: 1,
		onDial: (l) => ((dial = l), () => (dial = null)),
		onCallAction: (l) => ((action = l), () => (action = null)),
		reportState: (s) => reports.push(s)
	};
	return {
		bridge,
		reports,
		dial: (r: DialRequest) => dial?.(r),
		action: (a: CallAction) => action?.(a),
		connected: () => dial !== null && action !== null
	};
}

function fakeHost() {
	let listener: ((s: Snapshot) => void) | null = null;
	return {
		emit: (s: Snapshot) => listener?.(s),
		host: {
			subscribe: (l: (s: Snapshot) => void) => ((listener = l), () => (listener = null)),
			answer: vi.fn(),
			decline: vi.fn(),
			dial: vi.fn(() => Promise.resolve('c9')),
			prefill: vi.fn(),
			nameOf: (n: string, f: string) => (n === '+493023125000' ? 'Lena Vogt' : f),
			failed: vi.fn()
		}
	};
}

describe('the desktop bridge', () => {
	it('is found only in the desktop app, with its whole shape', () => {
		expect(desktopBridge({})).toBeNull();
		expect(
			desktopBridge({ neopbxDesktop: { version: 2, onDial() {}, onCallAction() {}, reportState() {} } })
		).toBeNull();
		expect(desktopBridge({ neopbxDesktop: { version: 1, onDial() {} } })).toBeNull();
		expect(desktopBridge({ neopbxDesktop: fakeBridge().bridge })).not.toBeNull();
	});

	it('reports ringing calls with their looked-up names, and a call that is up', () => {
		const s = desktopState(
			snap([call('a', 'ringing_in'), call('b', 'active', '202', 'Jonas Weber')]),
			(n, f) => (n === '+493023125000' ? 'Lena Vogt' : f)
		);
		expect(s).toEqual({
			registration: 'registered',
			in_call: true,
			ringing: [{ call_id: 'a', number: '+493023125000', name: 'Lena Vogt' }]
		});
		expect(desktopState(snap([call('c', 'ended')]), (_n, f) => f).in_call).toBe(false);
	});

	it('reports what the app takes, whatever name and number the other side sends', () => {
		// The app refuses a whole report with a control character, a name
		// over 80 or a number over 64 characters, or more than ten ringing calls
		const ringing = Array.from({ length: 12 }, (_, i) => call(`r${i}`, 'ringing_in'));
		ringing[11] = call('r11', 'ringing_in', `+4930\t${'1'.repeat(70)}`, `Lena\nVogt ${'x'.repeat(90)}`);
		const s = desktopState(snap(ringing), (_n, f) => f);
		expect(s.ringing.map((r) => r.call_id)).toEqual([
			'r2',
			'r3',
			'r4',
			'r5',
			'r6',
			'r7',
			'r8',
			'r9',
			'r10',
			'r11'
		]);
		const last = s.ringing[9]!;
		expect(last.number).toBe(`+4930 ${'1'.repeat(58)}`);
		expect(last.name.startsWith('Lena Vogt x')).toBe(true);
		expect([...last.name]).toHaveLength(80);
		// eslint-disable-next-line no-control-regex
		for (const r of s.ringing) expect(`${r.number}${r.name}`).not.toMatch(/[\u0000-\u001f\u007f]/);
	});

	it('reports a state only when it changed', () => {
		const b = fakeBridge();
		const h = fakeHost();
		connectDesktop(b.bridge, h.host);
		h.emit(snap([]));
		h.emit(snap([]));
		h.emit(snap([call('a', 'ringing_in')]));
		expect(b.reports.map((r) => r.ringing.length)).toEqual([0, 1]);
	});

	it('dials at once for the shortcut and fills the field for a phone link', () => {
		const b = fakeBridge();
		const h = fakeHost();
		connectDesktop(b.bridge, h.host);
		b.dial({ number: '+493023125000', call: true });
		b.dial({ number: '030231250', call: false });
		expect(h.host.dial).toHaveBeenCalledWith('+493023125000');
		expect(h.host.prefill).toHaveBeenCalledWith('030231250');
		// Anything that is not a number to dial is dropped
		b.dial({ number: 'javascript:alert(1)', call: true });
		b.dial({ number: '1'.repeat(33), call: false });
		expect(h.host.dial).toHaveBeenCalledTimes(1);
		expect(h.host.prefill).toHaveBeenCalledTimes(1);
	});

	it('answers and declines only calls that ring here', () => {
		const b = fakeBridge();
		const h = fakeHost();
		connectDesktop(b.bridge, h.host);
		h.emit(snap([call('a', 'ringing_in'), call('b', 'active')]));
		b.action({ action: 'answer', call_id: 'b' });
		b.action({ action: 'answer', call_id: 'zz' });
		expect(h.host.answer).not.toHaveBeenCalled();
		b.action({ action: 'answer', call_id: 'a' });
		b.action({ action: 'decline', call_id: 'a' });
		expect(h.host.answer).toHaveBeenCalledWith('a');
		expect(h.host.decline).toHaveBeenCalledWith('a');
	});

	it('says why a call the app asked for did not start, and lets go when stopped', async () => {
		const b = fakeBridge();
		const h = fakeHost();
		h.host.dial.mockImplementation(() => Promise.reject(new Error('no microphone')));
		const stop = connectDesktop(b.bridge, h.host);
		b.dial({ number: '202', call: true });
		await vi.waitFor(() => expect(h.host.failed).toHaveBeenCalled());
		stop();
		expect(b.connected()).toBe(false);
	});
});
