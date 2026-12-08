<!--
  Event log (/logs, log.view): what the server itself did and saw, newest
  first: starts and stops, the link to Asterisk, trunk registrations,
  certificates, failed backups, blocked addresses, scheduled reports that
  were not sent. Filters live in the address. Export CSV is the one
  primary action; Purge (server.config, a step-up) sits apart and asks
  first. The second tab sets how long the logs are kept.
-->
<script lang="ts">
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import Tabs from '#lib/ui/Tabs.svelte';
	import EventsTab from './EventsTab.svelte';
	import RetentionTab from './RetentionTab.svelte';

	const allowed = $derived(can('log.view'));
	const tab = $derived(page.url.searchParams.get('tab') === 'retention' ? 'retention' : 'events');

	function go(id: string) {
		const dest = link(
			id === 'retention' ? '/admin/settings/logs/events?tab=retention' : '/admin/settings/logs/events'
		);
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(dest);
	}

	const tabs = $derived([
		{ id: 'events', label: t('logs.tab_events') },
		{ id: 'retention', label: t('logs.tab_retention') }
	]);
</script>

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide logs-page">
		<div class="page-head">
			<h2 class="settings-pane-title">{t('server.nav.logs')}</h2>
		</div>
		<Tabs {tabs} value={tab} label={t('logs.tabs_label')} onchange={go} />
		{#key tab}
			{#if tab === 'retention'}
				<RetentionTab />
			{:else}
				<EventsTab />
			{/if}
		{/key}
		<StepUpHost />
	</div>
{/if}
