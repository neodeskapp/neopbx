/**
 * The call journal and the live calls, as the web caller reads them:
 * /api/calls (the history of one's own extension needs no permission),
 * /api/calls/live (what rings and talks now) and /api/calls/{id}/merge
 * (two calls into a call of three). Shapes as in openapi.json (Call,
 * CallPage, LiveCall, LiveParty); docs/calling.md and docs/transfers.md
 * describe them.
 */

import * as v from 'valibot';
import { api, Ok, wrapped } from './client.ts';
import { pageOf } from './users.ts';

export const CallLeg = v.object({
	channel_id: v.string(),
	role: v.string(),
	extension_id: v.string(),
	device_id: v.string(),
	trunk_id: v.string(),
	number: v.string(),
	started_at: v.string(),
	ringing_at: v.nullable(v.string()),
	answered_at: v.nullable(v.string()),
	ended_at: v.nullable(v.string()),
	result: v.string(),
	cause: v.number()
});

export const CallSegment = v.object({
	kind: v.string(),
	extension_id: v.string(),
	device_id: v.string(),
	trunk_id: v.string(),
	started_at: v.string(),
	ended_at: v.nullable(v.string()),
	duration_ms: v.number(),
	result: v.string(),
	target_kind: v.string(),
	target_id: v.string(),
	detail: v.string()
});

export const Call = v.object({
	id: v.string(),
	department_id: v.string(),
	direction: v.picklist(['internal', 'inbound', 'outbound', 'emergency']),
	from_number: v.string(),
	from_name: v.string(),
	from_extension_id: v.string(),
	from_device_id: v.string(),
	to_number: v.string(),
	to_name: v.string(),
	to_extension_id: v.string(),
	answered_extension_id: v.string(),
	answered_device_id: v.string(),
	trunk_id: v.string(),
	did: v.string(),
	outbound_rule_id: v.string(),
	caller_id_received: v.string(),
	caller_id_presented: v.string(),
	anonymous: v.boolean(),
	emergency: v.boolean(),
	started_at: v.string(),
	answered_at: v.nullable(v.string()),
	ended_at: v.nullable(v.string()),
	ring_ms: v.number(),
	talk_ms: v.number(),
	outcome: v.string(),
	ended_by: v.string(),
	cause: v.number(),
	/** One call's own answer has them; a list leaves them out */
	legs: v.optional(v.array(CallLeg)),
	segments: v.optional(v.array(CallSegment))
});
export type Call = v.InferOutput<typeof Call>;

export const CallPage = pageOf(Call);
export type CallPage = v.InferOutput<typeof CallPage>;

export const LiveParty = v.object({
	extension_id: v.string(),
	extension: v.string(),
	name: v.string(),
	device_id: v.string(),
	number: v.string(),
	trunk_id: v.string()
});
export type LiveParty = v.InferOutput<typeof LiveParty>;

export const LiveCall = v.object({
	id: v.string(),
	state: v.picklist(['routing', 'ringing', 'talking', 'ended']),
	direction: v.string(),
	department_id: v.string(),
	trunk_id: v.string(),
	emergency: v.boolean(),
	from: LiveParty,
	to: LiveParty,
	answered_by: v.nullable(LiveParty),
	ringing_device_ids: v.array(v.string()),
	started_at: v.string(),
	answered_at: v.nullable(v.string()),
	parties: v.array(LiveParty),
	on_hold: v.boolean(),
	held_by: v.nullable(LiveParty)
});
export type LiveCall = v.InferOutput<typeof LiveCall>;

export interface CallQuery {
	extension_id?: string;
	outcome?: string;
	limit?: number;
	offset?: number;
}

export function listCalls(query: CallQuery, signal?: AbortSignal): Promise<CallPage> {
	return api(wrapped(CallPage), '/api/calls', { query: { ...query }, signal, activity: false });
}

export const LiveCallPage = pageOf(LiveCall);

export async function liveCalls(signal?: AbortSignal): Promise<LiveCall[]> {
	const page = await api(wrapped(LiveCallPage), '/api/calls/live', { signal, activity: false });
	return page.items;
}

/** Joins the other party of call `other` into call `id`: a call of three */
export async function mergeCalls(id: string, other: string): Promise<void> {
	await api(Ok, `/api/calls/${encodeURIComponent(id)}/merge`, { method: 'POST', body: { call_id: other } });
}
