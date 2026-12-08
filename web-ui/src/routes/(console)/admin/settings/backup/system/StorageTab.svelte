<!--
  System › Storage (docs/system.md): how full each disk the server writes
  to is, what each kind of data takes with its retention and the page that
  sets it, and when a disk counts as low and as full. The event log and the
  system notifications follow those thresholds.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		getStorage,
		measureStorage,
		saveStorageThresholds,
		type StorageArea,
		type StorageDisk,
		type StorageReport
	} from '#lib/api/system.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { formatBytes, formatNumber } from '#lib/i18n/format.ts';
	import { link } from '#lib/nav.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import { AREA_KEY, DISK_KEY, DISK_TONE, retentionSaid } from '#lib/system/system.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Meter from '#lib/ui/Meter.svelte';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import type { Column } from '#lib/ui/table.ts';

	let report = $state.raw<StorageReport | null>(null);
	let error = $state<string | null>(null);
	const writable = $derived(canWrite('server.config'));
	let low = $state(15);
	let full = $state(5);

	async function load() {
		try {
			report = await getStorage();
			low = report.thresholds.low_free_percent;
			full = report.thresholds.full_free_percent;
			error = null;
		} catch (err) {
			error = failureText(err, t('system.load_failed'));
		}
	}
	$effect(() => {
		untrack(() => void load());
	});

	let measuring = $state(false);
	let measureLine = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({
		message: '',
		tone: 'neutral'
	});
	async function measure() {
		measuring = true;
		try {
			report = await measureStorage();
			measureLine = { message: t('system.storage.measured'), tone: 'ok' };
		} catch (err) {
			measureLine = { message: failureText(err, t('system.load_failed')) ?? '', tone: 'error' };
		} finally {
			measuring = false;
		}
	}

	const thresholdError = $derived(
		!Number.isInteger(low) || !Number.isInteger(full) || full < 1 || low > 50 || full >= low
			? t('system.storage.threshold_range')
			: undefined
	);
	let saving = $state(false);
	let saveLine = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({
		message: '',
		tone: 'neutral'
	});
	async function save(e: SubmitEvent) {
		e.preventDefault();
		if (thresholdError) return;
		saving = true;
		saveLine = { message: '', tone: 'neutral' };
		try {
			await withStepUp(() => saveStorageThresholds({ low_free_percent: low, full_free_percent: full }));
			saveLine = { message: t('system.saved'), tone: 'ok' };
			void load();
		} catch (err) {
			const text = failureText(err, t('system.save_failed'));
			if (text) saveLine = { message: text, tone: 'error' };
		} finally {
			saving = false;
		}
	}

	const columns = $derived<Column<StorageArea>[]>([
		{ id: 'area', label: t('system.storage.col_area'), cell: areaCell, primary: true },
		{ id: 'size', label: t('system.storage.col_size'), cell: sizeCell, align: 'num' },
		{ id: 'rows', label: t('system.storage.col_rows'), cell: rowsCell, align: 'num' },
		{ id: 'retention', label: t('system.storage.col_retention'), cell: retentionCell, minWidth: '12rem' }
	]);
</script>

{#snippet areaCell(a: StorageArea)}{t(AREA_KEY[a.key])}{/snippet}
{#snippet sizeCell(a: StorageArea)}{a.size_bytes < 0 ? '' : formatBytes(a.size_bytes)}{/snippet}
{#snippet rowsCell(a: StorageArea)}{a.rows < 0 ? '' : formatNumber(a.rows)}{/snippet}
{#snippet retentionCell(a: StorageArea)}
	{@const r = retentionSaid(a)}
	{t(r.key, r.vars)}
	{#if a.settings_path}
		<a class="cell-link" href={link(a.settings_path)}>{t('system.storage.change')}</a>
	{/if}
{/snippet}

{#snippet disk(d: StorageDisk)}
	<li class="disk">
		<div class="disk-head">
			<span class="mono" dir="ltr">{d.path}</span>
			<Status tone={DISK_TONE[d.state]} label={t(DISK_KEY[d.state])} />
		</div>
		<Meter
			value={d.total_bytes - d.free_bytes}
			max={d.total_bytes}
			high={100 - (report?.thresholds.low_free_percent ?? 15)}
			full={100 - (report?.thresholds.full_free_percent ?? 5)}
			text={t('system.storage.free_of', {
				free: formatBytes(d.free_bytes),
				total: formatBytes(d.total_bytes)
			})}
		/>
	</li>
{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !report}
	<States kind="loading" />
{:else}
	<section class="section" aria-labelledby="disks-title">
		<h2 id="disks-title">{t('system.storage.disks_title')}</h2>
		<p class="note">{t('system.storage.disks_desc')}</p>
		{#if report.disks.length === 0}
			<p class="note">{t('system.storage.no_disks')}</p>
		{:else}
			<ul class="disks">
				{#each report.disks as d (d.path)}{@render disk(d)}{/each}
			</ul>
		{/if}
	</section>

	<section class="section" aria-labelledby="areas-title">
		<h2 id="areas-title">{t('system.storage.areas_title')}</h2>
		<p class="note">{t('system.storage.areas_desc')} <Time value={report.measured_at} /></p>
		<Table
			rows={report.areas}
			{columns}
			key={(a) => a.key}
			label={t('system.storage.areas_title')}
			emptyText={t('system.storage.areas_empty')}
		/>
		<div class="actions">
			<Button icon="refresh" busy={measuring} onclick={() => void measure()}
				>{t('system.storage.measure')}</Button
			>
			<FormStatus message={measureLine.message} tone={measureLine.tone} />
		</div>
	</section>

	<section class="section" aria-labelledby="thresholds-title">
		<h2 id="thresholds-title">{t('system.storage.thresholds_title')}</h2>
		<p class="note">{t('system.storage.thresholds_desc')}</p>
		<ReadOnlyHint writes={['server.config']} />
		<form class="form" onsubmit={save} novalidate>
			<Field
				label={t('system.storage.low')}
				hint={t('system.storage.low_hint')}
				error={thresholdError}
				width="short"
				>{#snippet children(f)}<Input
						{...f}
						type="number"
						min={2}
						max={50}
						disabled={!writable}
						value={low}
						oninput={(e) => (low = Number(e.currentTarget.value))}
					/>{/snippet}</Field
			>
			<Field label={t('system.storage.full')} hint={t('system.storage.full_hint')} width="short"
				>{#snippet children(f)}<Input
						{...f}
						type="number"
						min={1}
						max={49}
						disabled={!writable}
						value={full}
						oninput={(e) => (full = Number(e.currentTarget.value))}
					/>{/snippet}</Field
			>
			{#if writable}
				<div class="actions">
					<Button variant="primary" type="submit" busy={saving}>{t('system.save')}</Button>
					<FormStatus message={saveLine.message} tone={saveLine.tone} />
				</div>
			{/if}
		</form>
	</section>
{/if}

<style>
	.section {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.note {
		margin: 0;
		color: var(--text-muted);
		max-width: var(--measure);
	}
	.disks {
		list-style: none;
		margin: 0;
		padding: 0;
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
		max-width: var(--measure);
	}
	.disk {
		display: flex;
		flex-direction: column;
		gap: var(--space-2);
	}
	.disk-head {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-3);
		justify-content: space-between;
		align-items: baseline;
	}
	.mono {
		font-family: var(--mono);
		overflow-wrap: anywhere;
	}
	.cell-link {
		margin-inline-start: var(--space-2);
	}
	.actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		align-items: center;
	}
	.form {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
		max-width: var(--measure);
	}
</style>
