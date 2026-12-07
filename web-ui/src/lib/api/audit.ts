/**
 * /api/audit-log: who changed what, newest first. Filters: action (an
 * action, or "area." for every action under it), actor, target, and a time
 * window. Shapes as in openapi.json (AuditEntry, AuditPage).
 */

import * as v from 'valibot';
import { api, wrapped } from './client.ts';
import { pageOf } from './users.ts';

export const AuditEntry = v.object({
	id: v.string(),
	at: v.string(),
	actor_id: v.nullable(v.string()),
	actor_name: v.string(),
	/** The admin who acted as the actor (Sign in as) */
	impersonator_id: v.nullable(v.string()),
	impersonator_name: v.string(),
	via: v.picklist(['session', 'app', 'token', 'local', 'system']),
	ip: v.string(),
	action: v.string(),
	target_type: v.string(),
	target_id: v.string(),
	department_id: v.nullable(v.string()),
	/** Values whose name holds password, secret, token, code, hash or key come as "[redacted]" */
	details: v.record(v.string(), v.unknown())
});
export type AuditEntry = v.InferOutput<typeof AuditEntry>;

export const AuditPage = pageOf(AuditEntry);
export type AuditPage = v.InferOutput<typeof AuditPage>;

export interface AuditQuery {
	action?: string;
	actor_id?: string;
	target_type?: string;
	target_id?: string;
	/** RFC 3339 */
	from?: string;
	to?: string;
	limit: number;
	offset: number;
}

export function listAudit(query: AuditQuery, signal?: AbortSignal): Promise<AuditPage> {
	return api(wrapped(AuditPage), '/api/audit-log', { query: { ...query }, signal });
}
