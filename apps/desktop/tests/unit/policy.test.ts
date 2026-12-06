import { describe, expect, it } from 'vitest';
import {
	allowPermission,
	checkPermission,
	decideNavigation,
	isAppPage,
	startsSignIn
} from '../../src/policy.ts';

const server = 'https://pbx.fernhill.example';
const now = 1_000_000;

describe('navigation', () => {
	it('stays on the server and the app’s own pages', () => {
		expect(decideNavigation(`${server}/phone/history`, server, 0, now)).toBe('allow');
		expect(decideNavigation('neopbx-app://pages/setup.html?mode=first', server, 0, now)).toBe('allow');
		expect(isAppPage('neopbx-app://elsewhere/setup.html')).toBe(false);
	});

	it('sends other sites to the browser and refuses other schemes', () => {
		expect(decideNavigation('https://example.com/', server, 0, now)).toBe('external');
		expect(decideNavigation('http://pbx.fernhill.example/', server, 0, now)).toBe('external');
		expect(decideNavigation('mailto:support@fernhill.example', server, 0, now)).toBe('external');
		expect(decideNavigation('file:///etc/passwd', server, 0, now)).toBe('deny');
		expect(decideNavigation('javascript:alert(1)', server, 0, now)).toBe('deny');
		expect(decideNavigation('not a url', server, 0, now)).toBe('deny');
	});

	it('lets a sign-in through an identity provider leave the server for a while', () => {
		expect(startsSignIn(`${server}/api/auth/oidc/2/start`, server)).toBe(true);
		expect(startsSignIn('https://evil.example/api/auth/oidc/2/start', server)).toBe(false);
		expect(decideNavigation('https://login.fernhill.example/authorize', server, now + 1, now)).toBe('allow');
		expect(decideNavigation('https://login.fernhill.example/authorize', server, now - 1, now)).toBe(
			'external'
		);
		// Never plain http, also not during a sign-in
		expect(decideNavigation('http://login.fernhill.example/authorize', server, now + 1, now)).toBe(
			'external'
		);
	});

	it('holds a window without a server to the app’s pages', () => {
		expect(decideNavigation(`${server}/phone`, null, 0, now)).toBe('external');
	});
});

describe('permissions', () => {
	it('grant the microphone to the server only, and never the camera', () => {
		expect(allowPermission('media', `${server}/phone`, server, ['audio'])).toBe(true);
		expect(allowPermission('media', `${server}/phone`, server, ['audio', 'video'])).toBe(false);
		expect(allowPermission('media', `${server}/phone`, server, ['video'])).toBe(false);
		expect(allowPermission('media', `${server}/phone`, server, [])).toBe(false);
		expect(allowPermission('media', 'https://login.fernhill.example/', server, ['audio'])).toBe(false);
		expect(allowPermission('media', undefined, server, ['audio'])).toBe(false);
	});

	it('grant notifications, the speaker and the clipboard to the server, nothing else', () => {
		for (const p of ['notifications', 'speaker-selection', 'clipboard-sanitized-write'])
			expect(allowPermission(p, `${server}/phone`, server)).toBe(true);
		for (const p of ['geolocation', 'midi', 'openExternal', 'pointerLock', 'display-capture', 'hid'])
			expect(allowPermission(p, `${server}/phone`, server)).toBe(false);
		expect(allowPermission('notifications', `${server}/phone`, null)).toBe(false);
	});

	it('answer the checks the same way', () => {
		expect(checkPermission('media', server, server, 'audio')).toBe(true);
		expect(checkPermission('media', server, server, 'video')).toBe(false);
		expect(checkPermission('notifications', 'https://example.com', server)).toBe(false);
	});
});
