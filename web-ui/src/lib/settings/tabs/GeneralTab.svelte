<!--
  Settings › General (server.config): the server's name, default
  language, time zone and the default formats of dates and numbers
  (GET and PATCH /api/settings/general), and multi-company mode (decision
  P14, PATCH /api/settings/accounts). Everything applies right away. One
  save for the tab: the general values first, then multi-company mode,
  which asks for the password again (step-up) and is refused while an
  account belongs to more than one department or two ranges overlap.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { getAccountSettings, saveAccountSettings } from '#lib/api/accountSettings.ts';
	import { getGeneralSettings, saveGeneralSettings } from '#lib/api/settings.ts';
	import { formatsChoices, timeZones } from '#lib/i18n/format.ts';
	import { i18n, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { withStepUp } from '#lib/people/step-up.svelte.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import ChangesBar from '#lib/ui/settings/ChangesBar.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { PartlySaved, SettingsDraft, saveAndConfirm } from '#lib/ui/settings/draft.svelte.ts';
	import { generalChange, generalValues, type GeneralValues } from './server-values.ts';

	const languageName = (code: string) => {
		const l = i18n.available.find((x) => x.code === code);
		return l ? l.native || l.name : code;
	};
	const draft = new SettingsDraft<GeneralValues>(generalValues(null, false), {
		multi_company: { label: t('settings.multi_company') },
		server_name: { label: t('settings.general.server_name') },
		default_language: { label: t('settings.general.language'), format: (v) => languageName(String(v)) },
		time_zone: { label: t('settings.general.time_zone') },
		default_formats: {
			label: t('settings.general.formats'),
			format: (v) => (v ? String(v) : t('settings.general.formats_language'))
		},
		default_clock: {
			label: t('settings.general.clock'),
			format: (v) =>
				v === '12h' ? t('account.clock_12') : v === '24h' ? t('account.clock_24') : t('account.clock_auto')
		}
	});
	$effect(() => draft.track());

	let loaded = $state(false);
	let error = $state<string | null>(null);

	const languageOptions = $derived(i18n.available.map((l) => ({ value: l.code, label: l.native || l.name })));
	const zoneOptions = $derived(timeZones({ current: draft.values.time_zone, offsets: true }));
	const formatOptions = $derived([
		{ value: '', label: t('settings.general.formats_language') },
		...formatsChoices(session.raw?.formats_locales ?? []).map((c) => ({
			value: c.value,
			label: `${c.label} (${c.example})`
		}))
	]);
	const clockOptions = $derived([
		{ value: '', label: t('account.clock_auto') },
		{ value: '24h', label: t('account.clock_24') },
		{ value: '12h', label: t('account.clock_12') }
	]);

	async function load() {
		try {
			const [g, a] = await Promise.all([getGeneralSettings(), getAccountSettings()]);
			draft.load(generalValues(g, a.multi_company));
			loaded = true;
			error = null;
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('settings.load_failed');
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	async function save() {
		await saveAndConfirm(draft, async (changes) => {
			const fields = changes.map((c) => c.field);
			const general = generalChange(draft.values, fields);
			const saved: string[] = [];
			if (general) {
				await withStepUp(() => saveGeneralSettings(general));
				saved.push(...Object.keys(general));
			}
			if (fields.includes('multi_company')) {
				try {
					await withStepUp(() => saveAccountSettings({ multi_company: draft.values.multi_company }));
				} catch (err) {
					if (saved.length) throw new PartlySaved(err instanceof Error ? err.message : '', saved);
					throw err;
				}
			}
		});
	}
</script>

{#snippet text(field: 'server_name', f: { id: string; describedby: string | undefined })}
	<Input
		id={f.id}
		describedby={f.describedby}
		width="host"
		maxlength={60}
		value={draft.values[field]}
		oninput={(e) => draft.set(field, e.currentTarget.value)}
	/>
{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !loaded}
	<States kind="loading" />
{:else}
	<SettingsBody>
		<SettingsGroup
			id="server-group"
			title={t('settings.general.server_title')}
			description={t('settings.general.server_desc')}
			consequence={t('settings.applies_now')}
		>
			<SettingRow
				id="server-name"
				label={t('settings.general.server_name')}
				help={t('settings.general.server_name_help')}
				keyName="server.name"
				changed={draft.isChanged('server_name')}
			>
				{#snippet control(f)}{@render text('server_name', f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="default-language"
				label={t('settings.general.language')}
				help={t('settings.general.language_help')}
				keyName="NEOPBX_DEFAULT_LANGUAGE"
				changed={draft.isChanged('default_language')}
			>
				{#snippet control(f)}
					<Select
						id={f.id}
						describedby={f.describedby}
						width="medium"
						options={languageOptions}
						value={draft.values.default_language}
						onchange={(e) => draft.set('default_language', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
			<SettingRow
				id="server-time-zone"
				label={t('settings.general.time_zone')}
				help={t('settings.general.time_zone_help')}
				keyName="NEOPBX_TIMEZONE"
				changed={draft.isChanged('time_zone')}
			>
				{#snippet control(f)}
					<Select
						id={f.id}
						describedby={f.describedby}
						width="host"
						options={zoneOptions}
						value={draft.values.time_zone}
						onchange={(e) => draft.set('time_zone', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="formats-group"
			title={t('settings.general.formats_title')}
			description={t('settings.general.formats_desc')}
			consequence={t('settings.applies_now')}
		>
			<SettingRow
				id="default-formats"
				label={t('settings.general.formats')}
				help={t('settings.general.formats_help')}
				keyName="formats.default"
				changed={draft.isChanged('default_formats')}
			>
				{#snippet control(f)}
					<Select
						id={f.id}
						describedby={f.describedby}
						width="host"
						options={formatOptions}
						value={draft.values.default_formats}
						onchange={(e) => draft.set('default_formats', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
			<SettingRow
				id="default-clock"
				label={t('settings.general.clock')}
				keyName="formats.clock"
				changed={draft.isChanged('default_clock')}
			>
				{#snippet control(f)}
					<Select
						id={f.id}
						describedby={f.describedby}
						width="medium"
						options={clockOptions}
						value={draft.values.default_clock}
						onchange={(e) => draft.set('default_clock', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="companies"
			title={t('settings.companies')}
			description={t('settings.companies_desc')}
			consequence={t('settings.applies_now')}
		>
			<SettingRow
				id="multi-company"
				label={t('settings.multi_company')}
				help={t('settings.multi_company_help')}
				keyName="accounts.multi_company"
				checked={draft.values.multi_company}
				changed={draft.isChanged('multi_company')}
				onchange={(on) => draft.set('multi_company', on)}
			>
				<p class="row-note">
					<a href={link('/departments')}>{t('settings.multi_company_departments')}</a>
				</p>
			</SettingRow>
		</SettingsGroup>
		{#snippet bar()}<ChangesBar {draft} onsave={save} />{/snippet}
	</SettingsBody>
	<StepUpHost />
{/if}

<style>
	.row-note {
		margin: 0;
	}
</style>
