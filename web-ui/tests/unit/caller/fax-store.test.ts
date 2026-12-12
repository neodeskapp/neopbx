/**
 * The shared fax store's word on what can be done with a fax: the fax's
 * state by default, the scope's answer where it gives one (the console
 * passes what the server allows in a colleague's box).
 */
import { beforeEach, describe, expect, test } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import type { Fax } from '../../../src/lib/api/fax.ts';
import { FaxStore } from '../../../src/lib/fax/store.svelte.ts';
import { setStrings } from '#lib/i18n/i18n.svelte.ts';

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => setStrings('en', 'ltr', en as unknown as Strings));

function fax(over: Partial<Fax>): Fax {
	return {
		id: '1',
		box_id: '2',
		box_name: 'Ben Schulz',
		department_id: '1',
		direction: 'in',
		status: 'received',
		remote_number: '+493023125993',
		remote_name: '',
		remote_station_id: '',
		subject: '',
		pages: 2,
		rate_bps: 14400,
		ecm: true,
		t38: true,
		error: '',
		detail: '',
		call_id: '',
		file_bytes: 1000,
		has_document: true,
		cover: false,
		attempts: 0,
		max_attempts: 3,
		next_attempt_at: null,
		sent_by: null,
		read_at: null,
		created_at: '2026-12-11T10:00:00.000Z',
		started_at: null,
		finished_at: null,
		...over
	};
}

describe('what the fax store offers', () => {
	test('follows the state of a fax', () => {
		const store = new FaxStore({ mine: true });
		const queued = fax({ direction: 'out', status: 'queued' });
		const failed = fax({ direction: 'out', status: 'failed', error: 'busy' });
		const received = fax({ read_at: '2026-12-11T10:05:00.000Z' });
		expect(store.allows(queued, 'cancel')).toBe(true);
		expect(store.allows(queued, 'retry')).toBe(false);
		expect(store.allows(queued, 'delete')).toBe(false);
		expect(store.allows(failed, 'retry')).toBe(true);
		expect(store.allows(failed, 'cancel')).toBe(false);
		expect(store.allows(received, 'answer')).toBe(true);
		expect(store.allows(received, 'unread')).toBe(true);
		expect(store.allows(received, 'forward')).toBe(true);
		store.forward = 'off';
		expect(store.allows(received, 'forward')).toBe(false);
	});

	test("takes the scope's answer over the state", () => {
		const store = new FaxStore({
			mine: false,
			allows: (f, action) => (f.box_id === '9' && action === 'answer' ? false : undefined)
		});
		expect(store.allows(fax({ box_id: '9' }), 'answer')).toBe(false);
		expect(store.allows(fax({ box_id: '2' }), 'answer')).toBe(true);
	});

	test("names the person's own box Personal, and the default box to send from is it", () => {
		const store = new FaxStore({ mine: true, ownExtension: () => '5' });
		const own = { kind: 'user', extension_id: '5', name: 'Ben Schulz' };
		const other = { kind: 'shared', extension_id: null, name: 'Office fax' };
		expect(store.boxName(own)).toBe('Personal');
		expect(store.boxName(other)).toBe('Office fax');
		const boxes = [other, own].map((b, i) => ({ ...b, id: String(i) })) as unknown as Parameters<
			FaxStore['defaultBox']
		>[0];
		expect(store.defaultBox(boxes)?.id).toBe('1');
	});
});
