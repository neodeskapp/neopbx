/**
 * The extension list's view in the address (/extensions?q=&department=&status=&link=&page=)
 * and the request it makes. Pure, unit tested.
 */

import type { ExtensionQuery } from '#lib/api/extensions.ts';

export type StatusFilter = '' | 'on' | 'off';
export type LinkFilter = '' | 'person' | 'none';

export interface ExtensionListView {
	q: string;
	department: string;
	status: StatusFilter;
	link: LinkFilter;
	page: number;
}

export const EMPTY_VIEW: ExtensionListView = { q: '', department: '', status: '', link: '', page: 1 };

/** Reads the view; anything that does not read falls back to "all" */
export function extensionViewFromParams(p: Pick<URLSearchParams, 'get'>): ExtensionListView {
	const status = p.get('status');
	const link = p.get('link');
	const page = Number(p.get('page'));
	return {
		q: (p.get('q') ?? '').trim(),
		department: /^\d+$/.test(p.get('department') ?? '') ? (p.get('department') as string) : '',
		status: status === 'on' || status === 'off' ? status : '',
		link: link === 'person' || link === 'none' ? link : '',
		page: Number.isInteger(page) && page > 1 ? page : 1
	};
}

/** The address part of a view, without what is at its default ("" for none) */
export function extensionViewSearch(v: ExtensionListView): string {
	const p = new URLSearchParams();
	if (v.q) p.set('q', v.q);
	if (v.department) p.set('department', v.department);
	if (v.status) p.set('status', v.status);
	if (v.link) p.set('link', v.link);
	if (v.page > 1) p.set('page', String(v.page));
	const s = p.toString();
	return s ? `?${s}` : '';
}

/** Whether a filter hides part of the list */
export function filtered(v: ExtensionListView): boolean {
	return !!(v.q || v.department || v.status || v.link);
}

/** The request of a view */
export function extensionQuery(v: ExtensionListView, pageSize: number): ExtensionQuery {
	return {
		q: v.q,
		department_id: v.department,
		enabled: v.status === 'on' ? 'true' : v.status === 'off' ? 'false' : '',
		linked: v.link === 'person' ? 'true' : v.link === 'none' ? 'false' : '',
		limit: pageSize,
		offset: (v.page - 1) * pageSize
	};
}

/** The number plan's view in the address (/extensions/plan?department=&q=&page=) */
export interface PlanView {
	department: string;
	q: string;
	page: number;
}

export function planViewFromParams(p: Pick<URLSearchParams, 'get'>): PlanView {
	const page = Number(p.get('page'));
	return {
		department: /^\d+$/.test(p.get('department') ?? '') ? (p.get('department') as string) : '',
		q: (p.get('q') ?? '').trim(),
		page: Number.isInteger(page) && page > 1 ? page : 1
	};
}

export function planViewSearch(v: PlanView): string {
	const p = new URLSearchParams();
	if (v.department) p.set('department', v.department);
	if (v.q) p.set('q', v.q);
	if (v.page > 1) p.set('page', String(v.page));
	const s = p.toString();
	return s ? `?${s}` : '';
}

/**
 * Rooms and doors (/admin/devices/rooms) lists the extensions of no person
 * unless the address says otherwise: no link is "none", link=all is every
 * extension.
 */
export function roomsViewFromParams(p: Pick<URLSearchParams, 'get'>): ExtensionListView {
	const v = extensionViewFromParams(p);
	const raw = p.get('link');
	return { ...v, link: raw === null ? 'none' : raw === 'all' ? '' : v.link };
}

/** The address part of a Rooms and doors view: "none" is the default, every extension is link=all */
export function roomsViewSearch(v: ExtensionListView): string {
	const p = new URLSearchParams(
		extensionViewSearch({ ...v, link: v.link === 'none' ? '' : v.link }).slice(1)
	);
	if (v.link === '') p.set('link', 'all');
	const order = ['q', 'department', 'status', 'link', 'page'];
	const sorted = new URLSearchParams([...p].sort((a, b) => order.indexOf(a[0]) - order.indexOf(b[0])));
	const s = sorted.toString();
	return s ? `?${s}` : '';
}
