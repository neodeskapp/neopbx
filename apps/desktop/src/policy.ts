/**
 * Security rules for the desktop app's windows and sessions (docs/apps.md).
 * Every rule is a plain function applied in main.ts and covered by unit tests:
 *
 * - server windows load only their assigned phone system's origin (and https
 *   pages briefly during an OIDC sign-in flow). They never navigate to
 *   neopbx-app:// or another phone system's origin;
 * - app-page windows load only neopbx-app://pages/*;
 * - links outside the allowed origin open in the system browser only for
 *   https:, http: and mailto: (never file:, javascript:, data:, etc.);
 * - permissions (microphone, camera, notifications, speaker selection,
 *   sanitized clipboard write, screen capture and HID) are granted only to
 *   that window's configured phone system origin and never to other origins,
 *   IdP pages or cross-origin subframes;
 * - WebHID devices are granted only after explicit selection in the HID
 *   chooser; USB and serial devices are always refused;
 * - only the front phone system's main frame may trigger a system switch.
 */

export const APP_SCHEME = 'neopbx-app';
export const SSO_WINDOW_MS = 10 * 60_000;

export type Navigation = 'allow' | 'external' | 'deny';
export type WindowRole = 'server' | 'app-page';

function parse(url: string): URL | null {
	if (!url || url.length > 2048 || /[\u0000-\u001f\u007f]/.test(url)) return null;
	try {
		return new URL(url);
	} catch {
		return null;
	}
}

/** Parses and returns the origin of a URL, or null when invalid. */
export function parseOrigin(url: string | undefined): string | null {
	if (!url) return null;
	const u = parse(url);
	return u && u.origin !== 'null' ? u.origin : null;
}

/** Whether a URL points to a loopback address on this computer (localhost, 127.0.0.0/8, ::1). */
export function isLoopbackOrigin(url: string | undefined): boolean {
	const u = url ? parse(url) : null;
	return !!u && (u.hostname === 'localhost' || /^127(?:\.\d{1,3}){3}$/.test(u.hostname) || u.hostname === '[::1]');
}

/** Whether a URL is one of the app's own pages (optionally one exact file). */
export function isAppPage(url: string, file?: string): boolean {
	const u = parse(url);
	if (!u || u.protocol !== `${APP_SCHEME}:` || u.host !== 'pages') return false;
	if (file) return u.pathname === `/${file}`;
	return /^\/[a-z0-9-]+\.html$/.test(u.pathname);
}

/** Whether a URL starts a sign-in through an identity provider on the server. */
export function startsSignIn(url: string, server: string | null): boolean {
	const u = parse(url);
	return !!server && u?.origin === server && u.pathname.startsWith('/api/auth/oidc/');
}

/**
 * Decides what to do with a renderer-initiated navigation or redirect.
 * Server windows cannot navigate to neopbx-app://; app-page windows stay on
 * neopbx-app://pages/*.
 */
export function decideNavigation(
	url: string,
	server: string | null,
	ssoUntil: number,
	now: number,
	role: WindowRole = 'server'
): Navigation {
	const u = parse(url);
	if (!u) return 'deny';
	if (role === 'app-page') return isAppPage(url) ? 'allow' : 'deny';
	if (u.protocol === `${APP_SCHEME}:`) return 'deny';
	if (server && u.origin === server) return 'allow';
	if (u.protocol === 'https:' && ssoUntil > now) return 'allow';
	return externalUrl(url) ? 'external' : 'deny';
}

/** Whether a URL may open in the default browser. */
export function externalUrl(url: string): boolean {
	const u = parse(url);
	return !!u && (u.protocol === 'https:' || u.protocol === 'http:' || u.protocol === 'mailto:');
}

const GRANTED = new Set([
	'media',
	'notifications',
	'speaker-selection',
	'clipboard-sanitized-write',
	'display-capture',
	'hid'
]);

export interface PermissionRequestContext {
	securityOrigin?: string;
	mainFrameUrl?: string;
}

export interface PermissionCheckContext {
	mediaType?: string;
	embeddingOrigin?: string;
	securityOrigin?: string;
	requestingUrl?: string;
	mainFrameUrl?: string;
}

/**
 * Whether a permission request is granted: only for this session's phone
 * system origin (never cross-origin iframes or IdP pages), only audio/video
 * for media, and only the permissions a phone and meeting client need.
 */
export function allowPermission(
	permission: string,
	requestingUrl: string | undefined,
	server: string | null,
	mediaTypes: readonly string[] = [],
	frameOrContext?: string | PermissionRequestContext
): boolean {
	if (!server || parseOrigin(requestingUrl) !== server) return false;
	if (typeof frameOrContext === 'string') {
		if (parseOrigin(frameOrContext) !== server) return false;
	} else if (frameOrContext) {
		if (frameOrContext.securityOrigin !== undefined && parseOrigin(frameOrContext.securityOrigin) !== server)
			return false;
		if (frameOrContext.mainFrameUrl !== undefined && parseOrigin(frameOrContext.mainFrameUrl) !== server)
			return false;
	}
	if (!GRANTED.has(permission)) return false;
	if (permission === 'media')
		return mediaTypes.length > 0 && mediaTypes.every((t) => t === 'audio' || t === 'video');
	return true;
}

/** Same check for navigator.permissions and pre-request permission checks. */
export function checkPermission(
	permission: string,
	origin: string | undefined,
	server: string | null,
	mediaOrContext?: string | PermissionCheckContext
): boolean {
	if (!server || parseOrigin(origin) !== server) return false;
	const ctx: PermissionCheckContext =
		typeof mediaOrContext === 'string' ? { mediaType: mediaOrContext } : (mediaOrContext ?? {});
	if (ctx.embeddingOrigin !== undefined && parseOrigin(ctx.embeddingOrigin) !== server) return false;
	if (ctx.securityOrigin !== undefined && parseOrigin(ctx.securityOrigin) !== server) return false;
	if (ctx.requestingUrl !== undefined && parseOrigin(ctx.requestingUrl) !== server) return false;
	if (ctx.mainFrameUrl !== undefined && parseOrigin(ctx.mainFrameUrl) !== server) return false;
	if (permission === 'media') return ctx.mediaType === 'audio' || ctx.mediaType === 'video';
	return GRANTED.has(permission);
}

/** Stable identifier for a granted WebHID device within one system's session. */
export function hidDeviceKey(device: {
	deviceId?: string;
	vendorId?: number;
	productId?: number;
	serialNumber?: string;
}): string | null {
	if (typeof device.vendorId === 'number' && typeof device.productId === 'number') {
		const serial = typeof device.serialNumber === 'string' && device.serialNumber ? device.serialNumber : '';
		const suffix = serial || (typeof device.deviceId === 'string' ? device.deviceId : '');
		if (!suffix) return null;
		return `${device.vendorId}:${device.productId}:${suffix}`;
	}
	if (typeof device.deviceId === 'string' && device.deviceId) return `id:${device.deviceId}`;
	return null;
}

/**
 * Device permission handler: allows only HID devices explicitly chosen by the
 * user for this system's origin. USB and serial are always refused.
 */
export function allowDevicePermission(
	deviceType: string,
	origin: string | undefined,
	server: string | null,
	grantedHidKeys: ReadonlySet<string>,
	deviceKey: string | null
): boolean {
	if (deviceType !== 'hid' || !server || parseOrigin(origin) !== server) return false;
	return !!deviceKey && grantedHidKeys.has(deviceKey);
}

/** Whether a display capture request originates from the configured system itself. */
export function allowDisplayCapture(
	securityOrigin: string | undefined,
	frameUrl: string | undefined,
	server: string | null,
	mainFrameUrl?: string
): boolean {
	if (!server || parseOrigin(securityOrigin) !== server) return false;
	if (frameUrl !== undefined && parseOrigin(frameUrl) !== server) return false;
	if (mainFrameUrl !== undefined && parseOrigin(mainFrameUrl) !== server) return false;
	return true;
}

/** Whether a frame may use the preload bridge for its assigned system. */
export function canUseBridgeFrame(
	frameUrl: string | undefined,
	isMainFrame: boolean,
	server: string | null
): boolean {
	return isMainFrame && !!server && parseOrigin(frameUrl) === server;
}

/**
 * Only the front phone system may switch the window to another configured
 * system, preventing a compromised background system from hijacking focus.
 */
export function canSwitchSystemFromRenderer(
	senderSystemId: string,
	activeSystemId: string,
	targetSystemId: string,
	configuredIds: ReadonlySet<string>
): boolean {
	return (
		senderSystemId !== '' &&
		senderSystemId === activeSystemId &&
		configuredIds.has(senderSystemId) &&
		configuredIds.has(targetSystemId)
	);
}
