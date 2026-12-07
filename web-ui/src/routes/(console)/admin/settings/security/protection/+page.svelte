<!--
  Attack protection (/admin/settings/security/protection, server.config):
  addresses, automatic blocks, feeds, events, password rules and call limits.
  Hosted inside /admin/settings/+layout.svelte which handles #<id> reveal and
  unsaved-changes confirmation.
-->
<script lang="ts">
	import type { Component } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import AddressesTab from '#lib/security/AddressesTab.svelte';
	import EventsTab from '#lib/security/EventsTab.svelte';
	import FeedsTab from '#lib/security/FeedsTab.svelte';
	import LimitsTab from '#lib/security/LimitsTab.svelte';
	import PasswordsTab from '#lib/security/PasswordsTab.svelte';
	import ProtectionTab from '#lib/security/ProtectionTab.svelte';
	import {
		SECURITY_TABS,
		TAB_TITLE,
		parseSecurityTab,
		securityHref,
		type SecurityTab
	} from '#lib/security/security.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import Tabs from '#lib/ui/Tabs.svelte';

	const PARTS: Record<SecurityTab, Component> = {
		addresses: AddressesTab,
		protection: ProtectionTab,
		feeds: FeedsTab,
		events: EventsTab,
		passwords: PasswordsTab,
		limits: LimitsTab
	};

	const tab = $derived(parseSecurityTab(page.url.searchParams.get('tab'), page.url.hash));
	const Part = $derived(PARTS[tab]);
	const tabs = $derived(SECURITY_TABS.map((id) => ({ id, label: t(TAB_TITLE[id]) })));

	function go(id: string) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(securityHref(parseSecurityTab(id))), { reset: false });
	}
</script>

{#if !can('server.config')}
	<NoAccess />
{:else}
	<div class="page security-page" data-page="security">
		<div class="page-head">
			<h2 class="settings-pane-title">{t('settings.attack_protection')}</h2>
		</div>
		<Tabs {tabs} value={tab} label={t('security.tabs_label')} onchange={go} />
		{#key tab}<Part />{/key}
	</div>
{/if}
