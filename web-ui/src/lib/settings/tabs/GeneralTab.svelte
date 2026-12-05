<!--
  Settings › General (server.config): how the server is organised. For
  now one setting, multi-company mode (decision P14): off, the server is
  one company and its departments share a directory; on, each department
  is a company with its own number range, and an account belongs to one
  department only. The server refuses the switch while an account belongs
  to more than one department or two ranges overlap, and says which.
  Saving asks for the password again (step-up).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { getAccountSettings, saveAccountSettings } from '#lib/api/accountSettings.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { withStepUp } from '#lib/people/step-up.svelte.ts';
	import States from '#lib/ui/States.svelte';
	import ChangesBar from '#lib/ui/settings/ChangesBar.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { SettingsDraft, saveAndConfirm } from '#lib/ui/settings/draft.svelte.ts';

	const draft = new SettingsDraft(
		{ multi_company: false },
		{ multi_company: { label: t('settings.multi_company') } }
	);
	$effect(() => draft.track());

	let loaded = $state(false);
	let error = $state<string | null>(null);

	async function load() {
		try {
			const s = await getAccountSettings();
			draft.load({ multi_company: s.multi_company });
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
		await saveAndConfirm(draft, async () => {
			const s = await withStepUp(() => saveAccountSettings({ multi_company: draft.values.multi_company }));
			draft.load({ multi_company: s.multi_company });
		});
	}
</script>

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !loaded}
	<States kind="loading" />
{:else}
	<SettingsBody>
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
