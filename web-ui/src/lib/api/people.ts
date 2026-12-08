/**
 * /api/people: each account with its extension, devices, direct numbers,
 * status, voicemail box and whether calls reach it now (GET /api/people,
 * GET /api/people/{id}). The shapes are those of openapi.json (Person,
 * PersonDetail, PersonPage, PersonExtension, PersonDevice, PersonPresence); docs/people.md
 * says which permission shows which part. A part the caller may not see is
 * null.
 */

import * as v from 'valibot';
import { api, wrapped } from './client.ts';
import { User, pageOf } from './users.ts';

export const REACHES = [
	'reachable',
	'unreachable',
	'no_device',
	'no_extension',
	'extension_off',
	'disabled',
	'unknown'
] as const;
export type Reach = (typeof REACHES)[number];

export const PersonExtension = v.object({
	id: v.string(),
	number: v.string(),
	name: v.string(),
	department_id: v.string(),
	department_name: v.string(),
	enabled: v.boolean(),
	outbound_caller_id: v.string()
});
export type PersonExtension = v.InferOutput<typeof PersonExtension>;

export const PersonDevice = v.object({
	id: v.string(),
	name: v.string(),
	kind: v.string(),
	/** web, desktop or mobile for a device the person's own client made */
	client_kind: v.string(),
	enabled: v.boolean(),
	state: v.picklist(['online', 'offline', 'unknown']),
	last_seen_at: v.nullable(v.string())
});
export type PersonDevice = v.InferOutput<typeof PersonDevice>;

export const PersonPresence = v.object({ status: v.string(), status_message: v.string(), line: v.string() });
export type PersonPresence = v.InferOutput<typeof PersonPresence>;

export const Person = v.object({
	user: User,
	extension: v.nullable(PersonExtension),
	devices: v.nullable(v.array(PersonDevice)),
	direct_numbers: v.nullable(v.array(v.string())),
	presence: v.nullable(PersonPresence),
	voicemail_box_id: v.string(),
	reach: v.picklist(REACHES)
});
export type Person = v.InferOutput<typeof Person>;

export const ENGINES = ['off', 'connected', 'disconnected'] as const;
export type Engine = (typeof ENGINES)[number];

export const ReachCounts = v.object({
	everyone: v.number(),
	reachable: v.number(),
	unreachable: v.number(),
	no_device: v.number()
});
export type ReachCounts = v.InferOutput<typeof ReachCounts>;

export const PersonPage = v.object({
	...pageOf(Person).entries,
	counts: ReachCounts,
	engine: v.picklist(ENGINES)
});
export type PersonPage = v.InferOutput<typeof PersonPage>;

export interface PeopleQuery {
	q?: string;
	department_id?: string;
	reach?: '' | 'reachable' | 'unreachable' | 'no_device';
	limit: number;
	offset: number;
}

export function listPeople(query: PeopleQuery, signal?: AbortSignal): Promise<PersonPage> {
	return api(wrapped(PersonPage), '/api/people', { query: { ...query }, signal });
}

/** One person with engine as the list has it (PersonDetail) */
export const PersonDetail = v.object({ ...Person.entries, engine: v.picklist(ENGINES) });
export type PersonDetail = v.InferOutput<typeof PersonDetail>;

export function getPerson(id: string, signal?: AbortSignal): Promise<PersonDetail> {
	return api(wrapped(PersonDetail), `/api/people/${encodeURIComponent(id)}`, { signal });
}
