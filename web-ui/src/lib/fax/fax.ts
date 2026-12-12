/**
 * The fax page's logic without DOM: the view in the address, the word and
 * tone of a fax's state, the text of an error code, what a file input
 * takes. Unit tested in tests/unit/fax.
 */

import type { Fax, FaxBox, FaxDetection, FaxLimits, FaxLineDetection } from '#lib/api/fax.ts';

export const FAX_TABS = ['received', 'sent', 'boxes'] as const;
export type FaxTab = (typeof FAX_TABS)[number];

export interface FaxView {
	tab: FaxTab;
	/** A box id, '' for all boxes one sees */
	box: string;
	/** A status of the tab, '' for all */
	status: string;
	unread: boolean;
	page: number;
}

const RECEIVED_STATUSES = ['received', 'receiving', 'failed'];
const SENT_STATUSES = ['queued', 'sending', 'sent', 'failed', 'cancelled'];

/** The statuses a tab filters by, in the order the filter lists them */
export function tabStatuses(tab: FaxTab): readonly string[] {
	return tab === 'sent' ? SENT_STATUSES : tab === 'received' ? RECEIVED_STATUSES : [];
}

/** The view from the address: ?tab=&box=&status=&unread=1&page= */
export function faxViewFromParams(params: Pick<URLSearchParams, 'get'>): FaxView {
	const raw = params.get('tab') ?? '';
	const tab: FaxTab = (FAX_TABS as readonly string[]).includes(raw) ? (raw as FaxTab) : 'received';
	const status = params.get('status') ?? '';
	return {
		tab,
		box: /^\d+$/.test(params.get('box') ?? '') ? (params.get('box') as string) : '',
		status: tabStatuses(tab).includes(status) ? status : '',
		unread: tab === 'received' && params.get('unread') === '1',
		page: Math.max(1, Math.floor(Number(params.get('page'))) || 1)
	};
}

/** The address of a view; defaults are left out */
export function faxViewQuery(view: FaxView): string {
	const parts: string[] = [];
	if (view.tab !== 'received') parts.push(`tab=${view.tab}`);
	if (view.box) parts.push(`box=${view.box}`);
	if (view.status) parts.push(`status=${view.status}`);
	if (view.unread) parts.push('unread=1');
	if (view.page > 1) parts.push(`page=${view.page}`);
	return parts.length ? `?${parts.join('&')}` : '';
}

export type Tone = 'good' | 'waiting' | 'neutral' | 'warning' | 'danger';

/** The text keys of the states, named literally for the language check */
export const STATUS_KEY = {
	receiving: 'fax.status_receiving',
	received: 'fax.status_received',
	unread: 'fax.status_unread',
	incomplete: 'fax.status_incomplete',
	queued: 'fax.status_queued',
	retrying: 'fax.status_retrying',
	sending: 'fax.status_sending',
	sent: 'fax.status_sent',
	failed: 'fax.status_failed',
	cancelled: 'fax.status_cancelled'
} as const;

/** How a fax's state reads: the word and its tone */
export function faxState(f: Fax): { key: string; tone: Tone } {
	switch (f.status) {
		case 'received':
			if (f.error) return { key: STATUS_KEY.incomplete, tone: 'warning' };
			return f.read_at
				? { key: STATUS_KEY.received, tone: 'neutral' }
				: { key: STATUS_KEY.unread, tone: 'good' };
		case 'receiving':
			return { key: STATUS_KEY.receiving, tone: 'waiting' };
		case 'queued':
			return f.attempts > 0
				? { key: STATUS_KEY.retrying, tone: 'warning' }
				: { key: STATUS_KEY.queued, tone: 'waiting' };
		case 'sending':
			return { key: STATUS_KEY.sending, tone: 'waiting' };
		case 'sent':
			return { key: STATUS_KEY.sent, tone: 'good' };
		case 'cancelled':
			return { key: STATUS_KEY.cancelled, tone: 'neutral' };
		default:
			return { key: STATUS_KEY.failed, tone: 'danger' };
	}
}

/** The text keys of the error codes (fax.Fax.error), named literally */
export const ERROR_KEY: Readonly<Record<string, string>> = {
	busy: 'fax.error.busy',
	no_answer: 'fax.error.no_answer',
	unavailable: 'fax.error.unavailable',
	trunks_failed: 'fax.error.trunks_failed',
	no_route: 'fax.error.no_route',
	barred: 'fax.error.barred',
	blocked: 'fax.error.blocked',
	refused: 'fax.error.refused',
	unknown_number: 'fax.error.unknown_number',
	fax_failed: 'fax.error.fax_failed',
	hung_up: 'fax.error.hung_up',
	timeout: 'fax.error.timeout',
	incomplete: 'fax.error.incomplete',
	no_pages: 'fax.error.no_pages',
	too_large: 'fax.error.too_large',
	no_extension: 'fax.error.no_extension',
	recipient_invalid: 'fax.error.recipient_invalid',
	sender_left: 'fax.error.sender_left',
	cancelled: 'fax.error.cancelled',
	failed: 'fax.error.failed',
	not_a_fax: 'fax.error.not_a_fax',
	negotiation_failed: 'fax.error.negotiation_failed',
	line_dropped: 'fax.error.line_dropped',
	transmission_failed: 'fax.error.transmission_failed',
	document_error: 'fax.error.document_error',
	interrupted: 'fax.error.interrupted',
	maybe_sent: 'fax.error.maybe_sent',
	// The refusals of a number take the texts of the API's refusals.
	number_not_allowed: 'api_errors.fax_number_not_allowed',
	number_unreachable: 'api_errors.fax_number_unreachable',
	recipient_emergency: 'api_errors.fax_recipient_emergency',
	recipient_internal: 'api_errors.fax_recipient_internal'
};

/** The text keys of a fax's stage (fax.Fax.stage), named literally */
export const STAGE_KEY = {
	queued: 'fax.stage.queued',
	retry_wait: 'fax.stage.retry_wait',
	dialling: 'fax.stage.dialling',
	connected: 'fax.stage.connected',
	sending: 'fax.stage.sending',
	receiving: 'fax.stage.receiving',
	done: 'fax.stage.done',
	failed: 'fax.stage.failed',
	cancelled: 'fax.stage.cancelled'
} as const;

/** The text keys of a running fax's page and of its next try */
export const PROGRESS_KEY = {
	pageOf: 'fax.progress.page_of',
	page: 'fax.progress.page',
	retryAt: 'fax.progress.retry_at'
} as const;

/** The text key of why a fax failed, '' when it went well */
export function errorKey(code: string): string {
	if (!code) return '';
	return ERROR_KEY[code] ?? 'fax.error.failed';
}

/** The text keys of who reads a box */
export const KIND_KEY = {
	user: 'fax.kind_user',
	department: 'fax.kind_department',
	shared: 'fax.kind_shared'
} as const;

export const KIND_HINT_KEY = {
	user: 'fax.kind_user_hint',
	department: 'fax.kind_department_hint',
	shared: 'fax.kind_shared_hint'
} as const;

/** A sent fax that failed or was cancelled can go again */
export function canRetry(f: Fax): boolean {
	return f.direction === 'out' && (f.status === 'failed' || f.status === 'cancelled');
}

/** A fax waiting in the queue can be cancelled */
export function canCancel(f: Fax): boolean {
	return f.direction === 'out' && f.status === 'queued';
}

/** Received and sent faxes can be deleted, unless they are on their way */
export function canDelete(f: Fax): boolean {
	return f.status !== 'sending' && f.status !== 'receiving';
}

const MIME: Readonly<Record<string, string>> = {
	pdf: 'application/pdf,.pdf',
	png: 'image/png,.png',
	jpeg: 'image/jpeg,.jpg,.jpeg',
	gif: 'image/gif,.gif',
	webp: 'image/webp,.webp',
	bmp: 'image/bmp,.bmp',
	tiff: 'image/tiff,.tif,.tiff'
};

/** The accept attribute of the file input: the types the server takes */
export function fileAccept(limits: FaxLimits | null): string {
	const types = limits?.types ?? ['pdf', 'png', 'jpeg'];
	return types
		.map((k) => MIME[k])
		.filter(Boolean)
		.join(',');
}

/** Why a picked file cannot go, as a text key; '' when it may */
export function fileProblem(file: File | null, limits: FaxLimits | null): string {
	if (!file || !limits) return '';
	if (file.size > limits.max_upload_bytes) return 'fax.file_too_large';
	if (file.size === 0) return 'fax.file_empty';
	const isPDF = file.type === 'application/pdf' || /\.pdf$/i.test(file.name);
	if (isPDF && !limits.pdf) return 'fax.file_pdf_unsupported';
	return '';
}

/** Mail addresses from a text: one per line or separated by commas */
export function mailList(text: string): string[] {
	return text
		.split(/[\n,;]+/)
		.map((s) => s.trim())
		.filter(Boolean);
}

/** The boxes one may send from, by name */
export function sendableBoxes(boxes: FaxBox[]): FaxBox[] {
	return [...boxes].sort((a, b) => a.name.localeCompare(b.name));
}

/**
 * A row of the fax detection table: a number, or a line whose calls for no
 * entered number listen. key is unique across both, as is a choice of the
 * dialog ('did:<id>', 'line:<id>').
 */
export interface DetectionRow {
	key: string;
	kind: 'number' | 'line';
	id: string;
	/** The number in E.164, or the line's name */
	name: string;
	box_id: string;
	box_name: string;
	/**
	 * Why the line's last calls did not reach it: 'unmatched' for a number
	 * none of them was for while some were for no entered number, 'matched'
	 * for a line whose calls were all for entered numbers, '' when it got
	 * some. count is how many calls were looked at, unmatched how many were
	 * for no entered number.
	 */
	missed: '' | 'unmatched' | 'matched';
	count: number;
	unmatched: number;
}

/** The numbers first, by number, then the lines, by name, as the server sorts each */
export function detectionRows(
	numbers: readonly FaxDetection[],
	lines: readonly FaxLineDetection[]
): DetectionRow[] {
	return [
		...numbers.map((d) => ({
			key: `did:${d.did_id}`,
			kind: 'number' as const,
			id: d.did_id,
			name: d.did_number,
			box_id: d.box_id,
			box_name: d.box_name,
			missed:
				d.last_calls > 0 && d.last_calls_matched === 0 && d.last_calls_unmatched > 0
					? ('unmatched' as const)
					: ('' as const),
			count: d.last_calls,
			unmatched: d.last_calls_unmatched
		})),
		...lines.map((l) => ({
			key: `line:${l.trunk_id}`,
			kind: 'line' as const,
			id: l.trunk_id,
			name: l.trunk_name,
			box_id: l.box_id,
			box_name: l.box_name,
			missed: l.last_calls > 0 && l.last_calls_unmatched === 0 ? ('matched' as const) : ('' as const),
			count: l.last_calls,
			unmatched: l.last_calls_unmatched
		}))
	];
}

/** Splits a choice of the detection dialog ('did:4', 'line:2'); null for anything else */
export function parseDetectionChoice(v: string): { kind: 'number' | 'line'; id: string } | null {
	const [kind, id] = v.split(':', 2);
	if (!id) return null;
	if (kind === 'did') return { kind: 'number', id };
	if (kind === 'line') return { kind: 'line', id };
	return null;
}
