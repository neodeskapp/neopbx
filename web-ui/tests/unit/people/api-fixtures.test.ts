/**
 * The fixtures of the people pages (tests/fixtures/accounts, answers
 * recorded from a real server with invented people) have exactly the
 * shapes of neopbx-server/openapi/openapi.json, and the console reads each
 * of them through the schema its page uses. A fixture that leaves the
 * server's shape, or a schema that no longer reads the server's answer,
 * fails here, so the fixture server and the browser tests never run on a
 * shape the server does not send.
 */
import fs from 'node:fs';
import path from 'node:path';
import * as v from 'valibot';
import { describe, expect, test } from 'vitest';
import { wrapped } from '../../../src/lib/api/client.ts';
import { AccountSettings } from '../../../src/lib/api/accountSettings.ts';
import { AuditPage } from '../../../src/lib/api/audit.ts';
import { Department, DepartmentPage, MemberPage, MemberSet } from '../../../src/lib/api/departments.ts';
import { MailSettings, OutboxPage } from '../../../src/lib/api/mail.ts';
import { Me, StepUp, TotpStart } from '../../../src/lib/api/me.ts';
import { PasskeyAdded, PasskeyPage } from '../../../src/lib/api/passkeys.ts';
import { PermissionCatalog, Role, RolePage } from '../../../src/lib/api/roles.ts';
import { TokenCreated, TokenPage } from '../../../src/lib/api/tokens.ts';
import {
	Ended,
	PanelAccessRows,
	PasswordLink,
	SessionPage,
	User,
	UserCreated,
	UserPage
} from '../../../src/lib/api/users.ts';

type Json = null | boolean | number | string | Json[] | { [k: string]: Json };
type Schema = { [k: string]: Json };

const root = path.resolve(__dirname, '../../..');
const openapi = JSON.parse(
	fs.readFileSync(path.join(root, '../neopbx-server/openapi/openapi.json'), 'utf8')
) as Schema;
/** A fixture of tests/fixtures/accounts, or of another folder when the name has one ("mail/outbox") */
const fixture = (name: string): Json =>
	JSON.parse(
		fs.readFileSync(
			path.join(root, 'tests/fixtures', name.includes('/') ? `${name}.json` : `accounts/${name}.json`),
			'utf8'
		)
	) as Json;

function resolveRef(ref: string): Schema {
	let node: Json = openapi;
	for (const part of ref.replace(/^#\//, '').split('/')) node = (node as Schema)[part] as Json;
	return node as Schema;
}

/** The success answer's schema of an operation */
function answerSchema(method: string, route: string): Schema {
	const op = ((openapi.paths as Schema)[route] as Schema)[method] as Schema;
	const responses = op.responses as Schema;
	const ok = Object.keys(responses).find((c) => c.startsWith('2'));
	return (((responses[ok!] as Schema).content as Schema)['application/json'] as Schema).schema as Schema;
}

const typeOf = (x: Json): string =>
	x === null ? 'null' : Array.isArray(x) ? 'array' : Number.isInteger(x) ? 'integer' : typeof x;

/**
 * The JSON Schema the OpenAPI file uses: $ref, allOf, oneOf, type (one or
 * a list), enum, const, required, properties, additionalProperties
 * (false or a schema), items. Answers the problems, empty when it fits.
 */
export function check(schema: Schema, value: Json, at = '$'): string[] {
	if (typeof schema.$ref === 'string') return check(resolveRef(schema.$ref), value, at);
	const out: string[] = [];
	if (Array.isArray(schema.allOf)) {
		// Members may come from any part of allOf, so additionalProperties of a part is judged on the union
		const parts = schema.allOf.map((s) => {
			const r = s as Schema;
			return typeof r.$ref === 'string' ? resolveRef(r.$ref) : r;
		});
		const props = Object.assign({}, ...parts.map((p) => (p.properties ?? {}) as Schema)) as Schema;
		const required = parts.flatMap((p) => (p.required ?? []) as string[]);
		return check({ type: 'object', properties: props, required, additionalProperties: false }, value, at);
	}
	if (Array.isArray(schema.oneOf)) {
		const fits = schema.oneOf.filter((s) => check(s as Schema, value, at).length === 0).length;
		return fits === 1 ? [] : [`${at}: fits ${fits} of oneOf`];
	}
	if ('const' in schema && value !== schema.const) out.push(`${at}: not ${JSON.stringify(schema.const)}`);
	if (Array.isArray(schema.enum) && !schema.enum.includes(value as never))
		out.push(`${at}: ${JSON.stringify(value)} not in enum`);
	if (schema.type !== undefined) {
		const types = (Array.isArray(schema.type) ? schema.type : [schema.type]) as string[];
		const t = typeOf(value);
		const ok = types.includes(t) || (t === 'integer' && types.includes('number'));
		if (!ok) return [...out, `${at}: ${t}, wanted ${types.join(' or ')}`];
	}
	if (value && typeof value === 'object' && !Array.isArray(value)) {
		const props = (schema.properties ?? {}) as Schema;
		for (const r of (schema.required ?? []) as string[]) if (!(r in value)) out.push(`${at}.${r}: missing`);
		for (const [k, sub] of Object.entries(value)) {
			if (k in props) out.push(...check(props[k] as Schema, sub, `${at}.${k}`));
			else if (schema.additionalProperties === false) out.push(`${at}.${k}: not in the schema`);
			else if (schema.additionalProperties && typeof schema.additionalProperties === 'object')
				out.push(...check(schema.additionalProperties as Schema, sub, `${at}.${k}`));
		}
	}
	if (Array.isArray(value) && schema.items)
		value.forEach((x, i) => out.push(...check(schema.items as Schema, x, `${at}[${i}]`)));
	return out;
}

/** fixture, operation, and the schema the console reads it with */
const CASES: [string, string, string, v.GenericSchema][] = [
	['users', 'get', '/api/users', UserPage],
	['user', 'get', '/api/users/{id}', User],
	['user-created', 'post', '/api/users', UserCreated],
	['password-link', 'post', '/api/users/{id}/password-link', PasswordLink],
	['user-sessions', 'get', '/api/users/{id}/sessions', SessionPage],
	['ended', 'delete', '/api/users/{id}/sessions', Ended],
	['user-panel-access', 'get', '/api/users/{id}/panel-access', PanelAccessRows],
	['departments', 'get', '/api/departments', DepartmentPage],
	['department', 'get', '/api/departments/{id}', Department],
	['members', 'get', '/api/departments/{id}/members', MemberPage],
	['member-set', 'put', '/api/departments/{id}/members/{user_id}', MemberSet],
	['roles', 'get', '/api/roles', RolePage],
	['role', 'get', '/api/roles/{key}', Role],
	['role-custom', 'get', '/api/roles/{key}', Role],
	['permissions', 'get', '/api/permissions', PermissionCatalog],
	['role-panel-access', 'get', '/api/roles/{key}/panel-access', PanelAccessRows],
	['tokens', 'get', '/api/tokens', TokenPage],
	['token-created', 'post', '/api/tokens', TokenCreated],
	['audit', 'get', '/api/audit-log', AuditPage],
	['me', 'get', '/api/me', Me],
	['me-sessions', 'get', '/api/me/sessions', SessionPage],
	['totp-start', 'post', '/api/me/second-factor/totp', TotpStart],
	['step-up', 'post', '/api/auth/step-up', StepUp],
	['account-settings', 'get', '/api/settings/accounts', AccountSettings],
	['passkeys', 'get', '/api/me/passkeys', PasskeyPage],
	['passkey-added', 'post', '/api/me/passkeys', PasskeyAdded],
	['mail/mail-settings', 'get', '/api/settings/mail', MailSettings],
	['mail/outbox', 'get', '/api/settings/mail/outbox', OutboxPage]
];

describe('the fixtures of the people pages', () => {
	test.each(CASES)('%s has the shape of %s %s in openapi.json', (name, method, route) => {
		expect(check(answerSchema(method, route), fixture(name))).toEqual([]);
	});

	test.each(CASES)('%s reads through the console schema', (name, _method, _route, schema) => {
		const parsed = v.safeParse(wrapped(schema), fixture(name));
		expect(parsed.issues?.map((i) => `${v.getDotPath(i)}: ${i.message}`) ?? []).toEqual([]);
	});

	test('every fixture file is checked', () => {
		const files = fs
			.readdirSync(path.join(root, 'tests/fixtures/accounts'))
			.map((f) => f.replace(/\.json$/, ''))
			.sort();
		expect(files).toEqual([...new Set(CASES.map((c) => c[0]).filter((n) => !n.includes('/')))].sort());
		const mail = fs
			.readdirSync(path.join(root, 'tests/fixtures/mail'))
			.map((f) => `mail/${f.replace(/\.json$/, '')}`);
		expect(mail.every((n) => CASES.some((c) => c[0] === n))).toBe(true);
	});
});

describe('the shape check can fail', () => {
	const user = () => structuredClone(fixture('user')) as { data: Record<string, Json> };
	const schema = () => answerSchema('get', '/api/users/{id}');

	test('a member the server does not send', () => {
		const u = user();
		u.data.nickname = 'Jo';
		expect(check(schema(), u as Json)).toEqual(['$.data.nickname: not in the schema']);
	});

	test('a missing member, a wrong type and a value outside the enum', () => {
		const u = user();
		delete u.data.email;
		u.data.has_password = 'yes';
		u.data.status = 'locked';
		expect(check(schema(), u as Json)).toEqual([
			'$.data.email: missing',
			'$.data.status: "locked" not in enum',
			'$.data.has_password: string, wanted boolean'
		]);
	});

	test('the console schema refuses an id sent as a number', () => {
		const u = user();
		u.data.id = 2;
		expect(v.safeParse(wrapped(User), u).success).toBe(false);
	});
});
