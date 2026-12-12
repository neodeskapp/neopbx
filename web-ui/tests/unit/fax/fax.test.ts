/**
 * The fax page's logic: the view in the address, the state of a fax, the
 * text of an error, what may be done with a fax and which files may go.
 */
import { describe, expect, test } from 'vitest';
import type { Fax, FaxLimits } from '../../../src/lib/api/fax.ts';
import {
	canCancel,
	canDelete,
	canRetry,
	errorKey,
	faxState,
	faxViewFromParams,
	faxViewQuery,
	fileAccept,
	fileProblem,
	mailList
} from '../../../src/lib/fax/fax.ts';
import type { FaxMailSettings } from '../../../src/lib/api/fax.ts';
import {
	faxChange,
	faxValues,
	mailChange,
	mailNeedsPassword
} from '../../../src/lib/settings/tabs/fax-values.ts';

function fax(over: Partial<Fax> = {}): Fax {
	return {
		id: '7',
		box_id: '1',
		box_name: 'Office fax',
		department_id: '1',
		direction: 'in',
		status: 'received',
		remote_number: '+493023125000',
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
		created_at: '2026-12-01T10:00:00Z',
		started_at: null,
		finished_at: null,
		...over
	};
}

const limits: FaxLimits = {
	max_upload_bytes: 1000,
	max_pages: 50,
	pdf: false,
	types: ['png', 'jpeg', 'tiff'],
	cover_placeholders: [],
	forward: 'any',
	forward_domains: [],
	forward_addresses: 5
};

describe('the view in the address', () => {
	test('reads tab, box, status, unread and page, and drops what does not fit', () => {
		const p = new URLSearchParams('tab=sent&box=3&status=queued&unread=1&page=4');
		expect(faxViewFromParams(p)).toEqual({ tab: 'sent', box: '3', status: 'queued', unread: false, page: 4 });
		const bad = new URLSearchParams('tab=nope&box=x&status=queued&page=-2');
		expect(faxViewFromParams(bad)).toEqual({ tab: 'received', box: '', status: '', unread: false, page: 1 });
		expect(faxViewFromParams(new URLSearchParams('unread=1&status=failed'))).toMatchObject({
			unread: true,
			status: 'failed'
		});
	});

	test('writes only what differs from the defaults and reads back the same view', () => {
		expect(faxViewQuery({ tab: 'received', box: '', status: '', unread: false, page: 1 })).toBe('');
		const view = { tab: 'sent', box: '2', status: 'failed', unread: false, page: 3 } as const;
		const q = faxViewQuery(view);
		expect(q).toBe('?tab=sent&box=2&status=failed&page=3');
		expect(faxViewFromParams(new URLSearchParams(q.slice(1)))).toEqual(view);
	});
});

describe('the state of a fax', () => {
	test('received faxes are unread until read, and incomplete with an error', () => {
		expect(faxState(fax())).toEqual({ key: 'fax.status_unread', tone: 'good' });
		expect(faxState(fax({ read_at: '2026-12-01T11:00:00Z' })).key).toBe('fax.status_received');
		expect(faxState(fax({ error: 'incomplete' }))).toEqual({ key: 'fax.status_incomplete', tone: 'warning' });
	});

	test('a queued fax that was tried before waits for its retry', () => {
		const out = fax({ direction: 'out', status: 'queued' });
		expect(faxState(out).key).toBe('fax.status_queued');
		expect(faxState({ ...out, attempts: 1 }).key).toBe('fax.status_retrying');
		expect(faxState({ ...out, status: 'failed' }).tone).toBe('danger');
	});

	test('error codes have their own text, unknown ones the general one', () => {
		expect(errorKey('')).toBe('');
		expect(errorKey('busy')).toBe('fax.error.busy');
		expect(errorKey('something_new')).toBe('fax.error.failed');
	});
});

describe('what may be done with a fax', () => {
	test('only failed or cancelled sent faxes go again, only queued ones can be cancelled', () => {
		const out = fax({ direction: 'out', status: 'failed' });
		expect(canRetry(out)).toBe(true);
		expect(canRetry({ ...out, status: 'cancelled' })).toBe(true);
		expect(canRetry({ ...out, status: 'sent' })).toBe(false);
		expect(canRetry(fax({ status: 'failed' }))).toBe(false);
		expect(canCancel({ ...out, status: 'queued' })).toBe(true);
		expect(canCancel(out)).toBe(false);
	});

	test('faxes on their way cannot be deleted', () => {
		expect(canDelete(fax())).toBe(true);
		expect(canDelete(fax({ status: 'receiving' }))).toBe(false);
		expect(canDelete(fax({ direction: 'out', status: 'sending' }))).toBe(false);
	});
});

describe('the file to send', () => {
	test('the input takes the types the server reads', () => {
		expect(fileAccept(limits)).toBe('image/png,.png,image/jpeg,.jpg,.jpeg,image/tiff,.tif,.tiff');
		expect(fileAccept({ ...limits, types: ['pdf', 'exe'] })).toBe('application/pdf,.pdf');
	});

	test('too large, empty and PDF without a reader are refused before upload', () => {
		const file = (size: number, name: string, type: string) =>
			new File([new Uint8Array(size)], name, { type });
		expect(fileProblem(file(10, 'a.png', 'image/png'), limits)).toBe('');
		expect(fileProblem(file(1001, 'a.png', 'image/png'), limits)).toBe('fax.file_too_large');
		expect(fileProblem(file(0, 'a.png', 'image/png'), limits)).toBe('fax.file_empty');
		expect(fileProblem(file(10, 'a.PDF', ''), limits)).toBe('fax.file_pdf_unsupported');
		expect(fileProblem(file(10, 'a.pdf', 'application/pdf'), { ...limits, pdf: true })).toBe('');
		expect(fileProblem(null, limits)).toBe('');
	});

	test('mail addresses split on lines, commas and semicolons', () => {
		expect(mailList(' a@example.com\nb@example.com, c@example.com;;\n')).toEqual([
			'a@example.com',
			'b@example.com',
			'c@example.com'
		]);
	});
});

describe('the fax settings', () => {
	test('values show the largest file in MB and give it back in bytes', () => {
		const v = faxValues(null);
		expect(v.max_upload_mb).toBe(20);
		expect(v.resolution).toBe('fine');
		expect(faxChange({ ...v, max_upload_mb: 5, attempts: 4 }, ['max_upload_mb', 'attempts'])).toEqual({
			max_upload_bytes: 5_000_000,
			attempts: 4
		});
	});
});

describe('the settings of mail to fax', () => {
	const saved: FaxMailSettings = {
		enabled: true,
		host: 'imap.example.com',
		port: 993,
		security: 'tls',
		username: 'fax@example.com',
		password_set: true,
		folder: 'INBOX',
		address: 'fax@example.com',
		number_in: 'address',
		authserv_id: 'mx.example.com',
		secrets: true,
		cover: true,
		max_per_hour: 20,
		poll_seconds: 60,
		delete: true,
		last_poll_at: null,
		last_error: ''
	};

	test('each PATCH gets only its own fields', () => {
		const v = { ...faxValues(null, saved), attempts: 4, mail_max_per_hour: 9, mail_enabled: false };
		const fields = ['attempts', 'mail_max_per_hour', 'mail_enabled'] as const;
		expect(faxChange(v, fields)).toEqual({ attempts: 4 });
		expect(mailChange(v, fields)).toEqual({ max_per_hour: 9, enabled: false });
	});

	test('an empty password keeps the stored one', () => {
		const v = faxValues(null, saved);
		expect(v.mail_password).toBe('');
		expect(mailChange(v, ['mail_password'])).toEqual({});
		expect(mailChange({ ...v, mail_password: 'new-one' }, ['mail_password'])).toEqual({
			password: 'new-one'
		});
	});

	test('a new server needs the password again', () => {
		const v = faxValues(null, saved);
		expect(mailNeedsPassword(v, saved)).toBe(false);
		expect(mailNeedsPassword({ ...v, mail_host: 'imap.example.net' }, saved)).toBe(true);
		expect(mailNeedsPassword({ ...v, mail_username: 'other@example.com' }, saved)).toBe(true);
		expect(mailNeedsPassword({ ...v, mail_port: 143 }, saved)).toBe(true);
		expect(mailNeedsPassword({ ...v, mail_host: 'imap.example.net', mail_password: 'typed' }, saved)).toBe(
			false
		);
		expect(
			mailNeedsPassword({ ...v, mail_host: 'imap.example.net' }, { ...saved, password_set: false })
		).toBe(false);
	});
});
