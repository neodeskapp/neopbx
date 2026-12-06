/**
 * Words and helpers of the contacts: the language key of each number
 * kind, and the number a call to an entry dials first.
 */

import type { NumberKind, PhonebookEntry } from '#lib/api/phonebook.ts';

export const KIND_KEY: Record<NumberKind, string> = {
	work: 'webcaller.contacts.kind_work',
	mobile: 'webcaller.contacts.kind_mobile',
	home: 'webcaller.contacts.kind_home',
	fax: 'webcaller.contacts.kind_fax',
	other: 'webcaller.contacts.kind_other'
};

/** The number a call to the entry dials: work, then mobile, home, other; never a fax. */
export function firstNumber(e: Pick<PhonebookEntry, 'numbers'>): string {
	for (const k of ['work', 'mobile', 'home', 'other'] as const) {
		const n = e.numbers.find((x) => x.kind === k);
		if (n) return n.number;
	}
	return '';
}
