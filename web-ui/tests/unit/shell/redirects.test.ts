import { describe, expect, test } from 'vitest';
import ownerNav from '../../fixtures/nav-owner.json';
import supervisorNav from '../../fixtures/nav-supervisor.json';
import userNav from '../../fixtures/nav-user.json';
import type { NavArea } from '../../../src/lib/api/console.ts';
import {
	LEGACY_EXACT_MAP,
	SETTINGS_TAB_MAP,
	resolveLegacyRedirect
} from '../../../src/lib/shell/redirects.ts';

const owner = ownerNav as NavArea[];
const supervisor = supervisorNav as NavArea[];
const user = userNav as NavArea[];

describe('resolveLegacyRedirect', () => {
	test('root "/" lands on each role\'s highest area', () => {
		expect(resolveLegacyRedirect('/', '', '', owner)).toBe('/admin');
		expect(resolveLegacyRedirect('/', '', '', supervisor)).toBe('/supervisor/live');
		expect(resolveLegacyRedirect('/', '', '', user)).toBe('/phone');
	});

	test('every exact legacy path redirects to its new Rail address', () => {
		for (const [oldPath, expected] of Object.entries(LEGACY_EXACT_MAP)) {
			expect(resolveLegacyRedirect(oldPath, '', '', owner), oldPath).toBe(expected);
		}
	});

	test('every /settings?tab=<x> redirects to its new eight-section Settings path and keeps hash and extra params', () => {
		for (const [tab, expected] of Object.entries(SETTINGS_TAB_MAP)) {
			expect(resolveLegacyRedirect('/settings', `?tab=${tab}&foo=1`, '#field-id', owner), tab).toBe(
				`${expected}?foo=1#field-id`
			);
		}
		expect(resolveLegacyRedirect('/settings', '', '', owner)).toBe('/admin/settings');
		expect(resolveLegacyRedirect('/settings', '?tab=unknown', '#top', owner)).toBe(
			'/admin/settings?tab=unknown#top'
		);
	});

	test('split tabs move cleanly to their new sibling tabs', () => {
		expect(resolveLegacyRedirect('/call-rules', '?tab=emergency&dept=2', '#e911', owner)).toBe(
			'/admin/lines/emergency?dept=2#e911'
		);
		expect(resolveLegacyRedirect('/chat/settings', '?tab=sms', '#provider', owner)).toBe(
			'/admin/messaging/sms#provider'
		);
	});

	test('parameterised detail deep links preserve their ids, query params and hashes', () => {
		expect(resolveLegacyRedirect('/users/42', '', '', owner)).toBe('/admin/people/users/42');
		expect(resolveLegacyRedirect('/extensions/201', '?tab=devices', '#creds', owner)).toBe(
			'/admin/people/extensions/201?tab=devices#creds'
		);
		expect(resolveLegacyRedirect('/departments/3', '', '', owner)).toBe('/admin/people/departments/3');
		expect(resolveLegacyRedirect('/roles/supervisor', '', '', owner)).toBe('/admin/people/roles/supervisor');
		expect(resolveLegacyRedirect('/office-hours/5', '', '', owner)).toBe(
			'/admin/incoming-calls/office-hours/5'
		);
		expect(resolveLegacyRedirect('/receptionists/7', '', '', owner)).toBe('/admin/incoming-calls/menus/7');
		expect(resolveLegacyRedirect('/call-flows/9', '', '', owner)).toBe('/admin/incoming-calls/call-flows/9');
		expect(resolveLegacyRedirect('/trunks/2', '', '', owner)).toBe('/admin/lines/providers/2');
		expect(resolveLegacyRedirect('/sites/8', '', '', owner)).toBe('/admin/lines/sites/8');
		expect(resolveLegacyRedirect('/phones/11', '', '', owner)).toBe('/admin/devices/phones/11');
		expect(resolveLegacyRedirect('/devices/11/keys', '', '', owner)).toBe('/admin/devices/11/keys');
		expect(resolveLegacyRedirect('/devices/11/keys', '', '', user)).toBe('/phone/devices/11/keys');
		expect(resolveLegacyRedirect('/conference-rooms/4', '', '', owner)).toBe('/admin/devices/conferences/4');
		expect(resolveLegacyRedirect('/statuses/6', '', '', owner)).toBe('/supervisor/live/statuses/6');
		expect(resolveLegacyRedirect('/wallboard/3', '', '', owner)).toBe('/supervisor/wallboard/3');
	});

	test('query params and hashes survive ordinary legacy redirects', () => {
		expect(resolveLegacyRedirect('/reports', '?schedule=4', '#run', owner)).toBe(
			'/supervisor/reports?schedule=4#run'
		);
		expect(resolveLegacyRedirect('/voicemail/settings', '?box=2', '#greeting', owner)).toBe(
			'/admin/incoming-calls/voicemail?tab=settings&box=2#greeting'
		);
	});

	test('/voicemail splits bare visits (Quiet caller) from box/message/tab deep links (Voicemail settings)', () => {
		expect(resolveLegacyRedirect('/voicemail', '', '', user)).toBe('/phone/voicemail');
		expect(resolveLegacyRedirect('/voicemail', '?box=1&message=9', '', user)).toBe(
			'/phone/voicemail/manage?box=1&message=9'
		);
		expect(resolveLegacyRedirect('/voicemail', '?tab=greetings', '', owner)).toBe(
			'/phone/voicemail/manage?tab=greetings'
		);
	});

	test('dual-use routes pick Supervisor for supervisors/owners and Phone for plain users', () => {
		expect(resolveLegacyRedirect('/calls', '?from=2026-12-01', '', owner)).toBe(
			'/supervisor/calls?from=2026-12-01'
		);
		expect(resolveLegacyRedirect('/calls', '?from=2026-12-01', '', supervisor)).toBe(
			'/supervisor/calls?from=2026-12-01'
		);
		expect(resolveLegacyRedirect('/calls', '?from=2026-12-01', '', user)).toBe(
			'/phone/calls?from=2026-12-01'
		);

		expect(resolveLegacyRedirect('/recordings', '', '', owner)).toBe('/supervisor/calls/recordings');
		expect(resolveLegacyRedirect('/recordings', '', '', user)).toBe('/phone/recordings');

		expect(resolveLegacyRedirect('/transcripts', '', '', owner)).toBe('/supervisor/calls/transcripts');
		expect(resolveLegacyRedirect('/transcripts', '', '', user)).toBe('/phone/transcripts');

		expect(resolveLegacyRedirect('/fax', '', '', owner)).toBe('/supervisor/calls/faxes');
		expect(resolveLegacyRedirect('/fax', '', '', user)).toBe('/phone/fax');

		expect(resolveLegacyRedirect('/click-to-call', '?code=AB12', '', owner)).toBe(
			'/phone/click-to-call?code=AB12'
		);
		expect(resolveLegacyRedirect('/click-to-call', '', '', [])).toBe(
			'/admin/settings/integrations/click-to-call'
		);
	});
});
