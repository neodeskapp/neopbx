<!--
  Settings (/settings, server.config): the server's own settings, one tab
  at a time (?tab=, General without one; lib/settings/tabs.ts). Each tab is
  its own component in lib/settings/tabs/ and loads its data:

    General     server name, default language, time zone, formats,
                multi-company mode
    Appearance  product name, theme, accents, logos, favicon, own themes
    Network     SIP and audio ports, external address, local networks
    Sign-in   sessions, lockout, the mandatory second factor, the network
              allow list

  The frame (SettingsPageFrame) checks the permission, follows #<id> to a
  setting, and asks before a tab with unsaved changes is left. Later parts
  add their tabs here and in tabs.ts.
-->
<script lang="ts">
	import type { Component } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import SettingsPageFrame from '#lib/settings/SettingsPageFrame.svelte';
	import { TABS, TAB_TITLE, parseTab, tabDescKey, tabSearch, type TabId } from '#lib/settings/tabs.ts';
	import Tabs from '#lib/ui/Tabs.svelte';
	import AppearanceTab from '#lib/settings/tabs/AppearanceTab.svelte';
	import GeneralTab from '#lib/settings/tabs/GeneralTab.svelte';
	import NetworkTab from '#lib/settings/tabs/NetworkTab.svelte';
	import SignInTab from '#lib/settings/tabs/SignInTab.svelte';

	const PARTS: Record<TabId, Component> = {
		general: GeneralTab,
		appearance: AppearanceTab,
		network: NetworkTab,
		signin: SignInTab
	};

	const tab = $derived(parseTab(page.url.searchParams.get('tab')));
	const Part = $derived(PARTS[tab]);
	const tabs = $derived(TABS.map((id) => ({ id, label: t(TAB_TITLE[id]) })));

	function go(id: string) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/settings${tabSearch(parseTab(id))}`), { reset: false });
	}
</script>

<SettingsPageFrame id="settings" title={t('server.nav.settings')} description={t(tabDescKey(tab))}>
	<Tabs {tabs} value={tab} label={t('settings.tabs_label')} onchange={go} />
	{#key tab}<Part />{/key}
</SettingsPageFrame>
