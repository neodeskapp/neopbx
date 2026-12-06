<!--
  Security › Call limits (server.config): the limits of outside calls
  against toll fraud (GET and PUT /api/security/call-limits): the
  countries calls abroad may go to, how many outside calls one extension
  may have at once, the longest outside call, and the minutes per day and
  extension to national, mobile and foreign numbers. Below, each
  department with the limits that apply to it; Change limits opens the
  sheet for its own values (DepartmentLimitsSheet). Emergency calls are
  never limited.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		getCallLimits,
		listCountries,
		saveCallLimits,
		type CallLimitsAnswer,
		type Country
	} from '#lib/api/security.ts';
	import { formatNumber, formatWords, regionName } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Input from '#lib/ui/Input.svelte';
	import States from '#lib/ui/States.svelte';
	import Table from '#lib/ui/Table.svelte';
	import ChangesBar from '#lib/ui/settings/ChangesBar.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { SettingsDraft, saveAndConfirm } from '#lib/ui/settings/draft.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import CountryPicker from './CountryPicker.svelte';
	import DepartmentLimitsSheet from './DepartmentLimitsSheet.svelte';
	import { hasOwnLimits, toCallLimits, toLimitValues, type LimitValues } from './security.ts';

	type Row = CallLimitsAnswer['departments'][number];
	const writable = canWrite('server.config');
	const mins = (v: unknown) => tn('settings.minutes_one', 'settings.minutes_other', Number(v));
	const draft = new SettingsDraft<LimitValues>(toLimitValues(null), {
		allowed_countries: { label: t('security.allowed_countries') },
		max_outbound_calls: { label: t('security.max_outbound_calls') },
		max_call_minutes: { label: t('security.max_call_minutes'), format: mins },
		daily_national_minutes: { label: t('security.daily_national'), format: mins },
		daily_mobile_minutes: { label: t('security.daily_mobile'), format: mins },
		daily_international_minutes: { label: t('security.daily_international'), format: mins }
	});
	$effect(() => draft.track());

	let current = $state.raw<CallLimitsAnswer | null>(null);
	let countries = $state.raw<Country[]>([]);
	let error = $state<string | null>(null);

	async function load() {
		try {
			const [limits, list] = await Promise.all([getCallLimits(), listCountries()]);
			current = limits;
			countries = list;
			draft.load(toLimitValues(limits.server));
			error = null;
		} catch (err) {
			error = err instanceof ApiError && err.message ? err.message : t('security.limits_failed');
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	async function save() {
		await saveAndConfirm(draft, async () => {
			const body = toCallLimits(draft.values);
			current = await withStepUp(() => saveCallLimits(body));
			draft.load(toLimitValues(current.server));
		});
	}

	type NumberField =
		| 'max_outbound_calls'
		| 'max_call_minutes'
		| 'daily_national_minutes'
		| 'daily_mobile_minutes'
		| 'daily_international_minutes';

	let editing = $state<Row | null>(null);

	function countryNames(codes: readonly string[]): string {
		if (!codes.length) return t('security.countries_all');
		return formatWords(
			codes.map((code) => {
				const region = countries.find((c) => c.code === code)?.regions[0];
				return region ? regionName(region, code) : `+${code}`;
			})
		);
	}

	function summary(r: Row): string {
		const e = r.effective;
		const calls = e.max_outbound_calls
			? tn('security.calls_at_once_one', 'security.calls_at_once_other', e.max_outbound_calls)
			: t('security.calls_no_limit');
		const length = e.max_call_seconds
			? t('security.longest_call', { minutes: formatNumber(Math.round(e.max_call_seconds / 60)) })
			: t('security.length_no_limit');
		return `${calls}, ${length}`;
	}

	const columns = $derived<Column<Row>[]>([
		{
			id: 'department',
			label: t('security.col_department'),
			cell: deptCell,
			primary: true,
			minWidth: '10rem'
		},
		{ id: 'countries', label: t('security.col_countries'), cell: countriesCell, minWidth: '10rem' },
		{ id: 'limits', label: t('security.col_limits'), cell: limitsCell, minWidth: '12rem' },
		{
			id: 'actions',
			label: t('security.col_actions'),
			labelHidden: true,
			cell: actionsCell,
			align: 'actions' as const
		}
	]);
</script>

{#snippet deptCell(r: Row)}
	{r.department_name}
	<span class="cell-sub">{hasOwnLimits(r.own) ? t('security.own_values') : t('security.inherits')}</span>
{/snippet}
{#snippet countriesCell(r: Row)}{countryNames(r.effective.allowed_countries)}{/snippet}
{#snippet limitsCell(r: Row)}{summary(r)}{/snippet}
{#snippet actionsCell(r: Row)}
	{#if writable}
		<Button size="sm" icon={ICONS.edit} onclick={() => (editing = r)}
			>{t('security.dept_edit')}<span class="sr-only">: {r.department_name}</span></Button
		>
	{/if}
{/snippet}

{#snippet number(field: NumberField, f: { id: string; describedby: string | undefined })}
	<Input
		id={f.id}
		describedby={f.describedby}
		type="number"
		width="short"
		min={0}
		value={draft.values[field]}
		oninput={(e) => draft.set(field, Number(e.currentTarget.value))}
	/>
{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !current}
	<States kind="loading" />
{:else}
	<SettingsBody>
		<SettingsGroup
			id="server-limits"
			title={t('security.limits_title')}
			description={t('security.limits_desc')}
			consequence={t('security.limits_effect')}
		>
			<SettingRow
				id="allowed-countries"
				label={t('security.allowed_countries')}
				help={t('security.allowed_countries_help')}
				changed={draft.isChanged('allowed_countries')}
			>
				{#snippet control(f)}
					<CountryPicker
						id={f.id}
						describedby={f.describedby}
						{countries}
						selected={draft.values.allowed_countries}
						onchange={(codes) => draft.set('allowed_countries', codes)}
					/>
				{/snippet}
			</SettingRow>
			<SettingRow
				id="max-outbound-calls"
				label={t('security.max_outbound_calls')}
				help={t('security.max_outbound_calls_help')}
				changed={draft.isChanged('max_outbound_calls')}
			>
				{#snippet control(f)}{@render number('max_outbound_calls', f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="max-call-minutes"
				label={t('security.max_call_minutes')}
				help={t('security.max_call_minutes_help')}
				changed={draft.isChanged('max_call_minutes')}
			>
				{#snippet control(f)}{@render number('max_call_minutes', f)}{/snippet}
			</SettingRow>
		</SettingsGroup>
		<SettingsGroup
			id="daily-limits"
			title={t('security.daily_title')}
			description={t('security.daily_desc')}
			consequence={t('security.limits_effect')}
		>
			<SettingRow
				id="daily-national"
				label={t('security.daily_national')}
				help={t('security.zero_no_limit')}
				changed={draft.isChanged('daily_national_minutes')}
			>
				{#snippet control(f)}{@render number('daily_national_minutes', f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="daily-mobile"
				label={t('security.daily_mobile')}
				help={t('security.zero_no_limit')}
				changed={draft.isChanged('daily_mobile_minutes')}
			>
				{#snippet control(f)}{@render number('daily_mobile_minutes', f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="daily-international"
				label={t('security.daily_international')}
				help={t('security.zero_no_limit')}
				changed={draft.isChanged('daily_international_minutes')}
			>
				{#snippet control(f)}{@render number('daily_international_minutes', f)}{/snippet}
			</SettingRow>
		</SettingsGroup>
		<SettingsGroup
			id="department-limits"
			title={t('security.departments_title')}
			description={t('security.departments_desc')}
		>
			<div class="group-body dept-table">
				<Table
					rows={current.departments}
					{columns}
					key={(r) => r.department_id}
					label={t('security.departments_title')}
					emptyText={t('security.departments_empty')}
				/>
			</div>
		</SettingsGroup>
		{#snippet bar()}<ChangesBar {draft} onsave={save} />{/snippet}
	</SettingsBody>
	{#if editing}
		<DepartmentLimitsSheet
			departmentName={editing.department_name}
			own={editing.own}
			server={current.server}
			{countries}
			onclose={() => (editing = null)}
			onsaved={(a) => {
				current = a;
				editing = null;
				toast.success(t('security.dept_saved'));
			}}
		/>
	{/if}
	<StepUpHost />
{/if}

<style>
	.group-body {
		padding-inline: var(--row-pad-x);
	}
	.dept-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
