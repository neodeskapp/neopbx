<!--
  Settings › Calling (server.config): the server's country, whose number
  plan reads every number and names the emergency numbers; the area code
  that local numbers get; how long the call journal keeps calls; and the
  extension the failsafe rings for inbound calls while the server is down
  (GET and PATCH /api/calling/settings, GET /api/calling/countries;
  docs/calling.md). A save applies at once.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		getCallingSettings,
		listCountries,
		saveCallingSettings,
		type CallingSettings,
		type CountryPlan
	} from '#lib/api/callrules.ts';
	import { listDestinations, type DestinationOption } from '#lib/api/trunks.ts';
	import { formatNumber, regionName } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import ChangesBar from '#lib/ui/settings/ChangesBar.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { SettingsDraft, saveAndConfirm } from '#lib/ui/settings/draft.svelte.ts';

	type Values = {
		country: string;
		area_code: string;
		journal_retention_days: string;
		inbound_fallback_extension_id: string;
	};

	const valuesOf = (s: CallingSettings | null): Values => ({
		country: s?.country ?? 'DE',
		area_code: s?.area_code ?? '',
		journal_retention_days: String(s?.journal_retention_days ?? 365),
		inbound_fallback_extension_id: s?.inbound_fallback_extension_id ?? ''
	});

	const draft = new SettingsDraft<Values>(valuesOf(null), {
		country: { label: t('settings.calling.country'), format: (v) => regionName(String(v)) },
		area_code: { label: t('settings.calling.area_code') },
		journal_retention_days: { label: t('settings.calling.retention') },
		inbound_fallback_extension_id: { label: t('settings.calling.fallback') }
	});
	$effect(() => draft.track());

	let loaded = $state(false);
	let error = $state<string | null>(null);
	let countries = $state.raw<CountryPlan[]>([]);
	let extensions = $state.raw<DestinationOption[]>([]);

	async function load() {
		try {
			const [s, c] = await Promise.all([getCallingSettings(), listCountries()]);
			countries = c;
			draft.load(valuesOf(s));
			loaded = true;
			error = null;
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('settings.load_failed');
		}
		listDestinations({ kind: 'extension' }).then(
			(list) => (extensions = list),
			() => (extensions = [])
		);
	}

	$effect(() => {
		untrack(() => void load());
	});

	async function save() {
		await saveAndConfirm(draft, async (changes) => {
			const body: Partial<CallingSettings> = {};
			for (const c of changes) {
				if (c.field === 'journal_retention_days')
					body.journal_retention_days = Number(draft.values.journal_retention_days);
				else if (c.field === 'country') body.country = draft.values.country;
				else if (c.field === 'area_code') body.area_code = draft.values.area_code.trim();
				else if (c.field === 'inbound_fallback_extension_id')
					body.inbound_fallback_extension_id = draft.values.inbound_fallback_extension_id;
			}
			draft.load(valuesOf(await saveCallingSettings(body)));
		});
	}

	const plan = $derived(countries.find((c) => c.country === draft.values.country));
	const retentionError = $derived.by(() => {
		const n = Number(draft.values.journal_retention_days);
		return Number.isInteger(n) && n >= 0 && n <= 3650 ? '' : t('settings.calling.retention_invalid');
	});
	const areaError = $derived(
		/^[0-9]{0,6}$/.test(draft.values.area_code.trim()) ? '' : t('settings.calling.area_code_invalid')
	);
</script>

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !loaded}
	<States kind="loading" />
{:else}
	<SettingsBody>
		<SettingsGroup
			id="calling-numbers-group"
			title={t('settings.calling.numbers_title')}
			description={t('settings.calling.numbers_desc')}
			consequence={t('settings.calling.applies_now')}
		>
			<SettingRow
				id="calling-country"
				label={t('settings.calling.country')}
				help={plan
					? t('settings.calling.country_help', {
							code: plan.country_code,
							numbers: plan.emergency_numbers.join(', ')
						})
					: ''}
				changed={draft.isChanged('country')}
			>
				{#snippet control(f)}
					<Select
						id={f.id}
						describedby={f.describedby}
						width="host"
						options={countries.map((c) => ({ value: c.country, label: regionName(c.country) }))}
						value={draft.values.country}
						onchange={(e) => draft.set('country', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
			<SettingRow
				id="calling-area-code"
				label={t('settings.calling.area_code')}
				help={t('settings.calling.area_code_help')}
				changed={draft.isChanged('area_code')}
				error={areaError}
			>
				{#snippet control(f)}
					<Input
						id={f.id}
						describedby={f.describedby}
						invalid={f.invalid}
						width="short"
						inputmode="numeric"
						placeholder="30"
						value={draft.values.area_code}
						oninput={(e) => draft.set('area_code', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="calling-journal-group"
			title={t('settings.calling.journal_title')}
			description={t('settings.calling.journal_desc')}
			consequence={t('settings.calling.applies_now')}
		>
			<SettingRow
				id="calling-retention"
				label={t('settings.calling.retention')}
				help={t('settings.calling.retention_help', { max: formatNumber(3650) })}
				changed={draft.isChanged('journal_retention_days')}
				error={retentionError}
			>
				{#snippet control(f)}
					<Input
						id={f.id}
						describedby={f.describedby}
						invalid={f.invalid}
						width="short"
						type="number"
						min={0}
						max={3650}
						value={draft.values.journal_retention_days}
						oninput={(e) => draft.set('journal_retention_days', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="calling-failsafe-group"
			title={t('settings.calling.failsafe_title')}
			description={t('settings.calling.failsafe_desc')}
			consequence={t('settings.calling.applies_now')}
		>
			<SettingRow
				id="calling-fallback"
				label={t('settings.calling.fallback')}
				help={t('settings.calling.fallback_help')}
				changed={draft.isChanged('inbound_fallback_extension_id')}
			>
				{#snippet control(f)}
					<Select
						id={f.id}
						describedby={f.describedby}
						width="host"
						options={[
							{ value: '', label: t('settings.calling.fallback_none') },
							...extensions.map((x) => ({ value: x.id, label: `${x.number} ${x.name}` }))
						]}
						value={draft.values.inbound_fallback_extension_id}
						onchange={(e) => draft.set('inbound_fallback_extension_id', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
		</SettingsGroup>
		{#snippet bar()}<ChangesBar {draft} onsave={save} />{/snippet}
	</SettingsBody>
{/if}
