/**
 * /api/webcaller/*: what the web caller needs from the server. Shapes as in
 * openapi.json (WebCallerCredentials).
 *
 *   POST /api/webcaller/credentials   the SIP login of your own web device
 */

import * as v from 'valibot';
import { api, wrapped } from './client.ts';

export const WebCallerCredentials = v.object({
	device_id: v.string(),
	/** dev-<device_id>: the SIP user, also in From */
	username: v.string(),
	password: v.string(),
	extension: v.string(),
	display_name: v.string(),
	/** The host for SIP URIs */
	domain: v.string(),
	/** Where the socket opens on the console's origin: /ws/sip */
	socket_path: v.literal('/ws/sip'),
	expires_at: v.string()
});
export type WebCallerCredentials = v.InferOutput<typeof WebCallerCredentials>;

export function issueWebCallerCredentials(): Promise<WebCallerCredentials> {
	return api(wrapped(WebCallerCredentials), '/api/webcaller/credentials', { method: 'POST' });
}
