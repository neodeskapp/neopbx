<!--
  Settings › Fax (server.config): how faxes go (error correction, T.38,
  the speed, T.38 on analogue adapters), how faxes are sent (resolution,
  tries, the largest file, the cover page text), fax detection's listening
  time and how long faxes are kept (GET and PATCH /api/fax/settings). A
  browser session proves the password again before a save (decision P26).
  Every change applies to the next fax.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { getFaxSettings, getLimits, saveFaxSettings, type FaxSettings } from '#lib/api/fax.ts';
	import { formatModemRate, formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { withStepUp } from '#lib/people/step-up.svelte.ts';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import Textarea from '#lib/ui/Textarea.svelte';
	import ChangesBar from '#lib/ui/settings/ChangesBar.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { SettingsDraft, saveAndConfirm } from '#lib/ui/settings/draft.svelte.ts';
	import { FAX_RATES, faxChange, faxValues, type FaxValues } from './fax-values.ts';

	const draft = new SettingsDraft<FaxValues>(faxValues(null), {
		ecm: { label: t('settings.fax.ecm') },
		t38: { label: t('settings.fax.t38') },
		adapter_t38: { label: t('settings.fax.adapter_t38') },
		min_rate_bps: { label: t('settings.fax.min_rate') },
		max_rate_bps: { label: t('settings.fax.max_rate') },
		resolution: { label: t('settings.fax.resolution') },
		attempts: { label: t('settings.fax.attempts') },
		retry_minutes: { label: t('settings.fax.retry_minutes') },
		max_upload_mb: { label: t('settings.fax.max_upload') },
		max_pages: { label: t('settings.fax.max_pages') },
		cover_template: { label: t('settings.fax.cover_template') },
		detect_seconds: { label: t('settings.fax.detect_seconds') },
		retention_days: { label: t('settings.fax.retention_days') }
	});
	$effect(() => draft.track());

	let loaded = $state(false);
	let error = $state<string | null>(null);
	let placeholders = $state.raw<string[]>([]);

	async function load() {
		try {
			draft.load(faxValues(await getFaxSettings()));
			loaded = true;
			error = null;
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('settings.load_failed');
		}
		getLimits()
			.then((l) => (placeholders = l.cover_placeholders))
			.catch(() => (placeholders = []));
	}

	$effect(() => {
		untrack(() => void load());
	});

	async function save() {
		await saveAndConfirm(draft, async (changes) => {
			const saved: FaxSettings = await withStepUp(() =>
				saveFaxSettings(
					faxChange(
						draft.values,
						changes.map((c) => c.field as keyof FaxValues)
					)
				)
			);
			draft.load(faxValues(saved));
		});
	}

	const rateOptions = $derived(FAX_RATES.map((r) => ({ value: r, label: formatModemRate(r) })));
	const resolutionOptions = $derived([
		{ value: 'fine' as const, label: t('settings.fax.resolution_fine') },
		{ value: 'normal' as const, label: t('settings.fax.resolution_normal') }
	]);
	const rateError = $derived(
		draft.values.min_rate_bps <= draft.values.max_rate_bps ? '' : t('settings.fax.rate_invalid')
	);
	const range = (
		field: 'attempts' | 'retry_minutes' | 'max_upload_mb' | 'max_pages' | 'detect_seconds' | 'retention_days',
		min: number,
		max: number
	) => {
		const v = Number(draft.values[field]);
		return Number.isInteger(v) && v >= min && v <= max
			? ''
			: t('settings.fax.range', { min: formatNumber(min), max: formatNumber(max) });
	};
</script>

{#snippet number(
	field: 'attempts' | 'retry_minutes' | 'max_upload_mb' | 'max_pages' | 'detect_seconds' | 'retention_days',
	min: number,
	max: number,
	f: { id: string; describedby: string | undefined; invalid: boolean }
)}
	<Input
		id={f.id}
		describedby={f.describedby}
		invalid={f.invalid}
		type="number"
		width="short"
		{min}
		{max}
		value={draft.values[field]}
		oninput={(e) => draft.set(field, Number(e.currentTarget.value))}
	/>
{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !loaded}
	<States kind="loading" />
{:else}
	<SettingsBody>
		<SettingsGroup
			id="fax-transfer-group"
			title={t('settings.fax.transfer_title')}
			description={t('settings.fax.transfer_desc')}
			consequence={t('settings.fax.next_fax')}
		>
			<SettingRow
				id="fax-ecm"
				label={t('settings.fax.ecm')}
				help={t('settings.fax.ecm_help')}
				checked={draft.values.ecm}
				onchange={(on) => draft.set('ecm', on)}
				changed={draft.isChanged('ecm')}
			/>
			<SettingRow
				id="fax-t38"
				label={t('settings.fax.t38')}
				help={t('settings.fax.t38_help')}
				checked={draft.values.t38}
				onchange={(on) => draft.set('t38', on)}
				changed={draft.isChanged('t38')}
			/>
			<SettingRow
				id="fax-adapter-t38"
				label={t('settings.fax.adapter_t38')}
				help={t('settings.fax.adapter_t38_help')}
				checked={draft.values.adapter_t38}
				onchange={(on) => draft.set('adapter_t38', on)}
				changed={draft.isChanged('adapter_t38')}
			/>
			<SettingRow
				id="fax-min-rate"
				label={t('settings.fax.min_rate')}
				changed={draft.isChanged('min_rate_bps')}
				error={rateError}
			>
				{#snippet control(f)}<Select
						id={f.id}
						describedby={f.describedby}
						width="medium"
						options={rateOptions}
						value={draft.values.min_rate_bps}
						onchange={(e) => draft.set('min_rate_bps', Number(e.currentTarget.value))}
					/>{/snippet}
			</SettingRow>
			<SettingRow
				id="fax-max-rate"
				label={t('settings.fax.max_rate')}
				help={t('settings.fax.max_rate_help')}
				changed={draft.isChanged('max_rate_bps')}
			>
				{#snippet control(f)}<Select
						id={f.id}
						describedby={f.describedby}
						width="medium"
						options={rateOptions}
						value={draft.values.max_rate_bps}
						onchange={(e) => draft.set('max_rate_bps', Number(e.currentTarget.value))}
					/>{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="fax-sending-group"
			title={t('settings.fax.sending_title')}
			description={t('settings.fax.sending_desc')}
			consequence={t('settings.fax.next_fax')}
		>
			<SettingRow
				id="fax-resolution"
				label={t('settings.fax.resolution')}
				help={t('settings.fax.resolution_help')}
				changed={draft.isChanged('resolution')}
			>
				{#snippet control(f)}<Select
						id={f.id}
						describedby={f.describedby}
						width="host"
						options={resolutionOptions}
						value={draft.values.resolution}
						onchange={(e) => draft.set('resolution', e.currentTarget.value === 'normal' ? 'normal' : 'fine')}
					/>{/snippet}
			</SettingRow>
			<SettingRow
				id="fax-attempts"
				label={t('settings.fax.attempts')}
				help={t('settings.fax.attempts_help')}
				changed={draft.isChanged('attempts')}
				error={range('attempts', 1, 10)}
			>
				{#snippet control(f)}{@render number('attempts', 1, 10, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="fax-retry-minutes"
				label={t('settings.fax.retry_minutes')}
				changed={draft.isChanged('retry_minutes')}
				error={range('retry_minutes', 1, 1440)}
			>
				{#snippet control(f)}{@render number('retry_minutes', 1, 1440, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="fax-max-upload"
				label={t('settings.fax.max_upload')}
				help={t('settings.fax.max_upload_help')}
				changed={draft.isChanged('max_upload_mb')}
				error={range('max_upload_mb', 1, 50)}
			>
				{#snippet control(f)}{@render number('max_upload_mb', 1, 50, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="fax-max-pages"
				label={t('settings.fax.max_pages')}
				changed={draft.isChanged('max_pages')}
				error={range('max_pages', 1, 200)}
			>
				{#snippet control(f)}{@render number('max_pages', 1, 200, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="fax-cover-template"
				label={t('settings.fax.cover_template')}
				help={t('settings.fax.cover_template_help', {
					placeholders: placeholders.map((p) => `{${p}}`).join(', ')
				})}
				changed={draft.isChanged('cover_template')}
			>
				{#snippet control(f)}<Textarea
						id={f.id}
						describedby={f.describedby}
						rows={8}
						maxlength={2000}
						value={draft.values.cover_template}
						oninput={(e) => draft.set('cover_template', e.currentTarget.value)}
					/>{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="fax-keeping-group"
			title={t('settings.fax.keeping_title')}
			description={t('settings.fax.keeping_desc')}
		>
			<SettingRow
				id="fax-detect-seconds"
				label={t('settings.fax.detect_seconds')}
				help={t('settings.fax.detect_seconds_help')}
				changed={draft.isChanged('detect_seconds')}
				error={range('detect_seconds', 2, 15)}
			>
				{#snippet control(f)}{@render number('detect_seconds', 2, 15, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="fax-retention-days"
				label={t('settings.fax.retention_days')}
				help={t('settings.fax.retention_days_help')}
				changed={draft.isChanged('retention_days')}
				error={range('retention_days', 0, 3650)}
			>
				{#snippet control(f)}{@render number('retention_days', 0, 3650, f)}{/snippet}
			</SettingRow>
		</SettingsGroup>
		{#snippet bar()}<ChangesBar {draft} onsave={save} />{/snippet}
	</SettingsBody>
	<StepUpHost />
{/if}
