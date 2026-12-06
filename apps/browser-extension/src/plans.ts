/**
 * The number plans built into the extension, and the one whose national
 * form counts on a page: the country of the browser's language ("de-AT"
 * is Austria), else Germany, else the first plan.
 */

import countries from 'neopbx:countries';
import type { Plan } from './detect.ts';

export const PLANS: readonly Plan[] = countries;

export function homePlan(languages: readonly string[], plans: readonly Plan[] = PLANS): Plan {
	for (const l of languages) {
		const region = l.split('-')[1]?.toUpperCase();
		const p = region && plans.find((x) => x.country === region);
		if (p) return p;
	}
	return plans.find((x) => x.country === 'DE') ?? plans[0]!;
}
