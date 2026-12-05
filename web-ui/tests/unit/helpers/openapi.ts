/**
 * The OpenAPI file and a JSON Schema check of the shapes it describes, for
 * the tests that compare recorded fixtures with neopbx-server/openapi/
 * openapi.json (people/api-fixtures.test.ts, settings/api-fixtures.test.ts).
 */
import fs from 'node:fs';
import path from 'node:path';

export type Json = null | boolean | number | string | Json[] | { [k: string]: Json };
export type Schema = { [k: string]: Json };

const root = path.resolve(__dirname, '../../..');
const openapi = JSON.parse(
	fs.readFileSync(path.join(root, '../neopbx-server/openapi/openapi.json'), 'utf8')
) as Schema;
/** A fixture file of a folder of tests/fixtures */
export const fixtureOf =
	(folder: string) =>
	(name: string): Json =>
		JSON.parse(fs.readFileSync(path.join(root, 'tests/fixtures', folder, `${name}.json`), 'utf8')) as Json;

function resolveRef(ref: string): Schema {
	let node: Json = openapi;
	for (const part of ref.replace(/^#\//, '').split('/')) node = (node as Schema)[part] as Json;
	return node as Schema;
}

/** The success answer's schema of an operation */
export function answerSchema(method: string, route: string): Schema {
	const op = ((openapi.paths as Schema)[route] as Schema)[method] as Schema;
	const responses = op.responses as Schema;
	const ok = Object.keys(responses).find((c) => c.startsWith('2'));
	return (((responses[ok!] as Schema).content as Schema)['application/json'] as Schema).schema as Schema;
}

const typeOf = (x: Json): string =>
	x === null ? 'null' : Array.isArray(x) ? 'array' : Number.isInteger(x) ? 'integer' : typeof x;

/**
 * The JSON Schema the OpenAPI file uses: $ref, allOf, oneOf, type (one or
 * a list), pattern, enum, const, required, properties, additionalProperties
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
	if (
		typeof schema.pattern === 'string' &&
		typeof value === 'string' &&
		!new RegExp(schema.pattern).test(value)
	)
		out.push(`${at}: string does not match ${schema.pattern}`);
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
