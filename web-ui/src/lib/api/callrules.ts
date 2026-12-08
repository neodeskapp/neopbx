/**
 * Call rules (docs/calling.md): inbound rules (/api/inbound-rules),
 * outbound rules with their order and dry run (/api/outbound-rules,
 * /order, /dry-run), blocked numbers (/api/blocked-numbers), refused
 * ranges (/api/refused-ranges), the emergency route (/api/emergency,
 * /departments/{id}, /dry-run) and the calling settings
 * (/api/calling/settings, /api/calling/countries). Shapes as in
 * openapi.json: InboundRule, OutboundRule, DryRun, DryRunTrunk,
 * DryRunDestination, BlockedNumber, RefusedRange, Emergency,
 * DepartmentEmergency, CallingSettings, CountryPlan and their pages.
 */

import * as v from 'valibot';
import { Ok, api, wrapped } from './client.ts';
import { Destination } from './trunks.ts';
import { InboundRule, InboundRulePage } from './schedules.ts';
import { pageOf } from './users.ts';

/* ── Inbound rules ── */

/* Inbound rules have one schema, the office hours members included (schedules.ts) */
export { InboundRule, InboundRulePage } from './schedules.ts';

export function listInboundRules(query: { did_id?: string }, signal?: AbortSignal): Promise<InboundRule[]> {
	return api(wrapped(InboundRulePage), '/api/inbound-rules', {
		query: { ...query, limit: 500 },
		signal
	}).then((p) => p.items);
}

export interface InboundFields {
	did_id?: string;
	position?: number;
	name?: string;
	caller_pattern?: string;
	destination?: Destination;
}

export function createInboundRule(body: InboundFields): Promise<InboundRule> {
	return api(wrapped(InboundRule), '/api/inbound-rules', { method: 'POST', body });
}

export function updateInboundRule(id: string, body: InboundFields): Promise<InboundRule> {
	return api(wrapped(InboundRule), `/api/inbound-rules/${encodeURIComponent(id)}`, { method: 'PATCH', body });
}

export function deleteInboundRule(id: string): Promise<unknown> {
	return api(Ok, `/api/inbound-rules/${encodeURIComponent(id)}`, { method: 'DELETE' });
}

/* ── Outbound rules ── */

export const OutboundRule = v.object({
	id: v.string(),
	/** null: a rule of the whole server */
	department_id: v.nullable(v.string()),
	position: v.number(),
	name: v.string(),
	prefix: v.string(),
	min_length: v.number(),
	max_length: v.number(),
	/** 200-299,301 */
	extensions: v.string(),
	strip_digits: v.number(),
	prepend: v.string(),
	trunk_ids: v.array(v.string()),
	created_at: v.string(),
	updated_at: v.string()
});
export type OutboundRule = v.InferOutput<typeof OutboundRule>;

export const OutboundRulePage = pageOf(OutboundRule);

export function listOutboundRules(signal?: AbortSignal): Promise<OutboundRule[]> {
	return api(wrapped(OutboundRulePage), '/api/outbound-rules', { query: { limit: 500 }, signal }).then(
		(p) => p.items
	);
}

export interface OutboundFields {
	department_id?: string;
	position?: number;
	name?: string;
	prefix?: string;
	min_length?: number;
	max_length?: number;
	extensions?: string;
	strip_digits?: number;
	prepend?: string;
	trunk_ids?: string[];
}

export function createOutboundRule(body: OutboundFields): Promise<OutboundRule> {
	return api(wrapped(OutboundRule), '/api/outbound-rules', { method: 'POST', body });
}

export function updateOutboundRule(id: string, body: OutboundFields): Promise<OutboundRule> {
	return api(wrapped(OutboundRule), `/api/outbound-rules/${encodeURIComponent(id)}`, {
		method: 'PATCH',
		body
	});
}

export function deleteOutboundRule(id: string): Promise<unknown> {
	return api(Ok, `/api/outbound-rules/${encodeURIComponent(id)}`, { method: 'DELETE' });
}

/** Puts every rule the person sees into this order; answers the rules in their new order */
export function orderOutboundRules(ids: string[]): Promise<OutboundRule[]> {
	return api(wrapped(OutboundRulePage), '/api/outbound-rules/order', { method: 'PUT', body: { ids } }).then(
		(p) => p.items
	);
}

/* ── The dry run ── */

export const DryRunTrunk = v.object({
	trunk_id: v.string(),
	trunk_name: v.string(),
	/** The number as this trunk's provider gets it */
	number: v.string(),
	caller_id: v.string(),
	caller_id_e164: v.string(),
	/** Why the trunk is not tried: disabled, outbound_off, not_assigned, unknown_trunk; '' when it is */
	skipped: v.string(),
	/** False when the trunk sends its own number whatever caller ID the call asks for */
	carries_caller_id: v.boolean()
});
export type DryRunTrunk = v.InferOutput<typeof DryRunTrunk>;

export const DryRunDestination = v.object({
	kind: v.string(),
	id: v.string(),
	number: v.string(),
	name: v.string()
});

export const DryRun = v.object({
	/** internal, outbound, emergency, blocked, refused, barred, no_route, unknown_number */
	kind: v.string(),
	dialled: v.string(),
	number: v.string(),
	emergency: v.boolean(),
	anonymous: v.boolean(),
	rule_id: v.string(),
	destination: v.nullable(DryRunDestination),
	trunks: v.array(DryRunTrunk),
	/** An emergency call that goes out with the trunk's own number: no usable trunk carries the emergency caller ID */
	caller_id_warning: v.boolean()
});
export type DryRun = v.InferOutput<typeof DryRun>;

export interface DryRunFields {
	extension_id: string;
	number: string;
	device_id?: string;
	anonymous?: boolean;
}

export function dryRun(body: DryRunFields): Promise<DryRun> {
	return api(wrapped(DryRun), '/api/outbound-rules/dry-run', { method: 'POST', body });
}

export function emergencyDryRun(body: DryRunFields): Promise<DryRun> {
	return api(wrapped(DryRun), '/api/emergency/dry-run', { method: 'POST', body });
}

/* ── Blocked numbers and refused ranges ── */

export const BlockedNumber = v.object({
	id: v.string(),
	department_id: v.nullable(v.string()),
	pattern: v.string(),
	/** inbound, outbound or both */
	direction: v.string(),
	note: v.string(),
	created_at: v.string()
});
export type BlockedNumber = v.InferOutput<typeof BlockedNumber>;

export const BlockedNumberPage = pageOf(BlockedNumber);

export function listBlockedNumbers(signal?: AbortSignal): Promise<BlockedNumber[]> {
	return api(wrapped(BlockedNumberPage), '/api/blocked-numbers', { query: { limit: 500 }, signal }).then(
		(p) => p.items
	);
}

export function createBlockedNumber(body: {
	pattern: string;
	direction: string;
	note?: string;
	department_id?: string;
}): Promise<BlockedNumber> {
	return api(wrapped(BlockedNumber), '/api/blocked-numbers', { method: 'POST', body });
}

export function deleteBlockedNumber(id: string): Promise<unknown> {
	return api(Ok, `/api/blocked-numbers/${encodeURIComponent(id)}`, { method: 'DELETE' });
}

export const RefusedRange = v.object({
	id: v.string(),
	prefix: v.string(),
	note: v.string(),
	created_at: v.string()
});
export type RefusedRange = v.InferOutput<typeof RefusedRange>;

export const RefusedRangePage = pageOf(RefusedRange);

export function listRefusedRanges(signal?: AbortSignal): Promise<RefusedRange[]> {
	return api(wrapped(RefusedRangePage), '/api/refused-ranges', { query: { limit: 500 }, signal }).then(
		(p) => p.items
	);
}

export function createRefusedRange(body: { prefix: string; note?: string }): Promise<RefusedRange> {
	return api(wrapped(RefusedRange), '/api/refused-ranges', { method: 'POST', body });
}

export function deleteRefusedRange(id: string): Promise<unknown> {
	return api(Ok, `/api/refused-ranges/${encodeURIComponent(id)}`, { method: 'DELETE' });
}

/* ── Emergency calls ── */

export const DepartmentEmergency = v.object({
	department_id: v.string(),
	trunk_id: v.string(),
	caller_id: v.string()
});
export type DepartmentEmergency = v.InferOutput<typeof DepartmentEmergency>;

export const Emergency = v.object({
	country: v.string(),
	area_code: v.string(),
	/** The country's emergency numbers, from its number plan */
	numbers: v.array(v.string()),
	trunk_id: v.string(),
	caller_id: v.string(),
	departments: v.array(DepartmentEmergency),
	/** The lines an emergency call of the server's route tries, in the engine's order (only those the person sees) */
	order: v.array(v.string()),
	/** How many lines of the order the person does not see */
	hidden_lines: v.number(),
	/** What is missing: none, no_trunk_set, trunk_off; '' when the chosen line goes first */
	gap: v.picklist(['', 'none', 'no_trunk_set', 'trunk_off'])
});
export type Emergency = v.InferOutput<typeof Emergency>;

export function getEmergency(signal?: AbortSignal): Promise<Emergency> {
	return api(wrapped(Emergency), '/api/emergency', { signal });
}

export function setEmergency(body: { trunk_id?: string; caller_id?: string }): Promise<Emergency> {
	return api(wrapped(Emergency), '/api/emergency', { method: 'PUT', body });
}

export function setDepartmentEmergency(
	departmentId: string,
	body: { trunk_id: string; caller_id: string }
): Promise<Emergency> {
	return api(wrapped(Emergency), `/api/emergency/departments/${encodeURIComponent(departmentId)}`, {
		method: 'PUT',
		body
	});
}

/* ── Calling settings ── */

export const CallingSettings = v.object({
	country: v.string(),
	area_code: v.string(),
	journal_retention_days: v.number(),
	inbound_fallback_extension_id: v.string()
});
export type CallingSettings = v.InferOutput<typeof CallingSettings>;

export function getCallingSettings(signal?: AbortSignal): Promise<CallingSettings> {
	return api(wrapped(CallingSettings), '/api/calling/settings', { signal });
}

export function saveCallingSettings(body: Partial<CallingSettings>): Promise<CallingSettings> {
	return api(wrapped(CallingSettings), '/api/calling/settings', { method: 'PATCH', body });
}

export const CountryPlan = v.object({
	country: v.string(),
	country_code: v.string(),
	national_prefix: v.string(),
	emergency_numbers: v.array(v.string())
});
export type CountryPlan = v.InferOutput<typeof CountryPlan>;

export const CountryPlanPage = pageOf(CountryPlan);

export function listCountries(signal?: AbortSignal): Promise<CountryPlan[]> {
	return api(wrapped(CountryPlanPage), '/api/calling/countries', { signal }).then((p) => p.items);
}
