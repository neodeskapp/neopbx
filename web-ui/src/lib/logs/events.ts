/**
 * The event log's logic without a DOM: the view in the address, the query
 * it sends (days as instants in the reader's zone), and the words and
 * tones of levels and sources.
 */

import type { EventQuery, Level } from '#lib/api/logs.ts';
import { LEVELS, SOURCES } from '#lib/api/logs.ts';
import { dayStart, shiftDay } from '#lib/i18n/format.ts';

export interface EventsView {
	level: string;
	source: string;
	search: string;
	/** Days as YYYY-MM-DD in the reader's zone, '' for open */
	from: string;
	to: string;
	page: number;
}

export const EMPTY_EVENTS_VIEW: EventsView = { level: '', source: '', search: '', from: '', to: '', page: 1 };

const DAY = /^\d{4}-\d{2}-\d{2}$/;

export function eventsViewFromParams(p: Pick<URLSearchParams, 'get'>): EventsView {
	const day = (name: string) => {
		const v = p.get(name) ?? '';
		return DAY.test(v) ? v : '';
	};
	const level = p.get('level') ?? '';
	const source = p.get('source') ?? '';
	const page = Number.parseInt(p.get('page') ?? '1', 10);
	return {
		level: (LEVELS as readonly string[]).includes(level) ? level : '',
		source: (SOURCES as readonly string[]).includes(source) ? source : '',
		search: (p.get('search') ?? '').trim().slice(0, 100),
		from: day('from'),
		to: day('to'),
		page: Number.isFinite(page) && page > 0 ? page : 1
	};
}

export function eventsViewSearch(v: EventsView): string {
	const q = new URLSearchParams();
	if (v.level) q.set('level', v.level);
	if (v.source) q.set('source', v.source);
	if (v.search) q.set('search', v.search);
	if (v.from) q.set('from', v.from);
	if (v.to) q.set('to', v.to);
	if (v.page > 1) q.set('page', String(v.page));
	const s = q.toString();
	return s ? `?${s}` : '';
}

/** The query of a view: whole days in the reader's zone as instants */
export function eventQuery(v: EventsView): EventQuery {
	const q: EventQuery = {};
	if (v.level) q.level = v.level;
	if (v.source) q.source = v.source;
	if (v.search) q.search = v.search;
	const from = v.from ? dayStart(v.from) : null;
	const to = v.to ? dayStart(shiftDay(v.to, 1)) : null;
	if (from) q.from = from.toISOString();
	if (to) q.to = to.toISOString();
	return q;
}

export const LEVEL_KEY: Readonly<Record<string, string>> = {
	error: 'logs.level_error',
	warning: 'logs.level_warning',
	info: 'logs.level_info'
};

export const SOURCE_KEY: Readonly<Record<string, string>> = {
	server: 'logs.source_server',
	asterisk: 'logs.source_asterisk',
	trunk: 'logs.source_trunk',
	certificate: 'logs.source_certificate',
	backup: 'logs.source_backup',
	security: 'logs.source_security',
	reports: 'logs.source_reports',
	updates: 'logs.source_updates',
	storage: 'logs.source_storage',
	failover: 'logs.source_failover',
	accounts: 'logs.source_accounts'
};

export function levelTone(level: Level | string): 'danger' | 'warning' | 'neutral' {
	if (level === 'error') return 'danger';
	if (level === 'warning') return 'warning';
	return 'neutral';
}
