<!--
  Chat settings (/chat/settings, chat.edit): the chat's own settings
  (retention, closing idle conversations, the edit window, files and the
  malware check, digests), SMS (the provider, its keys, the webhook address
  and the numbers that take SMS), quick replies and the contacts outside
  the company with their opt-outs. The settings of the whole server need a
  system role; the page shows them read-only otherwise. The tab is in the
  address (?tab=).
-->
<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import Tabs from '#lib/ui/Tabs.svelte';
	import ContactsTab from './ContactsTab.svelte';
	import GeneralTab from './GeneralTab.svelte';
	import QuickRepliesTab from './QuickRepliesTab.svelte';
	import SmsTab from './SmsTab.svelte';

	const TABS = ['general', 'sms', 'quick-replies', 'contacts'] as const;
	type Tab = (typeof TABS)[number];
	const tab = $derived<Tab>(
		(TABS as readonly string[]).includes(page.url.searchParams.get('tab') ?? '')
			? (page.url.searchParams.get('tab') as Tab)
			: 'general'
	);
	const tabs = $derived([
		{ id: 'general', label: t('chat.settings.tab_general') },
		{ id: 'sms', label: t('chat.settings.tab_sms') },
		{ id: 'quick-replies', label: t('chat.settings.tab_quick_replies') },
		{ id: 'contacts', label: t('chat.settings.tab_contacts') }
	]);

	function choose(id: string) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link('/chat/settings') + (id === 'general' ? '' : '?tab=' + id), {
			replace: true,
			reset: false
		});
	}
</script>

{#if !can('chat.edit')}
	<NoAccess />
{:else}
	<div class="page chat-settings-page">
		<div class="page-head">
			<h1>{t('server.nav.chat_settings')}</h1>
			<p class="page-description">{t('chat.settings.description')}</p>
		</div>
		<Tabs {tabs} value={tab} label={t('server.nav.chat_settings')} onchange={choose}>
			{#snippet children(id)}
				{#if id === 'general'}<GeneralTab />{:else if id === 'sms'}<SmsTab
					/>{:else if id === 'quick-replies'}<QuickRepliesTab />{:else}<ContactsTab />{/if}
			{/snippet}
		</Tabs>
	</div>
	<StepUpHost />
{/if}
