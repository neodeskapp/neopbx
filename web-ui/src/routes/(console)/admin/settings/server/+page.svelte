<!--
  Settings > Server (/admin/settings/server, server.config): the general
  settings (name, language, time zone, console address), the appearance
  and the calling defaults on one page with one Save bar; formats,
  multi-company mode, pictures, themes and the rarer calling settings sit
  under their More.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import SettingsSection from '#lib/settings/SettingsSection.svelte';
	import AppearanceTab from '#lib/settings/tabs/AppearanceTab.svelte';
	import CallingTab from '#lib/settings/tabs/CallingTab.svelte';
	import GeneralTab from '#lib/settings/tabs/GeneralTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}
	<SettingsSection applies={t('settings.applies_now')} covers={[t('settings.calling.applies_now')]}>
		<GeneralTab />
		<AppearanceTab />
		<CallingTab />
	</SettingsSection>
{:else}
	<NoAccess />
{/if}
