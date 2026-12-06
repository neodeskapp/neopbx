/**
 * The logic of the trunk and number pages (src/lib/trunks/trunks.ts),
 * with the recorded provider catalogue and trunks of a seeded server.
 */
import { beforeEach, describe, expect, test } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import type { Provider, Trunk, TrunkStatus } from '../../../src/lib/api/trunks.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import {
	FIELD_LABEL_KEYS,
	defaultTransport,
	fieldLabelKey,
	findProviders,
	genericBody,
	numberViewFromParams,
	numberViewSearch,
	parseNumbers,
	rangeSize,
	templateBody,
	toE164,
	trunkNumbers,
	trunkState,
	type GenericValues,
	type TemplateValues
} from '../../../src/lib/trunks/trunks.ts';
import fs from 'node:fs';
import path from 'node:path';
import providerFixture from '../../fixtures/calling/provider.json';
import trunksFixture from '../../fixtures/calling/trunks.json';

type Strings = Parameters<typeof setStrings>[2];
beforeEach(() => setStrings('en', 'ltr', en as unknown as Strings));

const plusnet = providerFixture.data as unknown as Provider;
const trunk = trunksFixture.data.items[0] as unknown as Trunk;

const catalogue: Provider[] = [
	{ ...plusnet, id: 'telekom-companyflex', provider: 'Deutsche Telekom', product: 'CompanyFlex SIP-Trunk' },
	plusnet,
	{ ...plusnet, id: 'sipgate-trunking', provider: 'sipgate', product: 'trunking' },
	{ ...plusnet, id: 'acme-at', country: 'AT', provider: 'Acme Telefonie', product: 'Österreich' }
];

describe('the provider catalogue', () => {
	test('finds providers of a country by every word of the search, in name order', () => {
		expect(findProviders(catalogue, 'DE', '').map((p) => p.id)).toEqual([
			'telekom-companyflex',
			'plusnet-ipfonie-basic',
			'sipgate-trunking'
		]);
		expect(findProviders(catalogue, 'DE', 'telekom flex').map((p) => p.id)).toEqual(['telekom-companyflex']);
		expect(findProviders(catalogue, 'DE', 'telekom basic')).toEqual([]);
		// Without a country every template; accents do not matter
		expect(findProviders(catalogue, '', 'osterreich').map((p) => p.id)).toEqual(['acme-at']);
	});

	test('a template field takes the provider word the console has, else the word for its kind', () => {
		expect(fieldLabelKey('providers.fields.telekom_email', 'login')).toBe('providers.fields.telekom_email');
		expect(fieldLabelKey('providers.fields.unknown_word', 'password')).toBe('providers.fields.sip_password');
		expect(fieldLabelKey('', 'numbers')).toBe('providers.fields.numbers');
	});

	test('every label key a template in the catalogue names is in the console', () => {
		const dir = path.resolve(__dirname, '../../../../neopbx-server/providers/templates');
		const named = new Set<string>();
		for (const country of fs.readdirSync(dir))
			for (const file of fs.readdirSync(path.join(dir, country))) {
				const t = JSON.parse(fs.readFileSync(path.join(dir, country, file), 'utf8')) as {
					variants: { fields: { label_key: string }[] }[];
				};
				for (const v of t.variants) for (const f of v.fields) named.add(f.label_key);
			}
		expect([...named].filter((k) => !(FIELD_LABEL_KEYS as readonly string[]).includes(k))).toEqual([]);
	});

	test('the transport is the recommended one, else the first offered', () => {
		const v = plusnet.variants[0]!;
		expect(defaultTransport({ ...v, recommended_transport: 'tls', transports: ['udp', 'tls'] })).toBe('tls');
		expect(defaultTransport({ ...v, recommended_transport: '', transports: ['tcp', 'udp'] })).toBe('tcp');
		expect(defaultTransport(undefined)).toBe('udp');
	});
});

describe('numbers as people type them', () => {
	test('become E.164 with spaces, dashes and 00 handled', () => {
		expect(toE164('+49 30 23125-000')).toBe('+493023125000');
		expect(toE164('0049 (30) 23125000')).toBe('+493023125000');
		expect(toE164('030 23125000')).toBeNull();
		expect(toE164('+0 30')).toBeNull();
	});

	test('a list keeps the numbers once and names what is no number', () => {
		expect(parseNumbers('+49 30 23125000\n+49 30 23125001, +4930231250 00; 4711')).toEqual({
			numbers: ['+493023125000', '+493023125001'],
			bad: ['4711']
		});
	});

	test('a range counts its numbers and says why it is none', () => {
		expect(rangeSize('+49 30 23125100', '+49 30 23125199')).toEqual({ count: 100, problem: '' });
		expect(rangeSize('+493023125100', '+493023125100')).toEqual({ count: 1, problem: '' });
		expect(rangeSize('+493023125199', '+493023125100').problem).toBe('order');
		expect(rangeSize('+49302312510', '+493023125100').problem).toBe('length');
		expect(rangeSize('+493023120000', '+493023121000').problem).toBe('size');
		expect(rangeSize('+493023120000', '+493023120999')).toEqual({ count: 1000, problem: '' });
		expect(rangeSize('abc', '+493023125100').problem).toBe('invalid');
	});
});

describe('the body of a new trunk', () => {
	const values: TemplateValues = {
		name: ' Plusnet ',
		variant: 'registration',
		transport: 'udp',
		login: '3023125',
		auth_login: 'not-asked',
		password: 'secret-for-test',
		domain: 'not-asked',
		host: '',
		proxy: '',
		numbers: '+49 30 23125000\n+49 30 23125001'
	};

	test('a template sends only the fields its variant names, and the first number as main number', () => {
		const body = templateBody(plusnet, plusnet.variants[0]!, values);
		expect(body).toEqual({
			name: 'Plusnet',
			template_id: 'plusnet-ipfonie-basic',
			variant: 'registration',
			transport: 'udp',
			inputs: { login: '3023125' },
			password: 'secret-for-test',
			numbers: ['+493023125000', '+493023125001'],
			main_number: '+493023125000'
		});
	});

	test('a generic trunk sends every setting, lists split', () => {
		const g: GenericValues = {
			name: 'Carrier',
			mode: 'address',
			host: ' sip.example.net ',
			port: '5070',
			transport: 'tcp',
			username: '',
			auth_username: '',
			password: '',
			from_user: '',
			from_domain: '',
			match: '192.0.2.0/24, 198.51.100.7',
			codecs: 'alaw ulaw',
			caller_id_mode: 'pai',
			number_format: 'national',
			dtmf_mode: 'rfc4733',
			srtp: false,
			t38: true,
			numbers: ''
		};
		const body = genericBody(g);
		expect(body.template_id).toBe('generic');
		expect(body.password).toBeUndefined();
		expect(body.main_number).toBeUndefined();
		expect(body.settings).toMatchObject({
			mode: 'address',
			host: 'sip.example.net',
			port: 5070,
			match: ['192.0.2.0/24', '198.51.100.7'],
			codecs: ['alaw', 'ulaw'],
			number_format: 'national',
			t38: true
		});
	});
});

describe('a trunk in one word', () => {
	const status = (s: Partial<TrunkStatus>): TrunkStatus => ({
		trunk_id: '1',
		enabled: true,
		asterisk: 'connected',
		registered: null,
		registration: '',
		reachable: null,
		calls_up: 0,
		last_error: '',
		last_error_at: null,
		...s
	});
	const on = { enabled: true };

	test.each([
		[{ enabled: false }, null, 'trunks.state_off', 'neutral'],
		[on, null, 'trunks.state_checking', 'waiting'],
		[on, status({ asterisk: 'off' }), 'trunks.state_no_asterisk', 'neutral'],
		[on, status({ asterisk: 'disconnected' }), 'trunks.state_asterisk_down', 'warning'],
		[on, status({ registered: true, registration: 'Registered' }), 'trunks.state_registered', 'good'],
		[on, status({ registered: false, registration: 'Rejected' }), 'trunks.state_rejected', 'danger'],
		[
			on,
			status({ registered: false, registration: 'Unregistered' }),
			'trunks.state_not_registered',
			'warning'
		],
		[on, status({ reachable: true }), 'trunks.state_reachable', 'good'],
		[on, status({ reachable: false }), 'trunks.state_unreachable', 'danger'],
		[on, status({}), 'trunks.state_unknown', 'waiting']
	] as const)('%o with %o is %s', (t, s, key, tone) => {
		expect(trunkState(t, s)).toEqual({ key, tone });
	});

	test('the numbers of a trunk start with its main number', () => {
		const dids = ['+493023125002', '+493023125000', '+493023125001'].map((number, i) => ({
			id: String(i),
			number,
			trunk_id: trunk.id,
			department_id: '1',
			name: '',
			destination: null,
			schedule_id: '',
			closed_destination: null,
			break_destination: null,
			holiday_destination: null,
			created_at: '',
			updated_at: ''
		}));
		expect(trunkNumbers({ id: trunk.id, main_number: '+493023125001' }, dids)).toEqual([
			'+493023125001',
			'+493023125000',
			'+493023125002'
		]);
	});
});

describe('the Numbers page address', () => {
	test('reads ids only and drops the page 1', () => {
		const v = numberViewFromParams(new URLSearchParams('q=%2B49%2030&trunk=2&department=x&page=0'));
		expect(v).toEqual({ q: '+49 30', trunk: '2', department: '', page: 1 });
		expect(numberViewSearch(v)).toBe('?q=%2B49+30&trunk=2');
		expect(numberViewSearch({ q: '', trunk: '', department: '3', page: 2 })).toBe('?department=3&page=2');
	});
});
