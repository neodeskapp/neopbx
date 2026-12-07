import * as v from 'valibot';
import { api, wrapped } from './client.ts';

export const MODES = ['default', 'off', 'own'] as const;
export type Mode = (typeof MODES)[number];

export const Relay = v.object({
	mode: v.picklist(MODES),
	url: v.string(),
	default_url: v.string(),
	server_id: v.string(),
	delivery: v.object({
		sent: v.number(),
		expired: v.number(),
		failed: v.number(),
		dropped: v.number(),
		last_failure_at: v.nullable(v.string())
	})
});
export type Relay = v.InferOutput<typeof Relay>;

export function getPushRelay() {
	return api(wrapped(Relay), '/api/settings/push-relay');
}

export function savePushRelay(body: {
	mode: Mode;
	url?: string;
	register?: boolean;
	registration_key?: string;
}) {
	return api(wrapped(Relay), '/api/settings/push-relay', { method: 'PATCH', body });
}
