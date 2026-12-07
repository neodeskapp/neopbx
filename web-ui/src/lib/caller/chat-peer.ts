/**
 * Helpers for recent call and colleague actions: finding the chat account
 * behind a colleague's extension, checking whether an external number is
 * already in a phonebook, and prefilling the contact sheet from a call.
 */

import { listPeople, startConversation, type ChatPersonResult } from '#lib/api/chat.ts';
import { listPhonebook, type NumberKind } from '#lib/api/phonebook.ts';

export interface ContactPrefill {
	first_name: string;
	last_name: string;
	company: string;
	email: string;
	numbers: Partial<Record<NumberKind, string>>;
}

/** Digits of a phone number without a leading 00 or 0 trunk prefix. */
function phoneDigits(s: string): string {
	return s.replace(/\D/g, '').replace(/^00/, '').replace(/^0/, '');
}

/** True when two phone numbers refer to the same subscriber number. */
export function samePhoneNumber(a: string, b: string): boolean {
	const da = phoneDigits(a);
	const db = phoneDigits(b);
	if (!da || !db) return false;
	return da === db || (da.length >= 6 && db.length >= 6 && (da.endsWith(db) || db.endsWith(da)));
}

/** Finds the reachable chat account behind an internal extension number. */
export async function findChatPeer(
	extensionNumber: string,
	signal?: AbortSignal
): Promise<ChatPersonResult | null> {
	const ext = extensionNumber.trim();
	if (!ext) return null;
	const page = await listPeople(ext, signal);
	return page.items.find((p) => p.extension === ext) ?? null;
}

/** Opens (or creates) a direct chat conversation with an account and returns its id. */
export async function openDirectChat(accountId: string): Promise<string> {
	const conv = await startConversation({ kind: 'direct', account_id: accountId });
	return conv.id;
}

/** Reports whether the number is already stored in the personal or company phonebook. */
export async function isNumberInPhonebook(number: string, signal?: AbortSignal): Promise<boolean> {
	const q = number.trim();
	if (!q) return false;
	const page = await listPhonebook({ search: q, limit: 20 }, signal);
	return page.items.some((e) => e.numbers.some((n) => samePhoneNumber(n.number, q)));
}

/**
 * Prefills the add-contact sheet from a call's caller name and number.
 * Two plain words go into first and last name; a single word, a company
 * name with "&" or three or more words goes into company.
 */
export function prefillContact(name: string, number: string): ContactPrefill {
	const clean = name.trim();
	const parts = clean ? clean.split(/\s+/) : [];
	let first_name = '';
	let last_name = '';
	let company = '';
	if (parts.length === 2 && !clean.includes('&')) {
		first_name = parts[0] ?? '';
		last_name = parts[1] ?? '';
	} else if (clean) {
		company = clean;
	}
	return {
		first_name,
		last_name,
		company,
		email: '',
		numbers: number.trim() ? { work: number.trim() } : {}
	};
}
