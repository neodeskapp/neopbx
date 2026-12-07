import { describe, expect, it } from 'vitest';
import {
	allowDevicePermission,
	allowDisplayCapture,
	allowPermission,
	canSwitchSystemFromRenderer,
	canUseBridgeFrame,
	checkPermission,
	decideNavigation,
	externalUrl,
	hidDeviceKey,
	isAppPage,
	isLoopbackOrigin,
	startsSignIn
} from '../../src/policy.ts';

const server = 'https://pbx.example.com';
const otherServer = 'https://branch.example.org';
const now = 1_000_000;

describe('navigation', () => {
	it('holds server windows to their own server and blocks renderer navigation to neopbx-app://', () => {
		expect(decideNavigation(`${server}/phone/history`, server, 0, now, 'server')).toBe('allow');
		expect(decideNavigation('neopbx-app://pages/setup.html?mode=first', server, 0, now, 'server')).toBe('deny');
		expect(decideNavigation('neopbx-app://pages/offline.html', server, 0, now, 'server')).toBe('deny');
		expect(decideNavigation(`${otherServer}/phone`, server, 0, now, 'server')).toBe('external');
		expect(isAppPage('neopbx-app://pages/setup.html?mode=first')).toBe(true);
		expect(isAppPage('neopbx-app://pages/offline.html', 'offline.html')).toBe(true);
		expect(isAppPage('neopbx-app://pages/setup.html', 'offline.html')).toBe(false);
		expect(isAppPage('neopbx-app://elsewhere/setup.html')).toBe(false);
	});

	it('holds app-page windows to neopbx-app://pages/*', () => {
		expect(decideNavigation('neopbx-app://pages/setup.html?mode=settings', server, 0, now, 'app-page')).toBe(
			'allow'
		);
		expect(decideNavigation(`${server}/phone`, server, 0, now, 'app-page')).toBe('deny');
		expect(decideNavigation('https://example.com/', server, 0, now, 'app-page')).toBe('deny');
		expect(decideNavigation('file:///etc/passwd', server, 0, now, 'app-page')).toBe('deny');
	});

	it('sends other sites to the browser and refuses unsafe schemes', () => {
		expect(decideNavigation('https://example.com/', server, 0, now)).toBe('external');
		expect(decideNavigation('http://pbx.example.com/', server, 0, now)).toBe('external');
		expect(decideNavigation('mailto:support@example.com', server, 0, now)).toBe('external');
		for (const bad of [
			'file:///etc/passwd',
			'javascript:alert(1)',
			'data:text/html,<script>alert(1)</script>',
			'tel:112',
			'sip:202@example.com',
			'ms-msdt:/id',
			'https://example.com/\nnewline',
			'not a url'
		]) {
			expect(decideNavigation(bad, server, 0, now)).toBe('deny');
			expect(externalUrl(bad)).toBe(false);
		}
	});

	it('lets a sign-in through an identity provider leave the server for a while', () => {
		expect(startsSignIn(`${server}/api/auth/oidc/2/start`, server)).toBe(true);
		expect(startsSignIn('https://evil.example/api/auth/oidc/2/start', server)).toBe(false);
		expect(decideNavigation('https://login.example.com/authorize', server, now + 1, now)).toBe('allow');
		expect(decideNavigation('https://login.example.com/authorize', server, now - 1, now)).toBe('external');
		// Never plain http, also not during a sign-in
		expect(decideNavigation('http://login.example.com/authorize', server, now + 1, now)).toBe('external');
	});

	it('holds a window without a server away from web pages and checks loopback origins strictly', () => {
		expect(decideNavigation(`${server}/phone`, null, 0, now)).toBe('external');
		expect(isLoopbackOrigin('http://127.0.0.1:8080')).toBe(true);
		expect(isLoopbackOrigin('http://localhost:3000')).toBe(true);
		expect(isLoopbackOrigin('http://[::1]:8080')).toBe(true);
		expect(isLoopbackOrigin('https://localhost.evil.example')).toBe(false);
		expect(isLoopbackOrigin('https://127.0.0.1.evil.example')).toBe(false);
	});
});

describe('permissions', () => {
	it('grant microphone and camera only to this system origin, never other origins or subframes', () => {
		expect(allowPermission('media', `${server}/phone`, server, ['audio'])).toBe(true);
		expect(allowPermission('media', `${server}/meet/1`, server, ['audio', 'video'])).toBe(true);
		expect(allowPermission('media', `${server}/meet/1`, server, ['video'])).toBe(true);
		expect(allowPermission('media', `${server}/phone`, server, [])).toBe(false);
		expect(allowPermission('media', `${server}/phone`, server, ['audio', 'unknown'])).toBe(false);
		expect(allowPermission('media', `${otherServer}/phone`, server, ['audio'])).toBe(false);
		expect(allowPermission('media', 'https://login.example.com/', server, ['audio'])).toBe(false);
		expect(allowPermission('media', `${server}/phone`, server, ['audio'], 'https://evil.example/embed')).toBe(
			false
		);
		expect(
			allowPermission('media', `${server}/phone`, server, ['audio'], {
				securityOrigin: server,
				mainFrameUrl: `${server}/phone`
			})
		).toBe(true);
		expect(
			allowPermission('media', `${server}/phone`, server, ['audio'], {
				securityOrigin: server,
				mainFrameUrl: 'https://login.example.com/idp'
			})
		).toBe(false);
		expect(
			allowPermission('media', `${server}/phone`, server, ['audio'], {
				securityOrigin: 'https://evil.example',
				mainFrameUrl: `${server}/phone`
			})
		).toBe(false);
		expect(allowPermission('media', undefined, server, ['audio'])).toBe(false);
	});

	it('grant notifications, speaker, clipboard, display capture and HID to this server only', () => {
		for (const p of [
			'notifications',
			'speaker-selection',
			'clipboard-sanitized-write',
			'display-capture',
			'hid'
		]) {
			expect(allowPermission(p, `${server}/phone`, server)).toBe(true);
			expect(allowPermission(p, `${otherServer}/phone`, server)).toBe(false);
		}
		for (const p of [
			'geolocation',
			'midi',
			'midiSysex',
			'openExternal',
			'pointerLock',
			'serial',
			'usb',
			'fileSystem',
			'clipboard-read',
			'local-fonts'
		])
			expect(allowPermission(p, `${server}/phone`, server)).toBe(false);
		expect(allowPermission('notifications', `${server}/phone`, null)).toBe(false);
	});

	it('answer permission checks the same way, refusing cross-origin embedders and IdP top frames', () => {
		expect(checkPermission('media', server, server, 'audio')).toBe(true);
		expect(checkPermission('media', server, server, 'video')).toBe(true);
		expect(checkPermission('media', server, server, 'other')).toBe(false);
		expect(checkPermission('hid', server, server)).toBe(true);
		expect(checkPermission('display-capture', server, server)).toBe(true);
		expect(checkPermission('notifications', otherServer, server)).toBe(false);
		expect(checkPermission('geolocation', server, server)).toBe(false);
		expect(
			checkPermission('media', server, server, {
				mediaType: 'audio',
				embeddingOrigin: 'https://evil.example',
				mainFrameUrl: `${server}/phone`
			})
		).toBe(false);
		expect(
			checkPermission('media', server, server, {
				mediaType: 'audio',
				mainFrameUrl: 'https://login.example.com/authorize'
			})
		).toBe(false);
		expect(
			checkPermission('notifications', server, server, {
				requestingUrl: 'https://evil.example/frame'
			})
		).toBe(false);
	});

	it('allow only explicitly granted HID devices for this server and deny USB and serial', () => {
		const key = hidDeviceKey({ vendorId: 0x0b0e, productId: 0x2467, serialNumber: 'HS1' });
		expect(key).toBe('2830:9319:HS1');
		const granted = new Set<string>([key!]);

		expect(allowDevicePermission('hid', server, server, granted, key)).toBe(true);
		expect(allowDevicePermission('hid', server, server, granted, '2830:9319:OTHER')).toBe(false);
		expect(allowDevicePermission('hid', otherServer, server, granted, key)).toBe(false);
		expect(allowDevicePermission('usb', server, server, granted, key)).toBe(false);
		expect(allowDevicePermission('serial', server, server, granted, key)).toBe(false);
	});

	it('enforce origin checks for screen capture, bridge frames and renderer system switching', () => {
		expect(allowDisplayCapture(server, `${server}/meet/1`, server, `${server}/meet/1`)).toBe(true);
		expect(allowDisplayCapture(server, `${server}/meet/1`, server, 'https://login.example.com/idp')).toBe(false);
		expect(allowDisplayCapture(server, 'https://evil.example/frame', server)).toBe(false);
		expect(allowDisplayCapture(otherServer, `${otherServer}/meet/1`, server)).toBe(false);

		expect(canUseBridgeFrame(`${server}/phone`, true, server)).toBe(true);
		expect(canUseBridgeFrame(`${server}/phone`, false, server)).toBe(false);
		expect(canUseBridgeFrame(`${otherServer}/phone`, true, server)).toBe(false);

		const ids = new Set(['s1', 's2']);
		expect(canSwitchSystemFromRenderer('s1', 's1', 's2', ids)).toBe(true);
		// A background system cannot hijack focus
		expect(canSwitchSystemFromRenderer('s2', 's1', 's2', ids)).toBe(false);
		expect(canSwitchSystemFromRenderer('s1', 's1', 'missing', ids)).toBe(false);
	});
});
