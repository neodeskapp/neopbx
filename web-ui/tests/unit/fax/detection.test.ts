/**
 * The rows of the fax detection table: numbers and lines in one list, and
 * the dialog's choice of either.
 */
import { describe, expect, test } from 'vitest';
import { detectionRows, parseDetectionChoice } from '../../../src/lib/fax/fax.ts';

const at = '2026-12-10T09:00:00.000Z';
const none = { last_calls: 0, last_calls_matched: 0, last_calls_unmatched: 0 };

function number(last = none) {
	return {
		did_id: '4',
		did_number: '+493023125417',
		department_id: '1',
		box_id: '3',
		box_name: 'Office',
		updated_at: at,
		...last
	};
}

function line(last = none) {
	return {
		trunk_id: '4',
		trunk_name: 'Main line',
		department_id: '1',
		box_id: '3',
		box_name: 'Office',
		updated_at: at,
		...last
	};
}

describe('fax detection on numbers and lines', () => {
	test('numbers come first, then lines, each with a key of its own', () => {
		const rows = detectionRows([number()], [line()]);
		expect(rows.map((r) => [r.key, r.kind, r.id, r.name])).toEqual([
			['did:4', 'number', '4', '+493023125417'],
			['line:4', 'line', '4', 'Main line']
		]);
		// A number and a line with the same id are two rows.
		expect(new Set(rows.map((r) => r.key)).size).toBe(2);
	});

	test("says when the line's last calls did not reach a number or line", () => {
		const miss = (n: number, matched: number, unmatched: number) => ({
			last_calls: n,
			last_calls_matched: matched,
			last_calls_unmatched: unmatched
		});
		// No calls yet: nothing to say.
		expect(detectionRows([number()], [line()]).map((r) => r.missed)).toEqual(['', '']);
		// The calls went to no entered number, none to the number.
		expect(detectionRows([number(miss(6, 0, 4))], [])[0]).toMatchObject({
			missed: 'unmatched',
			count: 6,
			unmatched: 4
		});
		// The number got one of them.
		expect(detectionRows([number(miss(6, 1, 4))], [])[0]?.missed).toBe('');
		// The calls all went to other entered numbers: not the line's to say.
		expect(detectionRows([number(miss(6, 0, 0))], [])[0]?.missed).toBe('');
		// A line whose calls all matched an entered number never listened.
		expect(detectionRows([], [line(miss(5, 5, 0))])[0]).toMatchObject({ missed: 'matched', count: 5 });
		expect(detectionRows([], [line(miss(5, 3, 2))])[0]?.missed).toBe('');
	});

	test('the dialog tells a number from a line', () => {
		expect(parseDetectionChoice('did:4')).toEqual({ kind: 'number', id: '4' });
		expect(parseDetectionChoice('line:2')).toEqual({ kind: 'line', id: '2' });
		expect(parseDetectionChoice('')).toBeNull();
		expect(parseDetectionChoice('line:')).toBeNull();
		expect(parseDetectionChoice('box:2')).toBeNull();
	});
});
