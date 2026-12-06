<!--
  Security (/security, server.config): the attack protection, one tab at a
  time (?tab=, Addresses without one; lib/security/security.ts):

    Addresses        the state of the protection, blocked and allowed
                     addresses, networks and ranges, and a check of one
                     address
    Automatic blocks the thresholds for failed SIP requests and sign-ins,
                     known addresses, the mails to the admins
    Feeds            lists of addresses to block fetched from an address
    Events           what the protection saw and did
    Passwords        the password rules and the accounts that break them
    Call limits      the limits of outside calls against toll fraud

  The frame (SettingsPageFrame) checks the permission, follows #<id> to a
  setting (a setting's id also picks its tab) and asks before a tab with
  unsaved changes is left. docs/security.md describes the protection.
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
	import SettingsPageFrame from '#lib/settings/SettingsPageFrame.svelte';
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

<SettingsPageFrame
	id="security"
	title={t('server.nav.security')}
	description={t('security.description')}
	allowed={can('server.config')}
>
	<Tabs {tabs} value={tab} label={t('security.tabs_label')} onchange={go} />
	{#key tab}<Part />{/key}
</SettingsPageFrame>
