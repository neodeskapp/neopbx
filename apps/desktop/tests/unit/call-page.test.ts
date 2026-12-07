import { describe, expect, it } from 'vitest';
import { CallPageTracker } from '../../src/call-page.ts';

const CRM = 'https://crm.example.com/search?phone={number}';

describe('the call page trigger (#528)', () => {
	it('opens once when ringing if configured for ringing', () => {
		const tracker = new CallPageTracker();
		const call = { call_id: 'c1', number: '+493023125000', name: 'Lea Brandt' };
		expect(tracker.urlsToOpen('s1', { in_call: false, ringing: [call] }, CRM, 'ringing')).toEqual([
			'https://crm.example.com/search?phone=%2B493023125000'
		]);
		expect(tracker.urlsToOpen('s1', { in_call: false, ringing: [call] }, CRM, 'ringing')).toEqual([]);
	});

	it('waits until the call is answered when configured for answered', () => {
		const tracker = new CallPageTracker();
		const call = { call_id: 'c1', number: '+493023125000', name: 'Lea Brandt' };
		// Ringing must not open anything
		expect(
			tracker.urlsToOpen('s1', { in_call: false, ringing: [call], active_calls: [] }, CRM, 'answered')
		).toEqual([]);
		// Once answered in active_calls, opens once
		expect(
			tracker.urlsToOpen('s1', { in_call: true, ringing: [], active_calls: [call] }, CRM, 'answered')
		).toEqual(['https://crm.example.com/search?phone=%2B493023125000']);
		// Repeated state reports do not reopen
		expect(
			tracker.urlsToOpen('s1', { in_call: true, ringing: [], active_calls: [call] }, CRM, 'answered')
		).toEqual([]);
		// After call ends, a later call with a fresh id opens again
		expect(
			tracker.urlsToOpen('s1', { in_call: false, ringing: [], active_calls: [] }, CRM, 'answered')
		).toEqual([]);
		const next = { call_id: 'c2', number: '+493023125417', name: 'Jonas Weber' };
		expect(
			tracker.urlsToOpen('s1', { in_call: true, ringing: [], active_calls: [next] }, CRM, 'answered')
		).toEqual(['https://crm.example.com/search?phone=%2B493023125417']);
	});

	it('supports answered fallback when a legacy caller omits active_calls', () => {
		const tracker = new CallPageTracker();
		const call = { call_id: 'c1', number: '+493023125000', name: 'Lea Brandt' };
		expect(tracker.urlsToOpen('s1', { in_call: false, ringing: [call] }, CRM, 'answered')).toEqual([]);
		expect(tracker.urlsToOpen('s1', { in_call: true, ringing: [] }, CRM, 'answered')).toEqual([
			'https://crm.example.com/search?phone=%2B493023125000'
		]);
		expect(tracker.urlsToOpen('s1', { in_call: true, ringing: [] }, CRM, 'answered')).toEqual([]);
	});

	it('isolates call ids per phone system', () => {
		const tracker = new CallPageTracker();
		const call = { call_id: 'c1', number: '202', name: 'Lea Brandt' };
		expect(tracker.urlsToOpen('s1', { in_call: true, ringing: [], active_calls: [call] }, CRM, 'answered')).toEqual([
			'https://crm.example.com/search?phone=202'
		]);
		expect(tracker.urlsToOpen('s2', { in_call: true, ringing: [], active_calls: [call] }, CRM, 'answered')).toEqual([
			'https://crm.example.com/search?phone=202'
		]);
	});
});
