import fs from 'node:fs';
import path from 'node:path';
import * as v from 'valibot';
import { describe, expect, test } from 'vitest';
import { MediaSettings, MusicClassWithFiles, MediaOverridePage } from '../../../src/lib/api/media.ts';
import { Bridge, BridgeWithCode, BridgeStatus } from '../../../src/lib/api/bridges.ts';
import {
	classNameOk,
	field,
	mediaChange,
	mediaValues,
	moveCodec,
	parseICEEntry,
	profileOf,
	serverOk,
	toggleCodec,
	usageText,
	warningsFor
} from '../../../src/lib/media/media.ts';
import { codeLooksRight, exposedOk, hostOk, otherSide, prefixOk } from '../../../src/lib/bridges/bridges.ts';

const fixtures = path.resolve(__dirname, '../../fixtures/media');
const read = (name: string) => JSON.parse(fs.readFileSync(path.join(fixtures, name), 'utf8')).data;
const settings = v.parse(MediaSettings, read('settings.json'));

describe('media settings', () => {
	test('reads the recorded settings and makes one field per target and setting', () => {
		const values = mediaValues(settings);
		expect(values[field('desk_phone', 'codecs')]).toEqual(settings.kinds.desk_phone.codecs);
		expect(values[field('web', 'tls')]).toBe('required');
		expect(values.turn_password).toBe('');
		expect(values.ice_hosts).toEqual(['192.168.1.10 = 203.0.113.10']);
		expect(profileOf(values, 'adapter')).toEqual(settings.kinds.adapter);
	});

	test('a save sends whole profiles of the targets that changed and leaves the rest', () => {
		const values = mediaValues(settings);
		values[field('sip', 'dtmf')] = 'info';
		values.tone_zone = 'at';
		values.turn_password = '';
		const out = mediaChange(values, [field('sip', 'dtmf'), 'tone_zone', 'turn_password']);
		expect(Object.keys(out.kinds ?? {})).toEqual(['sip']);
		expect(out.kinds?.sip?.dtmf).toBe('info');
		expect(out.kinds?.sip?.codecs).toEqual(settings.kinds.sip.codecs);
		expect(out.tone_zone).toBe('at');
		// An empty password field keeps the saved one.
		expect('turn_password' in out).toBe(false);
	});

	test('ICE address pairs read only two IPv4 addresses', () => {
		expect(parseICEEntry('192.168.1.10 = 203.0.113.10', true)).toEqual({
			local: '192.168.1.10',
			public: '203.0.113.10',
			keep_local: true
		});
		expect(parseICEEntry('192.168.1.10', false)).toBeNull();
		expect(parseICEEntry('fd00::1 = 203.0.113.10', false)).toBeNull();
		expect(parseICEEntry('192.168.1.300 = 203.0.113.10', false)).toBeNull();
		const values = mediaValues(settings);
		values.ice_hosts = ['10.0.0.5 = 198.51.100.7', 'nonsense'];
		values.ice_keep_local = false;
		expect(mediaChange(values, ['ice_hosts']).ice_host_candidates).toEqual([
			{ local: '10.0.0.5', public: '198.51.100.7', keep_local: false }
		]);
	});

	test('codecs move up and down and come and go', () => {
		expect(moveCodec(['g722', 'alaw', 'ulaw'], 'alaw', -1)).toEqual(['alaw', 'g722', 'ulaw']);
		expect(moveCodec(['g722', 'alaw'], 'g722', -1)).toEqual(['g722', 'alaw']);
		expect(moveCodec(['g722', 'alaw'], 'alaw', 1)).toEqual(['g722', 'alaw']);
		expect(toggleCodec(['g722'], 'opus', true)).toEqual(['g722', 'opus']);
		expect(toggleCodec(['g722', 'opus'], 'g722', false)).toEqual(['opus']);
	});

	test('warnings belong to the group of their target', () => {
		expect(warningsFor(settings, 'desk_phone').map((w) => w.code)).toEqual(['opus_desk_phones']);
		expect(warningsFor(settings, 'web')).toEqual([]);
	});

	test('server names take a host and a port', () => {
		expect(serverOk('')).toBe(true);
		expect(serverOk('stun.example.net:3478')).toBe(true);
		expect(serverOk('stun example')).toBe(false);
	});

	test('the recorded overrides read', () => {
		expect(v.parse(MediaOverridePage, read('overrides.json')).items[0]?.target).toBe('device');
	});
});

describe('music on hold', () => {
	test('a class says what plays it in words', () => {
		const c = v.parse(MusicClassWithFiles, read('class.json'));
		const names = new Map([['2', 'Sales']]);
		const labels = {
			default: 'Default',
			department: (n: string) => `Department ${n}`,
			queue: (n: string) => `Queue ${n}`
		};
		expect(usageText(c, names, labels)).toEqual(['Department Sales', 'Queue Support: first line']);
		expect(usageText({ in_use: ['default', 'parking:3'] }, names, labels)).toEqual(['Default', 'parking:3']);
		expect(c.file_list.map((f) => f.position)).toEqual([1, 2]);
	});

	test('class names follow the server rule', () => {
		expect(classNameOk('fernhill-lobby')).toBe(true);
		expect(classNameOk('Lobby')).toBe(false);
		expect(classNameOk('class-1')).toBe(false);
		expect(classNameOk('general')).toBe(false);
	});
});

describe('bridges', () => {
	test('the recorded bridges, a code and a status read', () => {
		const b = v.parse(Bridge, read('bridge.json'));
		expect(otherSide(b, 'registers here')).toBe('registers here');
		expect(otherSide({ ...b, mode: 'register', host: 'pbx-a.example.net', port: 5061 }, '')).toBe(
			'pbx-a.example.net:5061'
		);
		expect(v.parse(BridgeWithCode, { ...read('bridge.json'), pairing_code: 'npbx1-abc' }).pairing_code).toBe(
			'npbx1-abc'
		);
		expect(v.parse(BridgeStatus, read('bridge-status.json')).link).toBe('up');
	});

	test('the form checks the prefix, the numbers, the host and the code', () => {
		expect(prefixOk('8')).toBe(true);
		expect(prefixOk('08')).toBe(false);
		expect(prefixOk('81234')).toBe(false);
		expect(exposedOk('200-299, 301')).toBe(true);
		expect(exposedOk('299-200')).toBe(false);
		expect(exposedOk('20-299')).toBe(false);
		expect(exposedOk('sales')).toBe(false);
		expect(hostOk('pbx-a.example.net')).toBe(true);
		expect(hostOk('127.0.0.1')).toBe(false);
		expect(codeLooksRight('npbx1-eyJtb2RlIjoicmVnaXN0ZXIifQ')).toBe(true);
		expect(codeLooksRight('hello')).toBe(false);
	});
});
