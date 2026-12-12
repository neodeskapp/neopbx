/**
 * The fax list's logic without state, shared by the web caller's Fax tab
 * and the console's fax page: who is on the other side of a fax, whether
 * it matches a search, where a live fax stands in plain words, and how
 * far its pages are.
 */

import type { Fax } from '#lib/api/fax.ts';
import { formatNumber, formatPhone, formatTime } from '#lib/i18n/format.ts';
import { t } from '#lib/i18n/i18n.svelte.ts';

/**
 * Where a fax that goes out or comes in stands. The server reports the
 * status (queued, sending, receiving, sent, failed); the steps inside a
 * call (dialling, connected, which page at which speed) come from the
 * fax's live progress once the server sends it, and are drawn the same
 * way from either source.
 */
export interface FaxProgress {
	phase: 'waiting' | 'dialling' | 'connected' | 'pages' | 'retry' | 'done' | 'failed';
	/** The page being sent or received, 1 for the first */
	page: number;
	/** All pages; 0 while a received fax's count is not known */
	pages: number;
	rateBps: number;
	/** A retry: when, which try and how many */
	retryAt: string | null;
	attempt: number;
	attempts: number;
	/** The reason of a retry or a failure: a code of fax.error */
	reason: string;
}

/** The members of a fax.changed message that say how far a fax got (docs/fax.md, Progress) */
export interface FaxStageMembers {
	direction?: 'in' | 'out';
	stage?: string;
	page?: number;
	pages?: number;
	rate_bps?: number;
	attempts?: number;
	max_attempts?: number;
	next_attempt_at?: string | null;
	error?: string;
}

/**
 * The live progress a fax.changed message carries, or null when the fax
 * is at rest (done, failed, cancelled, or no stage): then the fax's own
 * status, loaded again, says where it stands.
 */
export function progressOf(m: FaxStageMembers): FaxProgress | null {
	const base = {
		page: m.page ?? 0,
		pages: m.direction === 'in' ? 0 : (m.pages ?? 0),
		rateBps: m.rate_bps ?? 0,
		retryAt: null,
		attempt: (m.attempts ?? 0) + 1,
		attempts: m.max_attempts ?? 0,
		reason: m.error ?? ''
	};
	switch (m.stage) {
		case 'queued':
			return { ...base, phase: 'waiting' };
		case 'retry_wait':
			return { ...base, phase: 'retry', retryAt: m.next_attempt_at ?? null };
		case 'dialling':
			return { ...base, phase: 'dialling' };
		case 'connected':
			return { ...base, phase: 'connected' };
		case 'sending':
		case 'receiving':
			return { ...base, phase: 'pages' };
		default:
			return null;
	}
}

/** A received fax nobody opened */
export function isUnread(f: Fax): boolean {
	return f.direction === 'in' && f.status === 'received' && !f.read_at;
}

/** The fax is going out or coming in right now, or waits for its turn */
export function isLive(f: Fax, p?: FaxProgress): boolean {
	if (p) return p.phase !== 'done' && p.phase !== 'failed';
	return f.status === 'queued' || f.status === 'sending' || f.status === 'receiving';
}

/** The fax went wrong: it was not sent, or nothing arrived */
export function isFailed(f: Fax, p?: FaxProgress): boolean {
	return p ? p.phase === 'failed' : f.status === 'failed';
}

/** Who is on the other side: the name the fax carries, a known name of the number, or the number */
export function nameOf(f: Fax, known: (number: string) => string = () => ''): string {
	if (f.remote_name) return f.remote_name;
	const name = f.remote_number ? known(f.remote_number) : '';
	if (name) return name;
	return f.remote_number ? formatPhone(f.remote_number) : t('fax.unknown_number');
}

/** The digits of a number in its national form, so 030 23125 993 and +49 30 23125993 are one */
export function numberKey(n: string): string {
	const d = n.replace(/[^\d+]/g, '');
	if (d.startsWith('+49')) return '0' + d.slice(3);
	if (d.startsWith('0049')) return '0' + d.slice(4);
	return d;
}

/** The search of the list: the name, the subject, the box, or three or more digits of the number */
export function matches(f: Fax, name: string, box: string, query: string): boolean {
	const q = query.trim().toLowerCase();
	if (!q) return true;
	if (name.toLowerCase().includes(q)) return true;
	if (f.subject.toLowerCase().includes(q) || box.toLowerCase().includes(q)) return true;
	const digits = q.replace(/[^\d]/g, '');
	if (digits.length < 3 || /[a-z]/.test(q)) return false;
	return numberKey(f.remote_number).includes(numberKey(q));
}

function kbit(bps: number): string {
	return formatNumber(bps / 1000, { maximumFractionDigits: 1 });
}

/** The one line that says where a fax stands, in plain words; empty for a fax that is simply there */
export function stateText(f: Fax, p?: FaxProgress): string {
	if (p) {
		switch (p.phase) {
			case 'waiting':
				return t('caller.fax.progress.waiting');
			case 'dialling':
				return t('caller.fax.progress.dialling');
			case 'connected':
				return t('caller.fax.progress.connected');
			case 'pages':
				return p.pages
					? t(f.direction === 'in' ? 'caller.fax.progress.receiving_of' : 'caller.fax.progress.sending_of', {
							page: p.page,
							pages: p.pages,
							speed: kbit(p.rateBps)
						})
					: t('caller.fax.progress.receiving', { page: p.page, speed: kbit(p.rateBps) });
			case 'retry':
				return t('caller.fax.progress.retry', {
					reason: reasonText(p.reason),
					time: p.retryAt ? formatTime(p.retryAt) : '',
					attempt: p.attempt,
					attempts: p.attempts
				});
			case 'done':
				return '';
			case 'failed':
				return failedText(f, p.reason);
		}
	}
	switch (f.status) {
		case 'queued':
			if (f.attempts > 0 && f.next_attempt_at)
				return t('caller.fax.progress.retry', {
					reason: reasonText(f.error),
					time: formatTime(f.next_attempt_at),
					attempt: f.attempts + 1,
					attempts: f.max_attempts
				});
			return t('caller.fax.progress.waiting');
		case 'sending':
			return t('fax.status_sending');
		case 'receiving':
			return t('fax.status_receiving');
		case 'failed':
			return failedText(f, f.error);
		case 'cancelled':
			return t('fax.status_cancelled');
		default:
			return f.error === 'incomplete' ? t('fax.error.incomplete') : '';
	}
}

/** The reasons a retry names in a word or two */
const RETRY_REASONS: Record<string, string> = {
	busy: 'caller.fax.reason.busy',
	no_answer: 'caller.fax.reason.no_answer',
	unavailable: 'caller.fax.reason.unavailable',
	trunks_failed: 'caller.fax.reason.trunks_failed',
	fax_failed: 'caller.fax.reason.fax_failed',
	hung_up: 'caller.fax.reason.hung_up',
	timeout: 'caller.fax.reason.timeout'
};

function reasonText(code: string): string {
	return t(RETRY_REASONS[code] ?? 'caller.fax.reason.failed');
}

function failedText(f: Fax, code: string): string {
	const reason = t(`fax.error.${code || 'failed'}`);
	return t(f.direction === 'in' ? 'caller.fax.progress.not_received' : 'caller.fax.progress.failed', {
		reason
	});
}

/** How far the fax is, 0 to 1, for the meter of a live fax; null when nothing moves */
export function share(f: Fax, p?: FaxProgress): number | null {
	if (!p || !isLive(f, p)) return null;
	if (p.phase === 'pages') return p.pages ? (p.page - 0.5) / p.pages : null;
	if (p.phase === 'connected') return 0.02;
	if (p.phase === 'dialling') return 0;
	return null;
}
