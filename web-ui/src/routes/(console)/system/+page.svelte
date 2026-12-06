<!--
  System (/system, server.config): the server's own administration, one tab
  at a time (?tab=, Updates without one; lib/system/system.ts):

    Updates         the running version, a newer signed release, install
                    or the command to run, the channel (docs/updates.md)
    Storage         the disks and what each kind of data takes, with its
                    retention and where that is set (docs/system.md)
    Notifications   which events of the event log are mailed, to whom
    Mail texts      the texts of the mails per mail and language, with a
                    preview
    Advanced        every documented setting, its value and where it comes
                    from, read only
    Standby server  the role, the standby's settings, a sync and a
                    takeover (docs/failover.md)
-->
<script lang="ts">
	import type { Component } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import { TABS, TAB_KEY, parseTab, tabHref, type TabId } from '#lib/system/system.ts';
	import Tabs from '#lib/ui/Tabs.svelte';
	import UpdatesTab from './UpdatesTab.svelte';
	import StorageTab from './StorageTab.svelte';
	import AlertsTab from './AlertsTab.svelte';
	import MailTextsTab from './MailTextsTab.svelte';
	import AdvancedTab from './AdvancedTab.svelte';
	import StandbyTab from './StandbyTab.svelte';

	const PARTS: Record<TabId, Component> = {
		updates: UpdatesTab,
		storage: StorageTab,
		alerts: AlertsTab,
		mail: MailTextsTab,
		advanced: AdvancedTab,
		standby: StandbyTab
	};

	const allowed = $derived(can('server.config'));
	const tab = $derived(parseTab(page.url.searchParams.get('tab')));
	const Part = $derived(PARTS[tab]);
	const tabs = $derived(TABS.map((id) => ({ id, label: t(TAB_KEY[id]) })));

	function go(id: string) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(tabHref(parseTab(id))), { reset: false });
	}
</script>

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page system-page">
		<div class="page-head">
			<h1>{t('server.nav.system')}</h1>
			<p class="page-description">{t('system.description')}</p>
		</div>
		<Tabs {tabs} value={tab} label={t('system.tabs_label')} onchange={go} />
		{#key tab}<Part />{/key}
		<StepUpHost />
	</div>
{/if}
