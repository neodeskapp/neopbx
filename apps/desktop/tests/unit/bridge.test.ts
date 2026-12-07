import { describe, expect, it } from 'vitest';
import { deviceNameHint, readCallAction, readDial, readState } from '../../src/bridge.ts';

describe('the bridge’s checks', () => {
	it('take a state of the right shape', () => {
		const s = {
			registration: 'registered',
			in_call: false,
			ringing: [{ call_id: 'a1-b2', number: '+493023125000', name: 'Lena Vogt' }]
		};
		expect(readState(s)).toEqual(s);
	});

	it('refuse a state of another shape', () => {
		const ok = { call_id: 'a1', number: '202', name: 'Lea Brandt' };
		for (const bad of [
			null,
			'registered',
			{ registration: 'hacked', in_call: false, ringing: [] },
			{ registration: 'registered', in_call: 'no', ringing: [] },
			{ registration: 'registered', in_call: false, ringing: [{ ...ok, call_id: 'a b' }] },
			{ registration: 'registered', in_call: false, ringing: [{ ...ok, name: 'x'.repeat(81) }] },
			{ registration: 'registered', in_call: false, ringing: [{ ...ok, name: 'Lea\nBrandt' }] },
			{ registration: 'registered', in_call: false, ringing: Array.from({ length: 11 }, () => ok) }
		])
			expect(readState(bad)).toBeNull();
	});

	it('pass on only numbers to dial', () => {
		expect(readDial({ number: '+493023125000', call: true })).toEqual({
			number: '+493023125000',
			call: true
		});
		expect(readDial({ number: '030 23125000', call: true })).toBeNull();
		expect(readDial({ number: '202', call: 'yes' })).toBeNull();
		expect(readDial({ number: '1'.repeat(33), call: false })).toBeNull();
	});

	it('pass on only answer and decline', () => {
		expect(readCallAction({ action: 'answer', call_id: 'c1' })).toEqual({ action: 'answer', call_id: 'c1' });
		expect(readCallAction({ action: 'hangup', call_id: 'c1' })).toBeNull();
		expect(readCallAction({ action: 'decline', call_id: '' })).toBeNull();
	});
});

describe('the device name hint', () => {
	it('takes the first label of the computer name and drops what a name may not hold', () => {
		expect(deviceNameHint('clara-laptop.fernhill.example')).toBe('clara-laptop');
		expect(deviceNameHint('CLARA_PC')).toBe('CLARA_PC');
		expect(deviceNameHint('a<b>"c";d e')).toBe('abcde');
		expect(deviceNameHint('x'.repeat(60))).toHaveLength(40);
		expect(deviceNameHint('')).toBe('');
	});
});
