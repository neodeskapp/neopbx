/**
 * The presence rules of a department without DOM: the departments it can
 * share its presence with, and whether the shares changed.
 */

import type { Department } from '#lib/api/departments.ts';

/** The other departments as checkbox choices, by name; the department itself is never one */
export function shareChoices(
	all: readonly Department[],
	self: Pick<Department, 'id'>
): { value: string; title: string }[] {
	return all
		.filter((d) => d.id !== self.id)
		.map((d) => ({ value: d.id, title: d.name }))
		.sort((a, b) => a.title.localeCompare(b.title));
}

/** Whether two lists of department ids differ, in any order */
export function sharesChanged(before: readonly string[], after: readonly string[]): boolean {
	if (before.length !== after.length) return true;
	const a = new Set(before);
	return after.some((id) => !a.has(id));
}
