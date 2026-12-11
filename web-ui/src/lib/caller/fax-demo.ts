/**
 * Example progress for the Fax tab's concepts, in builds with the
 * component kit only (`/phone/faxes?fax=a|b|c`). The server does not report
 * a fax's live states yet, so this draws them from fixed data: a fax
 * coming in, one going out at page 3 of 7, the seed's waiting fax as a
 * retry after a busy line; a fax sent from the page runs through waiting,
 * dialling, connected and its pages to done. Nothing here ships: the
 * layout imports it only behind __NEOPBX_KIT__.
 */

import type { Fax } from '#lib/api/fax.ts';
import { callerFax, type FaxConcept, type FaxProgress } from './fax.svelte.ts';
import { exampleSources } from './fax-source.ts';
import { sentHooks } from './fax-send.svelte.ts';

let started = false;

function progress(p: Partial<FaxProgress> & Pick<FaxProgress, 'phase'>): FaxProgress {
	return { page: 0, pages: 0, rateBps: 14400, retryAt: null, attempt: 1, attempts: 3, reason: '', ...p };
}

function example(over: Partial<Fax> & Pick<Fax, 'id' | 'direction' | 'status'>): Fax {
	const now = new Date().toISOString();
	return {
		box_id: '',
		box_name: '',
		department_id: '',
		remote_number: '',
		remote_name: '',
		remote_station_id: '',
		subject: '',
		pages: 0,
		rate_bps: 14400,
		ecm: true,
		t38: true,
		error: '',
		detail: '',
		call_id: '',
		file_bytes: 0,
		has_document: true,
		cover: false,
		attempts: 0,
		max_attempts: 3,
		next_attempt_at: null,
		sent_by: null,
		read_at: null,
		created_at: now,
		started_at: now,
		finished_at: null,
		...over
	};
}

/** The real fax with the most pages, whose pages the examples show */
function pagesOf(min: number): Fax | undefined {
	return [...callerFax.items].filter((f) => f.pages >= min).sort((a, b) => b.pages - a.pages)[0];
}

function seed(): void {
	const mine = callerFax.boxes[0];
	if (!mine) return;
	const ago = (s: number) => new Date(Date.now() - s * 1000).toISOString();
	const long = pagesOf(5);
	const short = pagesOf(2);
	const out = example({
		id: 'example-out',
		direction: 'out',
		status: 'sending',
		box_id: mine.id,
		box_name: mine.name,
		remote_number: '+493023125997',
		remote_name: 'Kanzlei Berger',
		subject: 'Service contract',
		pages: 7,
		created_at: ago(70),
		attempts: 1
	});
	const incoming = example({
		id: 'example-in',
		direction: 'in',
		status: 'receiving',
		box_id: mine.id,
		box_name: mine.name,
		remote_number: '+493023125994',
		remote_name: '',
		pages: 2,
		created_at: ago(25)
	});
	if (long) exampleSources.set(out.id, long.id);
	if (short) exampleSources.set(incoming.id, short.id);
	callerFax.extra = [incoming, out];
	const p: Record<string, FaxProgress> = {
		[out.id]: progress({ phase: 'pages', page: 3, pages: 7, rateBps: 14400 }),
		[incoming.id]: progress({ phase: 'pages', page: 2, pages: 0, rateBps: 9600 })
	};
	const waiting = callerFax.items.find((f) => f.status === 'queued');
	if (waiting) {
		const at = new Date(Date.now() + 4 * 60_000);
		at.setSeconds(0, 0);
		p[waiting.id] = progress({
			phase: 'retry',
			reason: 'busy',
			retryAt: at.toISOString(),
			attempt: 2,
			attempts: 3
		});
	}
	callerFax.progress = p;
}

/** A fax sent from the page: waiting, dialling, connected, each page, done */
function run(f: Fax): void {
	const steps: FaxProgress[] = [
		progress({ phase: 'waiting' }),
		progress({ phase: 'dialling' }),
		progress({ phase: 'connected' }),
		...Array.from({ length: Math.max(1, f.pages) }, (_, i) =>
			progress({ phase: 'pages', page: i + 1, pages: Math.max(1, f.pages) })
		),
		progress({ phase: 'done' })
	];
	let i = 0;
	const tick = () => {
		const step = steps[i];
		if (!step) return;
		callerFax.progress = { ...callerFax.progress, [f.id]: step };
		if (step.phase === 'done') {
			callerFax.replace({ ...f, status: 'sent', attempts: 1 });
			return;
		}
		i++;
		setTimeout(tick, i < 3 ? 1500 : 2200);
	};
	tick();
}

export function startFaxDemo(which: string): void {
	if (which === 'a' || which === 'b' || which === 'c') callerFax.concept = which as FaxConcept;
	if (started) return;
	started = true;
	sentHooks.push(run);
	const ready = () => {
		if (callerFax.state === 'ready') seed();
		else setTimeout(ready, 200);
	};
	if (callerFax.state !== 'ready') void callerFax.load();
	ready();
}
