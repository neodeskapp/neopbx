/**
 * What the service worker decides, as pure functions the unit tests run:
 * which requests it answers from its cache (the app's shell only, never
 * an API answer or anything with personal data), and the notification a
 * push message becomes.
 *
 * The service worker has no language files. The app gives it the few
 * sentences it shows (SwTexts) in the person's language when it starts;
 * until then it shows the English ones.
 */

export interface SwTexts {
	incoming: string;
	open_to_answer: string;
	missed: string;
	test: string;
	test_body: string;
}

export const ENGLISH_TEXTS: SwTexts = {
	incoming: 'Incoming call',
	open_to_answer: 'Open NeoPBX to answer.',
	missed: 'Missed call',
	test: 'NeoPBX notifications work',
	test_body: 'Incoming calls will show here when no NeoPBX tab is open.'
};

/** What the server pushes (webpush.Message). */
export interface PushMessage {
	type: 'call' | 'missed' | 'test';
	call_id?: string;
	at?: string;
	from_name?: string;
	from_number?: string;
}

export function readPush(data: unknown): PushMessage | null {
	if (!data || typeof data !== 'object') return null;
	const m = data as Record<string, unknown>;
	if (m.type !== 'call' && m.type !== 'missed' && m.type !== 'test') return null;
	const str = (k: string) => (typeof m[k] === 'string' ? (m[k] as string) : undefined);
	return {
		type: m.type,
		call_id: str('call_id'),
		at: str('at'),
		from_name: str('from_name'),
		from_number: str('from_number')
	};
}

export interface NotificationSpec {
	title: string;
	options: NotificationOptions & { renotify?: boolean };
}

/**
 * The notification of a push message. A call and its missed message share
 * a tag, so "missed" replaces "incoming". The caller shows only when the
 * server put them in (its setting); the click opens the app at
 * scope + "phone?answer=<call id>".
 */
export function notificationFor(
	m: PushMessage,
	texts: SwTexts,
	scope: string,
	icon: string
): NotificationSpec {
	const who = [m.from_name, m.from_number].filter(Boolean).join(' ');
	const tag = m.call_id ? 'push-call-' + m.call_id : 'push-' + m.type;
	const base = { icon, badge: icon, tag, timestamp: m.at ? Date.parse(m.at) || Date.now() : Date.now() };
	switch (m.type) {
		case 'call':
			return {
				title: texts.incoming,
				options: {
					...base,
					body: who || texts.open_to_answer,
					requireInteraction: true,
					renotify: true,
					data: {
						url: scope + 'phone' + (m.call_id ? '?answer=' + encodeURIComponent(m.call_id) : ''),
						call_id: m.call_id ?? null
					}
				}
			};
		case 'missed':
			return {
				title: texts.missed,
				options: { ...base, body: who, data: { url: scope + 'phone/history?show=missed', call_id: null } }
			};
		default:
			return {
				title: texts.test,
				options: { ...base, body: texts.test_body, data: { url: scope + 'phone/settings', call_id: null } }
			};
	}
}

/**
 * Whether the service worker answers a request from its cache: GET
 * requests of its own origin for the app's built files and static files.
 * The API, sockets, the boot script with the session's state, the
 * console's branding and uploads always go to the server.
 */
export function cacheable(url: URL, origin: string, assets: ReadonlySet<string>, method: string): boolean {
	if (method !== 'GET' || url.origin !== origin) return false;
	if (/^\/(?:api|ws|console-boot\.js|css|branding|uploads|metrics)(?:[/?]|$)/.test(url.pathname))
		return false;
	return assets.has(url.pathname);
}

/** Whether a request opens a page of the app (a navigation the shell can answer offline). */
export function isAppPage(url: URL, origin: string, scopePath: string): boolean {
	if (url.origin !== origin) return false;
	const p = url.pathname;
	if (!p.startsWith(scopePath)) return false;
	const rest = p.slice(scopePath.length);
	return rest === 'phone' || rest.startsWith('phone/');
}
