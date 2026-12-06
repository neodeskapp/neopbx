/**
 * /api/clicktocall/*: the browser extension's pairing and what its token
 * reaches. The console uses the routes a browser session needs: finding,
 * approving and denying the pairing of a code, and who the extension
 * would call as. Shapes as in openapi.json (ClickToCallPairing,
 * ClickToCallProfile).
 *
 *   POST /api/clicktocall/pairings/check     the pairing waiting for a code
 *   POST /api/clicktocall/pairings/approve   approve it for your account
 *   POST /api/clicktocall/pairings/deny      deny it
 *   GET  /api/clicktocall/me                 your account, extension and devices
 *
 * The extension's tokens are API tokens with the purpose click_to_call:
 * listTokens and revokeToken in tokens.ts show and end them.
 */

import * as v from 'valibot';
import { api, wrapped } from './client.ts';

export const ClickToCallPairing = v.object({
	id: v.string(),
	/** The browser and extension, as the extension names itself */
	client_name: v.string(),
	/** The address the pairing started from */
	client_ip: v.string(),
	status: v.picklist(['pending', 'approved', 'denied']),
	created_at: v.string(),
	expires_at: v.string()
});
export type ClickToCallPairing = v.InferOutput<typeof ClickToCallPairing>;

export const ClickToCallProfile = v.object({
	account: v.object({ username: v.string(), name: v.string() }),
	extension: v.nullable(v.object({ id: v.string(), number: v.string(), name: v.string() })),
	devices: v.array(
		v.object({
			id: v.string(),
			name: v.string(),
			kind: v.string(),
			enabled: v.boolean(),
			registered: v.boolean()
		})
	),
	/** The server drives Asterisk, so calls can be placed */
	calling: v.boolean()
});
export type ClickToCallProfile = v.InferOutput<typeof ClickToCallProfile>;

export function checkPairing(code: string): Promise<ClickToCallPairing> {
	return api(wrapped(ClickToCallPairing), '/api/clicktocall/pairings/check', {
		method: 'POST',
		body: { code }
	});
}

export function decidePairing(code: string, approve: boolean): Promise<ClickToCallPairing> {
	if (approve) {
		return api(wrapped(ClickToCallPairing), '/api/clicktocall/pairings/approve', {
			method: 'POST',
			body: { code }
		});
	}
	return api(wrapped(ClickToCallPairing), '/api/clicktocall/pairings/deny', {
		method: 'POST',
		body: { code }
	});
}

export function getClickToCallProfile(signal?: AbortSignal): Promise<ClickToCallProfile> {
	return api(wrapped(ClickToCallProfile), '/api/clicktocall/me', { signal });
}
