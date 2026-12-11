/**
 * The rows of the fax detection table: numbers and lines in one list, and
 * the dialog's choice of either.
 */
import { describe, expect, test } from 'vitest';
import { detectionRows, parseDetectionChoice } from '../../../src/lib/fax/fax.ts';

const at = '2026-12-10T09:00:00.000Z';

describe('fax detection on numbers and lines', () => {
	test('numbers come first, then lines, each with a key of its own', () => {
		const rows = detectionRows(
			[
				{
					did_id: '4',
					did_number: '+493023125417',
					department_id: '1',
					box_id: '3',
					box_name: 'Office',
					updated_at: at
				}
			],
			[
				{
					trunk_id: '4',
					trunk_name: 'Main line',
					department_id: '1',
					box_id: '3',
					box_name: 'Office',
					updated_at: at
				}
			]
		);
		expect(rows.map((r) => [r.key, r.kind, r.id, r.name])).toEqual([
			['did:4', 'number', '4', '+493023125417'],
			['line:4', 'line', '4', 'Main line']
		]);
		// A number and a line with the same id are two rows.
		expect(new Set(rows.map((r) => r.key)).size).toBe(2);
	});

	test('the dialog tells a number from a line', () => {
		expect(parseDetectionChoice('did:4')).toEqual({ kind: 'number', id: '4' });
		expect(parseDetectionChoice('line:2')).toEqual({ kind: 'line', id: '2' });
		expect(parseDetectionChoice('')).toBeNull();
		expect(parseDetectionChoice('line:')).toBeNull();
		expect(parseDetectionChoice('box:2')).toBeNull();
	});
});
