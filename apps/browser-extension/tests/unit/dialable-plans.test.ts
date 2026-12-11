import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { describe, expect, it } from 'vitest';
import { numberInSelection, type Plan } from '../../src/detect.ts';
import { countries } from '../../sources.ts';

// The server's number plans: the server decides by them which dialled
// strings are emergency calls.
const plansDir = path.resolve(
	path.dirname(fileURLToPath(import.meta.url)),
	'../../../../neopbx-server/numbering/countries'
);

type ServerPlan = {
	country: string;
	country_code: string;
	international_prefix: string;
	national_prefix: string;
	anonymous_prefixes?: string[];
	emergency: { numbers: string[]; dialled_prefixes?: string[] };
};

const serverPlans: ServerPlan[] = fs
	.readdirSync(plansDir)
	.filter((f) => f.endsWith('.json'))
	.map((f) => JSON.parse(fs.readFileSync(path.join(plansDir, f), 'utf8')) as ServerPlan);

// What the build puts into the extension (the same function build.ts calls)
const plans = countries() as Plan[];

/** Every form of an emergency number the server takes for one (Go numbering.Plan.EmergencyForms), built the same way. */
function serverForms(p: ServerPlan): Set<string> {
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

describe('a selected or typed emergency number and the number plans (#1325)', () => {
	it('builds every plan into the extension', () => {
		expect(plans.map((p) => p.country).sort()).toEqual(serverPlans.map((p) => p.country).sort());
	});

	// An emergency call is never refused (P84): every form the server takes
	// goes to the server as it is, also written with spaces ("3651 +33 17"),
	// whatever the browser's language.
	for (const p of serverPlans) {
		it(`${p.country}: every emergency form the server takes is called`, () => {
			const refused: string[] = [];
			for (const home of plans)
				for (const f of serverForms(p))
					for (const text of [f, f.split('').join(' '), `tel:${f}`])
						if (numberInSelection(text, home, plans) !== f) refused.push(`${text} (${home.country})`);
			expect(refused).toEqual([]);
		});
	}

	it('refuses a plus anywhere else', () => {
		const de = plans.find((p) => p.country === 'DE')!;
		for (const s of ['12+34', '3652+3317', '++4930', '+49+30', '#31#++49112'])
			expect(numberInSelection(s, de, plans), s).toBeNull();
		expect(numberInSelection('3651 +33 17', de, plans)).toBe('3651+3317');
	});
});
