/**
 * The phonebooks: /api/phonebook (the own and the company book, search,
 * import and export) and /api/phonebook/lookup (whose number a call
 * shows). Shapes as in openapi.json (PhonebookEntry, PhonebookEntryPage,
 * PhonebookLookup, PhonebookImport); docs/phonebook.md describes them.
 *
 *   GET    /api/phonebook             list and search
 *   POST   /api/phonebook             add
 *   GET    /api/phonebook/{id}        one entry
 *   PATCH  /api/phonebook/{id}        change
 *   DELETE /api/phonebook/{id}        delete
 *   GET    /api/phonebook/lookup      who a number belongs to
 *   POST   /api/phonebook/import      CSV or vCard into a book
 *   GET    /api/phonebook/export      a book as CSV or vCard
 */

import * as v from 'valibot';
import { link } from '#lib/nav.ts';
import { api, Ok, wrapped } from './client.ts';
import { LookupContact } from './lookup.ts';
import { pageOf } from './users.ts';

export const NUMBER_KINDS = ['work', 'mobile', 'home', 'fax', 'other'] as const;
export type NumberKind = (typeof NUMBER_KINDS)[number];
export type PhonebookScope = 'personal' | 'company';

export const PhonebookNumber = v.object({
	kind: v.picklist(NUMBER_KINDS),
	/** E.164 in answers */
	number: v.string()
});
export type PhonebookNumber = v.InferOutput<typeof PhonebookNumber>;

export const PhonebookEntry = v.object({
	id: v.string(),
	scope: v.picklist(['personal', 'company']),
	department_id: v.nullable(v.string()),
	first_name: v.string(),
	last_name: v.string(),
	company: v.string(),
	email: v.string(),
	numbers: v.array(PhonebookNumber),
	display_name: v.string(),
	can_edit: v.boolean(),
	created_at: v.string(),
	updated_at: v.string()
});
export type PhonebookEntry = v.InferOutput<typeof PhonebookEntry>;

export const PhonebookEntryPage = pageOf(PhonebookEntry);
export type PhonebookEntryPage = v.InferOutput<typeof PhonebookEntryPage>;

export const PhonebookLookup = v.object({
	number: v.string(),
	/** provider: a lookup provider knows it, with contact (docs/lookup.md) */
	source: v.picklist(['', 'extension', 'personal', 'company', 'provider']),
	name: v.string(),
	company: v.string(),
	kind: v.string(),
	entry_id: v.nullable(v.string()),
	extension_id: v.nullable(v.string()),
	contact: v.nullable(LookupContact)
});
export type PhonebookLookup = v.InferOutput<typeof PhonebookLookup>;

export const PhonebookImport = v.object({
	format: v.picklist(['csv', 'vcard']),
	read: v.number(),
	created: v.number(),
	skipped: v.array(v.object({ line: v.number(), code: v.string(), message: v.string() }))
});
export type PhonebookImport = v.InferOutput<typeof PhonebookImport>;

export interface PhonebookInput {
	first_name: string;
	last_name: string;
	company: string;
	email: string;
	numbers: { kind: NumberKind; number: string }[];
}

export interface PhonebookQuery {
	scope?: PhonebookScope;
	search?: string;
	limit?: number;
	offset?: number;
}

export function listPhonebook(query: PhonebookQuery, signal?: AbortSignal): Promise<PhonebookEntryPage> {
	return api(wrapped(PhonebookEntryPage), '/api/phonebook', { query: { ...query }, signal });
}

export function createPhonebookEntry(scope: PhonebookScope, input: PhonebookInput): Promise<PhonebookEntry> {
	return api(wrapped(PhonebookEntry), '/api/phonebook', { method: 'POST', body: { scope, ...input } });
}

export function updatePhonebookEntry(id: string, input: Partial<PhonebookInput>): Promise<PhonebookEntry> {
	return api(wrapped(PhonebookEntry), `/api/phonebook/${encodeURIComponent(id)}`, {
		method: 'PATCH',
		body: input
	});
}

export async function deletePhonebookEntry(id: string): Promise<void> {
	await api(Ok, `/api/phonebook/${encodeURIComponent(id)}`, { method: 'DELETE' });
}

export function lookupNumber(number: string, signal?: AbortSignal): Promise<PhonebookLookup> {
	return api(wrapped(PhonebookLookup), '/api/phonebook/lookup', { query: { number }, signal });
}

export function importPhonebook(scope: PhonebookScope, file: File): Promise<PhonebookImport> {
	const body = new FormData();
	body.append('file', file);
	return api(wrapped(PhonebookImport), '/api/phonebook/import', { method: 'POST', query: { scope }, body });
}

/** The address of a book's export, for a download link */
export function exportAddress(scope: PhonebookScope, format: 'csv' | 'vcard'): string {
	return link(`/api/phonebook/export?scope=${scope}&format=${format}`);
}
