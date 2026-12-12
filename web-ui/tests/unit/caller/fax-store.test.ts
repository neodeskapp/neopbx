/**
 * The shared fax store's word on what can be done with a fax: the box's
 * `allowed` from the server together with the fax's state, the state alone
 * for a box without it, and the scope's answer where it gives one.
 */
import { beforeEach, describe, expect, test } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import type { Fax } from '../../../src/lib/api/fax.ts';
import { progressOf, share, stateText } from '../../../src/lib/fax/faxes.ts';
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
		// Without an extension a person reads their box but answers nothing by fax
		store.canSend = false;
		expect(store.allows(received, 'answer')).toBe(false);
		expect(store.allows(fax({ direction: 'out', status: 'sent' }), 'new_to')).toBe(false);
	});

	test("asks the box's allowed together with the state, and the state alone without it", () => {
		const store = new FaxStore({ mine: false });
		const allowed = {
			read: true,
			send: false,
			retry: true,
			cancel: true,
			delete: false,
			unread: true,
			forward: false,
			edit: true
		};
		// fax.edit on a colleague's own box: retry and cancel, no delete, no forward
		store.boxes = [{ id: '2', allowed } as unknown as FaxStore['boxes'][number]];
		const failed = fax({ direction: 'out', status: 'failed', error: 'busy' });
		const received = fax({ read_at: '2026-12-11T10:05:00.000Z' });
		expect(store.allows(failed, 'retry')).toBe(true);
		expect(store.allows(failed, 'delete')).toBe(false);
		expect(store.allows(received, 'forward')).toBe(false);
		expect(store.allows(received, 'unread')).toBe(true);
		// The state still has its say: a fax that went is not sent again
		expect(store.allows(fax({ direction: 'out', status: 'sent' }), 'retry')).toBe(false);
		// A box from a server without the member: the state alone
		store.boxes = [{ id: '2' } as unknown as FaxStore['boxes'][number]];
		expect(store.allows(received, 'forward')).toBe(true);
		expect(store.allows(failed, 'delete')).toBe(true);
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

describe('the progress fax.changed carries', () => {
	test('a page going out is drawn from the message alone, without loading the list', async () => {
		const store = new FaxStore({ mine: true });
		const f = fax({ id: '41', direction: 'out', status: 'sending', pages: 7 });
		await store.changed({
			id: '41',
			box_id: '2',
			event: 'progress',
			direction: 'out',
			stage: 'sending',
			page: 3,
			pages: 7,
			rate_bps: 14400
		});
		expect(store.state).toBe('loading');
		expect(stateText(f, store.progress['41'])).toBe('Sending page 3 of 7, 14.4 kbit/s');
		expect(share(f, store.progress['41'])).toBeCloseTo(2.5 / 7);
	});

	test('a retry names the try and the time; a received page has no count', () => {
		const out = fax({ id: '41', direction: 'out', status: 'queued' });
		const wait = progressOf({
			direction: 'out',
			stage: 'retry_wait',
			error: 'busy',
			attempts: 1,
			max_attempts: 3,
			next_attempt_at: '2026-12-11T13:05:00.000Z'
		});
		expect(stateText(out, wait!)).toMatch(/^Busy, trying again at \d{1,2}:05( [AP]M)? \(2 of 3\)$/);
		const inbound = fax({ id: '31', direction: 'in', status: 'receiving' });
		const page = progressOf({ direction: 'in', stage: 'receiving', page: 2, pages: 1, rate_bps: 9600 });
		expect(stateText(inbound, page!)).toBe('Receiving page 2, 9.6 kbit/s');
	});

	test("at rest the live line goes and the fax's status says where it stands", () => {
		expect(progressOf({ stage: 'done' })).toBeNull();
		expect(progressOf({ stage: 'failed', error: 'busy' })).toBeNull();
		expect(progressOf({ stage: 'cancelled' })).toBeNull();
		expect(progressOf({})).toBeNull();
	});
});
