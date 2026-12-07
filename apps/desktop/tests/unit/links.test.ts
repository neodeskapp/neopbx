import { describe, expect, it } from 'vitest';
import { decideLinkAction } from '../../src/links.ts';
import type { PhoneSystem } from '../../src/systems.ts';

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

describe('phone link confirmation rules', () => {
	it('ignores unsupported or invalid links', () => {
		expect(
			decideLinkAction('https://example.com', {
				systems: [s1],
				activeSystemId: 's1',
				defaultLinkSystemId: '',
				confirmLinks: true
			})
		).toEqual({ kind: 'ignore' });
		expect(
			decideLinkAction('sip:clara@example.com', {
				systems: [s1],
				activeSystemId: 's1',
				defaultLinkSystemId: '',
				confirmLinks: true
			})
		).toEqual({ kind: 'ignore' });
	});

	it('asks for confirmation by default and never places a call directly', () => {
		expect(
			decideLinkAction('tel:+49-30-23125417', {
				systems: [s1],
				activeSystemId: 's1',
				defaultLinkSystemId: '',
				confirmLinks: true
			})
		).toEqual({
			kind: 'confirm',
			number: '+493023125417',
			scheme: 'tel',
			emergency: false,
			targetSystemId: 's1',
			needsSystemChoice: false
		});

		// With confirmation off on a single system, links only prefill the dial pad
		expect(
			decideLinkAction('sip:+49-30-23125417@example.com', {
				systems: [s1],
				activeSystemId: 's1',
				defaultLinkSystemId: '',
				confirmLinks: false
			})
		).toEqual({
			kind: 'prefill',
			number: '+493023125417',
			scheme: 'sip',
			targetSystemId: 's1'
		});
	});

	it('always confirms emergency numbers even when confirmation is turned off', () => {
		for (const uri of ['tel:112', 'callto://110', 'sip:911@example.com']) {
			const decision = decideLinkAction(uri, {
				systems: [s1],
				activeSystemId: 's1',
				defaultLinkSystemId: 's1',
				confirmLinks: false
			});
			expect(decision.kind).toBe('confirm');
			if (decision.kind === 'confirm') expect(decision.emergency).toBe(true);
		}
	});

	it('asks which system to use when several exist without a default, and uses the default when set', () => {
		const ask = decideLinkAction('tel:202', {
			systems: [s1, s2],
			activeSystemId: 's2',
			defaultLinkSystemId: '',
			confirmLinks: false
		});
		expect(ask).toEqual({
			kind: 'confirm',
			number: '202',
			scheme: 'tel',
			emergency: false,
			targetSystemId: 's2',
			needsSystemChoice: true
		});

		const withDefault = decideLinkAction('tel:202', {
			systems: [s1, s2],
			activeSystemId: 's2',
			defaultLinkSystemId: 's1',
			confirmLinks: false
		});
		expect(withDefault).toEqual({
			kind: 'prefill',
			number: '202',
			scheme: 'tel',
			targetSystemId: 's1'
		});
	});

	it('reports no-system when none is configured', () => {
		expect(
			decideLinkAction('tel:112', {
				systems: [],
				activeSystemId: '',
				defaultLinkSystemId: '',
				confirmLinks: true
			})
		).toEqual({ kind: 'no-system', number: '112', scheme: 'tel', emergency: true });
	});
});
