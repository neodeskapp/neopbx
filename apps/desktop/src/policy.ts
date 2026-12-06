/**
 * The security rules of the app's windows (Electron's security checklist,
 * docs/apps.md), as plain functions the main process applies and the
 * tests check:
 *
 * - a window shows the configured server's own pages and the app's own
 *   pages (the scheme APP_SCHEME), nothing else;
 * - a sign-in through an identity provider may leave the server for a
 *   while: from the server's /api/auth/oidc/ path, other https pages may
 *   load until the provider sends the person back (SSO_WINDOW_MS);
 * - links to anywhere else open in the default browser (https, http and
 *   mailto only), never in the app;
 * - permissions: the microphone (audio only, never the camera or the
 *   screen), notifications, the choice of speaker and writing to the
 *   clipboard, and only for the server's own origin.
 */

export const APP_SCHEME = 'neopbx-app';
export const SSO_WINDOW_MS = 10 * 60_000;

export type Navigation = 'allow' | 'external' | 'deny';

function parse(url: string): URL | null {
	try {
		return new URL(url);
	} catch {
		return null;
	}
}

/** Whether a URL is one of the app's own pages. */
export function isAppPage(url: string): boolean {
	const u = parse(url);
	return u?.protocol === `${APP_SCHEME}:` && u.host === 'pages';
}

/** Whether a URL starts a sign-in through an identity provider on the server. */
export function startsSignIn(url: string, server: string | null): boolean {
	const u = parse(url);
	return !!server && u?.origin === server && u.pathname.startsWith('/api/auth/oidc/');
}

/**
 * What to do with a navigation of a window: allow it, open it in the
 * default browser, or refuse it. ssoUntil is the end of a sign-in that
 * left the server (0 for none).
 */
export function decideNavigation(
	url: string,
	server: string | null,
	ssoUntil: number,
	now: number
): Navigation {
	const u = parse(url);
	if (!u) return 'deny';
	if (isAppPage(url)) return 'allow';
	if (server && u.origin === server) return 'allow';
	if (u.protocol === 'https:' && ssoUntil > now) return 'allow';
	return externalUrl(url) ? 'external' : 'deny';
}

/** Whether a URL may open in the default browser. */
export function externalUrl(url: string): boolean {
	const u = parse(url);
	return !!u && (u.protocol === 'https:' || u.protocol === 'http:' || u.protocol === 'mailto:');
}

const GRANTED = new Set(['media', 'notifications', 'speaker-selection', 'clipboard-sanitized-write']);

/**
 * Whether a permission request is granted: only for the server's origin,
 * only the permissions a phone needs, and media only for audio.
 */
export function allowPermission(
	permission: string,
	requestingUrl: string | undefined,
	server: string | null,
	mediaTypes: readonly string[] = []
): boolean {
	if (!server || !requestingUrl || parse(requestingUrl)?.origin !== server) return false;
	if (!GRANTED.has(permission)) return false;
	if (permission === 'media') return mediaTypes.length > 0 && mediaTypes.every((t) => t === 'audio');
	return true;
}

/** The same for the checks a page makes before asking (navigator.permissions and the like). */
export function checkPermission(
	permission: string,
	origin: string | undefined,
	server: string | null,
	mediaType?: string
): boolean {
	if (!server || !origin || parse(origin)?.origin !== server) return false;
	if (permission === 'media') return mediaType === 'audio';
	return GRANTED.has(permission);
}
