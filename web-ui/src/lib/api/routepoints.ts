/**
 * /api/route-points: numbers whose calls an application decides through
 * the call control API. Shapes as in openapi.json (RoutePoint,
 * RoutePointPage).
 */

import * as v from 'valibot';
import { Ok, api, wrapped } from './client.ts';
import { pageOf } from './users.ts';

export const RoutePoint = v.object({
	id: v.string(),
	department_id: v.string(),
	number: v.string(),
	name: v.string(),
	timeout_seconds: v.number(),
	fallback: v.nullable(v.object({ kind: v.string(), id: v.string() })),
	created_at: v.string(),
	updated_at: v.string()
});
export type RoutePoint = v.InferOutput<typeof RoutePoint>;

export const RoutePointPage = pageOf(RoutePoint);
export type RoutePointPage = v.InferOutput<typeof RoutePointPage>;

export function listRoutePoints(
	query: { limit: number; offset: number },
	signal?: AbortSignal
): Promise<RoutePointPage> {
	return api(wrapped(RoutePointPage), '/api/route-points', { query: { ...query }, signal });
}

export interface RoutePointInput {
	department_id?: string;
	number: string;
	name: string;
	timeout_seconds: number;
	fallback: { kind: string; id: string } | null;
}

export function createRoutePoint(body: RoutePointInput): Promise<RoutePoint> {
	return api(wrapped(RoutePoint), '/api/route-points', { method: 'POST', body });
}

export function updateRoutePoint(id: string, body: Partial<RoutePointInput>): Promise<RoutePoint> {
	return api(wrapped(RoutePoint), `/api/route-points/${encodeURIComponent(id)}`, { method: 'PATCH', body });
}

export function deleteRoutePoint(id: string): Promise<unknown> {
	return api(Ok, `/api/route-points/${encodeURIComponent(id)}`, { method: 'DELETE' });
}
