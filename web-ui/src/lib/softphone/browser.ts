/**
 * The softphone's dependencies in a real browser: the server's credentials
 * route, JsSIP, the browser's media, the tab lock, the console's origin
 * and the network events.
 */

import { ApiError } from '#lib/api/client.ts';
import { issueWebCallerCredentials } from '#lib/api/webcaller.ts';
import { getICEServers } from '#lib/api/media.ts';
import { clientIdentity } from './client.ts';
import { createJsSIPUA, setICEServers } from './jssip.ts';
import { browserMedia } from './media.ts';
import { tabOwner } from './owner.ts';
import type { CredentialsFailure, SoftphoneDeps } from './softphone.ts';

/** Whether this browser can run the web caller. */
export function webCallerSupported(): boolean {
	return (
		typeof RTCPeerConnection !== 'undefined' &&
		typeof WebSocket !== 'undefined' &&
		typeof navigator !== 'undefined' &&
		!!navigator.mediaDevices?.getUserMedia
	);
}

/** Calls fn when the browser comes online again or changes its connection. */
export function onNetworkChange(fn: () => void): () => void {
	const conn = (navigator as { connection?: EventTarget }).connection;
	window.addEventListener('online', fn);
	conn?.addEventListener('change', fn);
	return () => {
		window.removeEventListener('online', fn);
		conn?.removeEventListener('change', fn);
	};
}

export function browserSoftphoneDeps(): SoftphoneDeps {
	return {
		async credentials() {
			try {
				const credentials = await issueWebCallerCredentials(clientIdentity());
				// The relay is a help, not a need: without it calls go on as
				// before.
				await getICEServers().then(
					(r) => setICEServers(r.ice_servers),
					() => undefined
				);
				return credentials;
			} catch (err) {
				const failure: CredentialsFailure =
					err instanceof ApiError ? { status: err.status, code: err.code } : { status: 0, code: null };
				throw failure;
			}
		},
		createUA: createJsSIPUA,
		media: browserMedia(),
		owner: tabOwner(),
		socketBase: (location.protocol === 'https:' ? 'wss://' : 'ws://') + location.host,
		onNetworkChange,
		supported: webCallerSupported
	};
}
