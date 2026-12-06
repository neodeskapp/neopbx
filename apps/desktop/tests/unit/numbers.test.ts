import { describe, expect, it } from 'vitest';
import { cleanNumber, linkInArgs, numberInText, numberOfLink } from '../../src/numbers.ts';

describe('numbers from outside', () => {
	it('read tel: and callto: links', () => {
		expect(numberOfLink('tel:+49-30-23125000')).toBe('+493023125000');
		expect(numberOfLink('tel:%2B49%2030%2023125000')).toBe('+493023125000');
		expect(numberOfLink('callto://202')).toBe('202');
		expect(numberOfLink('tel:202;phone-context=example.com')).toBe('202');
		expect(numberOfLink('sip:202@example.com')).toBeNull();
		expect(numberOfLink('tel:call-me')).toBeNull();
	});

	it('find the link among the start arguments', () => {
		expect(linkInArgs(['/opt/NeoPBX/neopbx-desktop', '--hidden', 'tel:202'])).toBe('tel:202');
		expect(linkInArgs(['/opt/NeoPBX/neopbx-desktop'])).toBeNull();
	});

	it('find the number in a selection', () => {
		expect(numberInText('030 23125000')).toBe('03023125000');
		expect(numberInText('+49 (0)30 23125-000')).toBe('+493023125000');
		expect(numberInText('Call Lena at 030 23125210 today')).toBe('03023125210');
		expect(numberInText('tel:202')).toBe('202');
		expect(numberInText('no number here')).toBeNull();
		expect(numberInText('page 12')).toBeNull();
		expect(cleanNumber('*20*202')).toBe('*20*202');
	});
});
