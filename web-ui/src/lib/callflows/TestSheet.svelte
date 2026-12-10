<!--
  The debugger (callflow.edit): runs the draft or the published version
  against an Asterisk simulated on the server, with a scripted caller: the
  keys pressed each time the flow waits (one line each, an empty line
  presses nothing), the caller's number, the answers of the HTTP requests
  and the state of office hours. The result says how the flow ended, the
  path the call took (also drawn on the canvas), every step of the trace
  and the variables at the end. Nothing reaches a phone, a provider or a
  mail server; HTTP requests go out only when asked to.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import { testFlow, type FlowDocument, type Run, type Script } from '#lib/api/callflows.ts';
	import { formatDuration, formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import ChoiceList from '#lib/ui/ChoiceList.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import Textarea from '#lib/ui/Textarea.svelte';
	import { EVENT_KEY, RESULT_KEY, textOf, typeName } from './labels.ts';

	interface Props {
		flowId: string;
		doc: FlowDocument;
		published: boolean;
		/** The draft has unsaved changes: the run uses the saved draft */
		dirty: boolean;
		onclose: () => void;
		onrun: (run: Run) => void;
	}

	let { flowId, doc, published, dirty, onclose, onrun }: Props = $props();

	let source = $state<'draft' | 'published'>('draft');
	let caller = $state('+493023125017');
	let did = $state('');
	let keys = $state('1');
	let live = $state(false);
	let answers = $state(
		untrack(() => doc.nodes)
			.filter((n) => n.type === 'http_request')
			.map((n) => ({ id: n.id, status: '200', body: '{}', fail: false }))
	);
	let hours = $state<Record<string, string>>({});
	let busy = $state(false);
	let error = $state('');
	let run = $state.raw<Run | null>(null);

	const httpNodes = $derived(doc.nodes.filter((n) => n.type === 'http_request'));
	const hoursNodes = $derived(doc.nodes.filter((n) => n.type === 'office_hours'));
	const records = $derived(doc.nodes.some((n) => n.type === 'record'));
	// The made-up caller says something when the flow records, unless set silent
	let silent = $state(false);
	const name = (id: string) => {
		const n = doc.nodes.find((x) => x.id === id);
		return n ? n.label || typeName(n.type) : id;
	};

	const stateOptions = $derived([
		{ value: 'open', label: t('callflows.port.open') },
		{ value: 'closed', label: t('callflows.port.closed') },
		{ value: 'break', label: t('callflows.port.break') },
		{ value: 'holiday', label: t('callflows.port.holiday') }
	]);

	async function start() {
		busy = true;
		error = '';
		const script: Script = {
			caller_number: caller.trim() || undefined,
			did: did.trim() || undefined,
			inputs: keys.split('\n').map((s) => s.trim()),
			live_requests: live,
			silent_caller: silent,
			responses: live
				? []
				: httpNodes.map((n) => {
						const a = answers.find((x) => x.id === n.id) ?? { status: '200', body: '{}', fail: false };
						return { node_id: n.id, status: Number(a.status) || 200, body: a.body, fail: a.fail };
					}),
			hours: Object.fromEntries(
				hoursNodes.map((n) => {
					const cfg = n.config as { schedule_id?: string };
					return [cfg.schedule_id ?? '', (hours[n.id] ?? 'open') as 'open' | 'closed' | 'break' | 'holiday'];
				})
			)
		};
		if (keys.trim() === '') script.inputs = [];
		try {
			run = await testFlow(flowId, source, script);
			onrun(run);
		} catch (err) {
			error = err instanceof ApiError ? err.message : t('callflows.test_failed');
		} finally {
			busy = false;
		}
	}

	const resultTone = (r: string) =>
		r === 'transfer' || r === 'disconnect' ? 'good' : r === 'left' || r === 'running' ? 'neutral' : 'danger';
	interface TraceRow {
		i: number;
		node: string;
		event: string;
		detail: string;
	}
	const traceRows = $derived<TraceRow[]>(
		(run?.events ?? []).map((ev, i) => ({
			i,
			node: name(ev.node_id),
			event: textOf(EVENT_KEY, ev.event),
			detail: [ev.port ? t('callflows.trace_port', { port: ev.port }) : '', ev.detail]
				.filter(Boolean)
				.join(' ')
		}))
	);
	const traceColumns = $derived<Column<TraceRow>[]>([
		{ id: 'node', label: t('callflows.trace_node'), cell: nodeCell },
		{ id: 'event', label: t('callflows.trace_event'), cell: eventCell },
		{ id: 'detail', label: t('callflows.trace_detail'), cell: detailCell, minWidth: '12rem' }
	]);
	const varFacts = $derived(
		run ? Object.entries(run.variables).map(([k, v]) => ({ label: k, value: String(v) })) : []
	);
</script>

{#snippet nodeCell(r: TraceRow)}{r.node}{/snippet}
{#snippet eventCell(r: TraceRow)}{r.event}{/snippet}
{#snippet detailCell(r: TraceRow)}<span class="trace-detail">{r.detail}</span>{/snippet}

<Sheet class="test-sheet" title={t('callflows.test_title')} wide {onclose}>
	<p class="test-about">{t('callflows.test_about')}</p>
	{#if published}
		<ChoiceList
			label={t('callflows.test_source')}
			choices={[
				{
					value: 'draft',
					title: t('callflows.test_draft'),
					description: dirty ? t('callflows.test_draft_unsaved') : undefined
				},
				{ value: 'published', title: t('callflows.test_published') }
			]}
			bind:value={source}
			name="test-source"
		/>
	{:else if dirty}
		<p class="test-note">{t('callflows.test_draft_unsaved')}</p>
	{/if}
	<Field label={t('callflows.test_keys')} hint={t('callflows.test_keys_hint')}>
		{#snippet children(f)}<Textarea {...f} class="test-keys" rows={3} bind:value={keys} />{/snippet}
	</Field>
	<Field label={t('callflows.test_caller')} hint={t('callflows.test_caller_hint')} width="medium">
		{#snippet children(f)}<Input {...f} class="test-caller" bind:value={caller} />{/snippet}
	</Field>
	<Field label={t('callflows.test_did')} hint={t('callflows.test_did_hint')} width="medium">
		{#snippet children(f)}<Input {...f} bind:value={did} />{/snippet}
	</Field>
	{#each hoursNodes as n (n.id)}
		<Field label={t('callflows.test_hours_of', { name: name(n.id) })} width="medium">
			{#snippet children(f)}<Select
					{...f}
					options={stateOptions}
					value={hours[n.id] ?? 'open'}
					onchange={(e) => (hours[n.id] = e.currentTarget.value)}
				/>{/snippet}
		</Field>
	{/each}
	{#if records}
		<Checkbox
			label={t('callflows.test_silent')}
			hint={t('callflows.test_silent_hint')}
			bind:checked={silent}
		/>
	{/if}
	{#if httpNodes.length}
		<Checkbox label={t('callflows.test_live')} hint={t('callflows.test_live_hint')} bind:checked={live} />
		{#if !live}
			{#each answers as a (a.id)}
				<fieldset class="answer">
					<legend>{t('callflows.test_answer_of', { name: name(a.id) })}</legend>
					<Checkbox label={t('callflows.test_no_answer')} bind:checked={a.fail} />
					{#if !a.fail}
						<Field label={t('callflows.test_status')} width="short">
							{#snippet children(f)}<Input {...f} inputmode="numeric" bind:value={a.status} />{/snippet}
						</Field>
						<Field label={t('callflows.test_body')}>
							{#snippet children(f)}<Textarea {...f} rows={3} bind:value={a.body} />{/snippet}
						</Field>
					{/if}
				</fieldset>
			{/each}
		{/if}
	{/if}
	<div class="test-run">
		<Button variant="primary" class="test-start" {busy} onclick={() => void start()}
			>{t('callflows.test_run')}</Button
		>
		<FormStatus message={error} tone="error" />
	</div>

	{#if run}
		<section class="test-result" aria-labelledby="test-result-title" aria-live="polite">
			<h3 id="test-result-title">{t('callflows.test_result')}</h3>
			<p>
				<Status tone={resultTone(run.result)} label={textOf(RESULT_KEY, run.result)} />
				{t('callflows.test_summary', {
					steps: formatNumber(run.path.length),
					inputs: formatNumber(run.inputs_used),
					duration: formatDuration(run.duration_ms / 1000)
				})}
			</p>
			<h4>{t('callflows.test_path')}</h4>
			<ol class="test-path">
				{#each run.path as id, i (i)}<li>{name(id)}</li>{/each}
			</ol>
			{#if run.mails.length}
				<h4>{t('callflows.test_mails')}</h4>
				<ul>
					{#each run.mails as m, i (i)}<li>{m}</li>{/each}
				</ul>
			{/if}
			{#if varFacts.length}
				<h4>{t('callflows.test_variables')}</h4>
				<Facts items={varFacts} />
			{/if}
			<h4 id="trace-title">{t('callflows.test_trace')}</h4>
			<Table
				rows={traceRows}
				columns={traceColumns}
				key={(r) => String(r.i)}
				label={t('callflows.test_trace')}
			/>
		</section>
	{/if}
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.close')}</Button>
	{/snippet}
</Sheet>

<style>
	.test-about,
	.test-note {
		color: var(--text-muted);
		margin: 0 0 var(--space-4);
		max-inline-size: var(--measure);
	}
	.answer {
		border: 1px solid var(--rule);
		border-radius: var(--radius);
		padding: var(--space-3);
		margin: 0 0 var(--space-3);
	}
	.answer legend {
		padding: 0 var(--space-1);
		font-weight: var(--strong);
	}
	.test-run {
		display: flex;
		gap: var(--space-3);
		align-items: center;
		margin: var(--space-4) 0;
	}
	.test-result h3 {
		margin: var(--space-5) 0 var(--space-2);
	}
	.test-result h4 {
		margin: var(--space-4) 0 var(--space-2);
		font-size: var(--text-md);
	}
	.test-path {
		margin: 0;
		padding-inline-start: var(--space-5);
	}
	.trace-detail {
		overflow-wrap: anywhere;
	}
</style>
