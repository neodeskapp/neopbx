/**
 * One's own status, for the web caller's short status menu:
 * GET /api/me/status and PUT /api/extensions/{id}/status of the statuses
 * part (docs/forwarding.md). The web caller calls them only when the
 * server has them (GET /api/webcaller/me, features.status). Shapes as in
 * openapi.json (ExtensionStatus) of that part.
 */

import * as v from 'valibot';
import { api, wrapped } from './client.ts';

export const STATUSES = ['available', 'away', 'dnd', 'custom_1', 'custom_2'] as const;
export type StatusName = (typeof STATUSES)[number];

export const MyStatus = v.looseObject({
	extension_id: v.string(),
	status: v.picklist(STATUSES),
	message: v.string(),
	until: v.nullable(v.string()),
	on_call: v.boolean(),
	names: v.object({ custom_1: v.string(), custom_2: v.string() })
});
export type MyStatus = v.InferOutput<typeof MyStatus>;

export function getMyStatus(signal?: AbortSignal): Promise<MyStatus> {
	return api(wrapped(MyStatus), '/api/me/status', { signal });
}

export function setMyStatus(extensionId: string, status: StatusName): Promise<MyStatus> {
	return api(wrapped(MyStatus), `/api/extensions/${encodeURIComponent(extensionId)}/status`, {
		method: 'PUT',
		body: { status }
	});
}
