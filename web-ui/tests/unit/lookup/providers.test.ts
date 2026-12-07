/**
 * The logic of the Lookup providers page (src/lib/lookup/providers.ts) and
 * the contact of a call (src/lib/webcaller/contact.ts), with the recorded
 * provider of tests/fixtures/lookup.
 */
import * as v from 'valibot';
import { describe, expect, test } from 'vitest';
import { LookupProvider, LookupProviderPage, type LookupMapping } from '../../../src/lib/api/lookup.ts';
import { PhonebookLookup } from '../../../src/lib/api/phonebook.ts';
import {
	checkForm,
	failureKey,
	formOf,
	lastErrorKey,
	moved,
	parseMapping,
	parseNetworks,
	payloadOf,
	providerState
} from '../../../src/lib/lookup/providers.ts';
import { contactOf, deviceState, hasDetails } from '../../../src/lib/webcaller/contact.ts';
import page from '../../fixtures/lookup/providers.json';
import lookup from '../../fixtures/lookup/phonebook-lookup.json';

const providers = v.parse(LookupProviderPage, page.data).items;
const neodesk = providers[0] as LookupProvider;
const crm = providers[1] as LookupProvider;

describe('a provider in words', () => {
	test('the state follows enabled and the last lookup', () => {
		expect(providerState(neodesk)).toBe('working');
		expect(providerState(crm)).toBe('off');
		expect(providerState({ ...neodesk, status: { ...neodesk.status, last_error: 'timeout' } })).toBe(
			'failing'
		);
		expect(providerState({ ...neodesk, status: { ...neodesk.status, last_lookup_at: null } })).toBe('unused');
	});

	test('failure codes have their own text, unknown ones the unreachable one', () => {
		expect(failureKey('timeout')).toBe('lookup.failure.timeout');
		expect(failureKey('address_refused')).toBe('lookup.failure.address_refused');
		expect(failureKey('something new')).toBe('lookup.failure.unreachable');
		expect(lastErrorKey('bad_status')).toBe('lookup.failure.bad_status_any');
		expect(lastErrorKey('redirect_refused')).toBe('lookup.failure.redirect_refused');
	});
});

describe('the sheet', () => {
	test('a change sends only what changed and never the stored secret', () => {
		const f = formOf(neodesk);
		expect(payloadOf(f, neodesk)).toEqual({});
		f.name = 'NeoDesk support';
		f.cache_seconds = '60';
		expect(payloadOf(f, neodesk)).toEqual({ name: 'NeoDesk support', cache_seconds: 60 });
		f.secret = 'new-token';
		expect(payloadOf(f, neodesk)).toMatchObject({ secret: 'new-token' });
		f.secret = '';
		f.clear_secret = true;
		expect(payloadOf(f, neodesk).secret).toBe('');
	});

	test('a new provider sends everything with its template', () => {
		const f = formOf(null);
		f.template = 'neodesk';
		f.name = 'NeoDesk';
		f.base_url = 'https://desk.example.com';
		f.auth_kind = 'bearer';
		f.secret = 'token';
		f.networks = '10.20.0.0/16, 192.0.2.7\n';
		f.mapping = JSON.stringify(neodesk.mapping);
		const body = payloadOf(f, null);
		expect(body).toMatchObject({
			template: 'neodesk',
			name: 'NeoDesk',
			auth_kind: 'bearer',
			auth_header: '',
			secret: 'token',
			allowed_networks: ['10.20.0.0/16', '192.0.2.7'],
			timeout_ms: 2000,
			cache_seconds: 300
		});
		expect(body.mapping?.lookup.path).toBe(neodesk.mapping.lookup.path);
	});

	test('the checks name what is wrong', () => {
		const f = formOf(null);
		f.auth_kind = 'bearer';
		f.timeout_ms = '50';
		f.cache_seconds = '-1';
		f.mapping = '[1]';
		expect(checkForm(f, null)).toEqual({
			name: 'name_required',
			base_url: 'url_required',
			timeout_ms: 'timeout_range',
			cache_seconds: 'cache_range',
			mapping: 'mapping_json',
			secret: 'secret_required'
		});
		// A stored secret stays, but a new host needs it again.
		const g = formOf(neodesk);
		expect(checkForm(g, neodesk)).toEqual({});
		g.base_url = 'https://other.example.com';
		expect(checkForm(g, neodesk)).toEqual({ secret: 'secret_required' });
	});

	test('networks and the mapping read from text', () => {
		expect(parseNetworks(' 10.0.0.0/8\n\n192.0.2.1 , fd00::/8')).toEqual([
			'10.0.0.0/8',
			'192.0.2.1',
			'fd00::/8'
		]);
		expect(parseMapping('{"number_formats":["e164"]}')).toEqual({
			number_formats: ['e164']
		} as unknown as LookupMapping);
		expect(parseMapping('nope')).toBeNull();
		expect(parseMapping('"text"')).toBeNull();
	});

	test('moving a provider swaps it with its neighbour', () => {
		expect(moved(['1', '2', '3'], '3', -1)).toEqual(['1', '3', '2']);
		expect(moved(['1', '2', '3'], '1', 1)).toEqual(['2', '1', '3']);
		expect(moved(['1', '2', '3'], '1', -1)).toEqual(['1', '2', '3']);
		expect(moved(['1', '2', '3'], '9', 1)).toEqual(['1', '2', '3']);
	});
});

describe('the contact of a call', () => {
	const found = v.parse(PhonebookLookup, lookup.data);

	test('only a provider gives a contact', () => {
		const c = contactOf(found);
		expect(c?.provider_name).toBe('NeoDesk');
		expect(c && hasDetails(c)).toBe(true);
		expect(contactOf({ ...found, source: 'company', contact: null })).toBeNull();
		expect(contactOf(undefined)).toBeNull();
	});

	test('a computer says whether it is online', () => {
		expect(deviceState({ id: '1', name: 'A', online: true, open_url: '' }).key).toBe(
			'webcaller.contact.online'
		);
		expect(deviceState({ id: '1', name: 'A', online: false, open_url: '' }).key).toBe(
			'webcaller.contact.offline'
		);
		expect(deviceState({ id: '1', name: 'A', online: null, open_url: '' }).key).toBe(
			'webcaller.contact.state_unknown'
		);
	});
});
