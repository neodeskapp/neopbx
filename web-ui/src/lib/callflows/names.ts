/**
 * What the designer names things by in its sentences: the catalogue's
 * prompts by what they say in the reader's language (GET /api/prompts,
 * prompt.view; without it the keys), destinations by name and number,
 * office hours and extensions by name, weekdays and lists in the console
 * language. The page loads them once; sentence.ts uses them.
 */

import * as v from 'valibot';
import { api, wrapped } from '#lib/api/client.ts';
import { pageOf } from '#lib/api/users.ts';
import type { DestinationOption } from '#lib/api/trunks.ts';
import { formatWeekday, formatWords, languageName } from '#lib/i18n/format.ts';
import { i18n } from '#lib/i18n/i18n.svelte.ts';
import type { Names } from './sentence.ts';

const PromptText = v.object({ form: v.string(), text: v.string() });
const Prompt = v.object({
	key: v.string(),
	group: v.string(),
	texts: v.array(PromptText)
});
export type Prompt = v.InferOutput<typeof Prompt>;
const PromptPage = pageOf(v.looseObject(Prompt.entries));

/** The catalogue's prompts with their texts in a language; [] when the person may not read them */
export async function loadPrompts(language: string, signal?: AbortSignal): Promise<Prompt[]> {
	const out: Prompt[] = [];
	for (let offset = 0; offset < 2000; offset += 500) {
		const page = await api(wrapped(PromptPage), '/api/prompts', {
			query: { language, limit: 500, offset },
			signal
		});
		out.push(...page.items.map((p) => ({ key: p.key, group: p.group, texts: p.texts })));
		if (out.length >= page.total || !page.items.length) break;
	}
	return out;
}

/** A prompt's text: its plain form, or the form for many */
export function promptText(p: Prompt): string {
	return (
		(p.texts.find((x) => x.form === '') ?? p.texts.find((x) => x.form === 'other') ?? p.texts[0])?.text ??
		p.key
	);
}

/** The weekday of a time rule, 1 for Monday, as the console writes it short */
const weekday = (d: number) => formatWeekday(d % 7, { short: true });

export interface NameSources {
	prompts: readonly Prompt[];
	destinations: readonly DestinationOption[];
	schedules: readonly { value: string; label: string }[];
	extensions: readonly { value: string; label: string }[];
}

export function makeNames(src: NameSources): Names {
	const prompts = new Map(src.prompts.map((p) => [p.key, promptText(p)]));
	const dest = new Map(
		src.destinations.map((d) => [`${d.kind}:${d.id}`, d.name ? `${d.name} (${d.number})` : d.number])
	);
	const schedules = new Map(src.schedules.map((s) => [s.value, s.label]));
	const extensions = new Map(src.extensions.map((s) => [s.value, s.label]));
	return {
		prompt: (key) => prompts.get(key),
		destination: (kind, id) => dest.get(`${kind}:${id}`),
		schedule: (id) => schedules.get(id),
		extension: (id) => extensions.get(id),
		weekday,
		list: (items) => formatWords(items),
		either: (items) => formatChoices(items),
		language: (code) => (code ? languageName(code, code) : '…')
	};
}

const choiceFormats = new Map<string, Intl.ListFormat>();

/** Choices as "A, B or C" in the console language, as formatWords joins with "and" */
function formatChoices(items: readonly string[]): string {
	const lang = i18n.lang || 'en';
	let fmt = choiceFormats.get(lang);
	if (!fmt) {
		fmt = new Intl.ListFormat(lang, { type: 'disjunction', style: 'long' });
		choiceFormats.set(lang, fmt);
	}
	return fmt.format(items);
}
