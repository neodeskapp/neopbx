/**
 * Lookup providers: the systems the server asks who a number belongs to,
 * NeoDesk first (docs/lookup.md). Shapes as in openapi.json
 * (LookupProvider, LookupProviderPage, LookupTemplatePage, LookupMapping,
 * LookupContact, LookupContactPage, LookupTest).
 *
 *   GET    /api/lookup/templates                the shipped templates
 *   GET    /api/lookup/providers                the providers in their order
 *   POST   /api/lookup/providers                add (step-up for sessions)
 *   PUT    /api/lookup/providers/order          a new order (step-up)
 *   GET    /api/lookup/providers/{id}           one provider
 *   PATCH  /api/lookup/providers/{id}           change (step-up)
 *   DELETE /api/lookup/providers/{id}           remove (step-up)
 *   POST   /api/lookup/providers/{id}/test      ask about a number
 *   GET    /api/lookup/search                   contacts by a text
 *   POST   /api/lookup/providers/{id}/contacts  a new contact
 */

import * as v from 'valibot';
import { Ok, api, wrapped } from './client.ts';
import { pageOf } from './users.ts';

export const AUTH_KINDS = ['none', 'api_key', 'bearer', 'basic'] as const;
export type AuthKind = (typeof AUTH_KINDS)[number];

export const NUMBER_FORMATS = ['e164', 'e164_no_plus', 'national', 'international_00'] as const;

export const LookupRequest = v.object({
	method: v.picklist(['GET', 'POST', 'PUT', 'PATCH']),
	path: v.string(),
	headers: v.array(v.object({ name: v.string(), value: v.string() })),
	content_type: v.string(),
	body: v.string(),
	answer: v.picklist(['json', 'xml']),
	items: v.string()
});
export type LookupRequest = v.InferOutput<typeof LookupRequest>;

export const LookupMapping = v.object({
	number_formats: v.array(v.picklist(NUMBER_FORMATS)),
	lookup: LookupRequest,
	contact: v.object({
		id: v.string(),
		name: v.string(),
		first_name: v.string(),
		last_name: v.string(),
		company: v.string(),
		email: v.string(),
		open_url: v.string(),
		open_url_template: v.string(),
		fields: v.array(v.object({ label: v.string(), path: v.string() })),
		devices: v.nullable(
			v.object({
				items: v.string(),
				id: v.string(),
				name: v.string(),
				online: v.string(),
				open_url: v.string()
			})
		)
	}),
	search: v.nullable(LookupRequest),
	create: v.nullable(LookupRequest),
	journal: v.nullable(LookupRequest)
});
export type LookupMapping = v.InferOutput<typeof LookupMapping>;

export const LookupTemplate = v.object({
	id: v.string(),
	auth_kind: v.string(),
	auth_header: v.string(),
	mapping: LookupMapping
});
export type LookupTemplate = v.InferOutput<typeof LookupTemplate>;
export const LookupTemplatePage = pageOf(LookupTemplate);

export const LookupStatus = v.object({
	last_lookup_at: v.nullable(v.string()),
	/** A failure code: timeout, address_refused, ...; "" when it answered */
	last_error: v.string(),
	last_error_at: v.nullable(v.string()),
	last_journal_at: v.nullable(v.string()),
	last_journal_error: v.string(),
	last_journal_error_at: v.nullable(v.string())
});
export type LookupStatus = v.InferOutput<typeof LookupStatus>;

export const LookupProvider = v.object({
	id: v.string(),
	name: v.string(),
	template: v.string(),
	enabled: v.boolean(),
	position: v.number(),
	base_url: v.string(),
	auth_kind: v.picklist(AUTH_KINDS),
	auth_header: v.string(),
	auth_query: v.string(),
	auth_username: v.string(),
	secret_set: v.boolean(),
	allowed_networks: v.array(v.string()),
	department_ids: v.array(v.string()),
	timeout_ms: v.number(),
	cache_seconds: v.number(),
	log_calls: v.boolean(),
	mapping: LookupMapping,
	status: LookupStatus,
	created_at: v.string(),
	updated_at: v.string()
});
export type LookupProvider = v.InferOutput<typeof LookupProvider>;
export const LookupProviderPage = pageOf(LookupProvider);
export type LookupProviderPage = v.InferOutput<typeof LookupProviderPage>;

export const LookupDevice = v.object({
	id: v.string(),
	name: v.string(),
	/** null when the provider does not say */
	online: v.nullable(v.boolean()),
	/** An http or https link, such as a NeoDesk remote session; "" for none */
	open_url: v.string()
});
export type LookupDevice = v.InferOutput<typeof LookupDevice>;

export const LookupContact = v.object({
	provider_id: v.string(),
	provider_name: v.string(),
	id: v.string(),
	name: v.string(),
	company: v.string(),
	email: v.string(),
	open_url: v.string(),
	fields: v.array(v.object({ label: v.string(), value: v.string() })),
	devices: v.array(LookupDevice)
});
export type LookupContact = v.InferOutput<typeof LookupContact>;
export const LookupContactPage = pageOf(LookupContact);

export const LookupTest = v.object({
	number: v.string(),
	found: v.boolean(),
	contact: v.nullable(LookupContact),
	requests: v.array(
		v.object({
			method: v.string(),
			url: v.string(),
			status: v.number(),
			duration_ms: v.number(),
			error: v.string()
		})
	),
	duration_ms: v.number(),
	error: v.string()
});
export type LookupTest = v.InferOutput<typeof LookupTest>;

/** What a create or a change sends; a change sends only what changed. */
export interface LookupProviderInput {
	name?: string;
	template?: string;
	enabled?: boolean;
	base_url?: string;
	auth_kind?: AuthKind;
	auth_header?: string;
	auth_query?: string;
	auth_username?: string;
	/** Write-only: left out keeps it, "" removes it */
	secret?: string;
	allowed_networks?: string[];
	department_ids?: string[];
	timeout_ms?: number;
	cache_seconds?: number;
	log_calls?: boolean;
	mapping?: LookupMapping;
}

const path = (id: string) => `/api/lookup/providers/${encodeURIComponent(id)}`;

export function listLookupTemplates(signal?: AbortSignal): Promise<LookupTemplate[]> {
	return api(wrapped(LookupTemplatePage), '/api/lookup/templates', { signal }).then((p) => p.items);
}

export function listLookupProviders(
	query: { limit: number; offset: number },
	signal?: AbortSignal
): Promise<LookupProviderPage> {
	return api(wrapped(LookupProviderPage), '/api/lookup/providers', { query: { ...query }, signal });
}

export function createLookupProvider(body: LookupProviderInput): Promise<LookupProvider> {
	return api(wrapped(LookupProvider), '/api/lookup/providers', { method: 'POST', body });
}

export function updateLookupProvider(id: string, body: LookupProviderInput): Promise<LookupProvider> {
	return api(wrapped(LookupProvider), path(id), { method: 'PATCH', body });
}

export function deleteLookupProvider(id: string): Promise<unknown> {
	return api(Ok, path(id), { method: 'DELETE' });
}

export function orderLookupProviders(ids: string[]): Promise<LookupProviderPage> {
	return api(wrapped(LookupProviderPage), '/api/lookup/providers/order', { method: 'PUT', body: { ids } });
}

export function testLookupProvider(id: string, number: string): Promise<LookupTest> {
	return api(wrapped(LookupTest), `${path(id)}/test`, { method: 'POST', body: { number } });
}

export function searchLookupContacts(q: string, signal?: AbortSignal): Promise<LookupContact[]> {
	return api(wrapped(LookupContactPage), '/api/lookup/search', { query: { q }, signal }).then((p) => p.items);
}
