import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { describe, expect, it } from 'vitest';
import { cleanNumber, numberOfLink, PLUS_PREFIXES } from '../../src/numbers.ts';

// The server's number plans: the server decides by them which dialled
// strings are emergency calls.
const plansDir = path.resolve(
	path.dirname(fileURLToPath(import.meta.url)),
	'../../../../neopbx-server/numbering/countries'
);

type Plan = {
	country: string;
	country_code: string;
	international_prefix: string;
	national_prefix: string;
	anonymous_prefixes?: string[];
	emergency: { numbers: string[]; dialled_prefixes?: string[] };
};

const plans: Plan[] = fs
	.readdirSync(plansDir)
	.filter((f) => f.endsWith('.json'))
	.map((f) => JSON.parse(fs.readFileSync(path.join(plansDir, f), 'utf8')) as Plan);

/** Every form of an emergency number the server takes for one (Go numbering.Plan.EmergencyForms), built the same way. */
function serverForms(p: Plan): Set<string> {
	const base = new Set<string>();
	for (const n of p.emergency.numbers) {
		base.add(`+${n}`).add(`${p.international_prefix}${n}`);
		for (const f of [n, ...(p.national_prefix ? [`${p.national_prefix}${n}`] : [])]) {
			base.add(`+${p.country_code}${f}`);
			for (const g of [f, `${p.international_prefix}${p.country_code}${f}`]) {
				base.add(g);
				for (const pre of p.emergency.dialled_prefixes ?? []) base.add(`${pre}${g}`);
			}
		}
	}
	const out = new Set(base);
	for (const pre of ['#31#', '*31#', ...(p.anonymous_prefixes ?? [])])
		for (const f of base) out.add(`${pre}${f}`);
	return out;
}

describe('cleanNumber and the number plans (#1325)', () => {
	it('takes a plus after the prefixes of the plans', () => {
		expect(plans.length).toBeGreaterThan(0);
		expect(new Set(PLUS_PREFIXES)).toEqual(
			new Set(['#31#', '*31#', ...plans.flatMap((p) => p.anonymous_prefixes ?? [])])
		);
	});

	// An emergency call is never refused (P84): every form the server takes
	// is dialable, also written with spaces ("3651 +33 17").
	for (const p of plans) {
		it(`${p.country}: every emergency form the server takes is dialable`, () => {
			const refused = [...serverForms(p)].flatMap((f) => {
				const spaced = f.split('').join(' ');
				return [...(cleanNumber(f) === f ? [] : [f]), ...(cleanNumber(spaced) === f ? [] : [spaced])];
			});
			expect(refused).toEqual([]);
		});
	}

	it('refuses a plus anywhere else', () => {
		for (const s of ['+', '12+34', '3652+3317', '++4930', '+49+30', '#31#++49112'])
			expect(cleanNumber(s), s).toBeNull();
		expect(cleanNumber('3651 +33 17')).toBe('3651+3317');
		expect(cleanNumber('#31# +49 112')).toBe('#31#+49112');
		expect(numberOfLink('tel:3651+33-17')).toBe('3651+3317');
	});
});
