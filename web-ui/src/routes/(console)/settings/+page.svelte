<!--
  Settings (/settings, server.config): the server's own settings, one tab
  at a time (?tab=, General without one; lib/settings/tabs.ts). Each tab is
  its own component in lib/settings/tabs/ and loads its data:

    General         server name, default language, time zone, formats,
                    the console address, multi-company mode
    Appearance      product name, theme, accents, logos, favicon, own themes
    Network         SIP and audio ports, external address, local networks
    Certificates    the certificate of HTTPS and SIP over TLS, its source
                    and host name
    Calling         country, area code, call journal retention, the
                    failsafe's inbound fallback
    Sign-in         sessions, lockout, the mandatory second factor, passkey
                    sign-in, the network allow list
    Single sign-on  OpenID Connect providers (integration.view)
    Directory       LDAP and Active Directory sign-in (integration.view)
    Mail            the mail server, the sender, the security notices, a
                    test mail and the outbox
    Backups         backups, their schedule and targets (backup.view)
    Recordings      stereo, retention, storage, encryption, archive and
                    the dial codes of call recording

  Each tab needs its permission (TAB_NEED); the page shows the tabs the
  person may open.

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
	import {
		SETTINGS_NEEDS,
		TABS,
		TAB_TITLE,
		allowedTab,
		parseTab,
		tabAllowed,
		tabDescKey,
		tabSearch,
		type TabId
	} from '#lib/settings/tabs.ts';
	import { can } from '#lib/state/session.svelte.ts';
	import Tabs from '#lib/ui/Tabs.svelte';
	import AppearanceTab from '#lib/settings/tabs/AppearanceTab.svelte';
	import GeneralTab from '#lib/settings/tabs/GeneralTab.svelte';
	import NetworkTab from '#lib/settings/tabs/NetworkTab.svelte';
	import MediaTab from '#lib/settings/tabs/MediaTab.svelte';
	import MailTab from '#lib/settings/tabs/MailTab.svelte';
	import SignInTab from '#lib/settings/tabs/SignInTab.svelte';
	import SsoTab from '#lib/settings/tabs/SsoTab.svelte';
	import DirectoryTab from '#lib/settings/tabs/DirectoryTab.svelte';
	import CertificatesTab from '#lib/settings/tabs/CertificatesTab.svelte';
	import CallingTab from '#lib/settings/tabs/CallingTab.svelte';
	import BackupsTab from '#lib/settings/tabs/BackupsTab.svelte';
	import FaxTab from '#lib/settings/tabs/FaxTab.svelte';
	import RecordingsTab from '#lib/settings/tabs/RecordingsTab.svelte';
	import SpeechTab from '#lib/settings/tabs/SpeechTab.svelte';

	const PARTS: Record<TabId, Component> = {
		general: GeneralTab,
		appearance: AppearanceTab,
		network: NetworkTab,
		media: MediaTab,
		certificates: CertificatesTab,
		calling: CallingTab,
		signin: SignInTab,
		sso: SsoTab,
		directory: DirectoryTab,
		mail: MailTab,
		fax: FaxTab,
		backups: BackupsTab,
		recordings: RecordingsTab,
		speech: SpeechTab
	};

	const tab = $derived(allowedTab(parseTab(page.url.searchParams.get('tab')), can));
	const Part = $derived(PARTS[tab]);
	const tabs = $derived(
		TABS.filter((id) => tabAllowed(id, can)).map((id) => ({ id, label: t(TAB_TITLE[id]) }))
	);

	function go(id: string) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/settings${tabSearch(parseTab(id))}`), { reset: false });
	}
</script>

<SettingsPageFrame
	id="settings"
	title={t('server.nav.settings')}
	description={t(tabDescKey(tab))}
	allowed={SETTINGS_NEEDS.some((need) => can(need))}
>
	<Tabs {tabs} value={tab} label={t('settings.tabs_label')} onchange={go} />
	{#key tab}<Part />{/key}
</SettingsPageFrame>
