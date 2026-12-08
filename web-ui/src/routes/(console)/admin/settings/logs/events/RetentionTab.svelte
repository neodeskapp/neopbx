<!--
  How long the logs are kept: the event log, the queue agents' states and
  the runs of scheduled reports, in days. log.view reads them; changing
  them needs server.config and a step-up. The call journal's retention is
  in the calling settings, the audit log keeps a year.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import { getLogSettings, saveLogSettings, type LogSettings } from '#lib/api/logs.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { StepUpCancelled, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import Skeleton from '#lib/ui/Skeleton.svelte';

	let settings = $state.raw<LogSettings | null>(null);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let values = $state({ event: 90, states: 365, runs: 400 });
	const writable = $derived(canWrite('server.config'));

	async function load() {
		loading = true;
		try {
			const s = await getLogSettings();
			settings = s;
			values = {
				event: s.event_retention_days,
				states: s.agent_state_retention_days,
				runs: s.report_run_retention_days
			};
			loadError = null;
		} catch (err) {
			loadError = err instanceof ApiError && err.status !== 500 ? err.message : t('logs.retention_failed');
		} finally {
			loading = false;
		}
	}

	$effect(() => {
		void load();
	});

	const min = $derived(settings?.min_days ?? 1);
	const max = $derived(settings?.max_days ?? 3650);
	const invalid = (n: number) => !Number.isInteger(n) || n < min || n > max;
	const errorOf = (n: number) => (invalid(n) ? t('logs.retention_range', { min, max }) : undefined);

	let saving = $state(false);
	let message = $state('');
	let tone = $state<'ok' | 'error'>('ok');

	async function save(e: SubmitEvent) {
		e.preventDefault();
		if (saving || invalid(values.event) || invalid(values.states) || invalid(values.runs)) return;
		saving = true;
		try {
			const s = await withStepUp(() =>
				saveLogSettings({
					event_retention_days: values.event,
					agent_state_retention_days: values.states,
					report_run_retention_days: values.runs
				})
			);
			settings = s;
			tone = 'ok';
			message = t('logs.retention_saved');
		} catch (err) {
			if (err instanceof StepUpCancelled) return;
			tone = 'error';
			message = err instanceof ApiError && err.status !== 500 ? err.message : t('logs.retention_save_failed');
		} finally {
			saving = false;
		}
	}
</script>

<section class="section" aria-labelledby="retention-title">
	<h2 id="retention-title">{t('logs.tab_retention')}</h2>
	<p class="section-description">{t('logs.retention_description')}</p>
	<ReadOnlyHint writes={['server.config']} />
	{#if loading && !settings}
		<p class="note" role="status">{t('logs.retention_loading')}</p>
		<Skeleton lines={3} />
	{:else if loadError}
		<Notice tone="danger" role="alert" message={loadError} />
		<Button onclick={() => void load()}>{t('errors.try_again')}</Button>
	{:else}
		<form class="retention" onsubmit={save} novalidate>
			<Field
				label={t('logs.retention_events')}
				effect={t('logs.retention_effect')}
				error={errorOf(values.event)}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						{min}
						{max}
						disabled={!writable}
						value={values.event}
						oninput={(e) => (values.event = Number(e.currentTarget.value))}
					/>{/snippet}
			</Field>
			<Field
				label={t('logs.retention_states')}
				effect={t('logs.retention_effect')}
				error={errorOf(values.states)}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						{min}
						{max}
						disabled={!writable}
						value={values.states}
						oninput={(e) => (values.states = Number(e.currentTarget.value))}
					/>{/snippet}
			</Field>
			<Field
				label={t('logs.retention_runs')}
				effect={t('logs.retention_effect')}
				error={errorOf(values.runs)}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						{min}
						{max}
						disabled={!writable}
						value={values.runs}
						oninput={(e) => (values.runs = Number(e.currentTarget.value))}
					/>{/snippet}
			</Field>
			<p class="note">
				{t('logs.retention_elsewhere')}
				<a href={link('/admin/settings/server/calling')}>{t('logs.retention_calling_link')}</a>
			</p>
			{#if writable}
				<div class="save-row">
					<Button variant="primary" type="submit" busy={saving}>{t('logs.retention_save')}</Button>
					<FormStatus {message} {tone} />
				</div>
			{/if}
		</form>
	{/if}
</section>

<style>
	.note {
		margin: 0 0 var(--space-3);
		color: var(--text-muted);
		font-size: var(--text-sm);
		max-width: var(--measure);
	}
	.save-row {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-3);
		align-items: center;
	}
</style>
