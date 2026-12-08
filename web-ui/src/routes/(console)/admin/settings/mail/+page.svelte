<!--
  Settings > Mail and fax (/admin/settings/mail, server.config): the mail
  server, the sender and a test mail, then sending and receiving faxes, on
  one page with one Save bar. Notices, the outbox and the fax mails and
  keeping sit under their More.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import SettingsSection from '#lib/settings/SettingsSection.svelte';
	import FaxTab from '#lib/settings/tabs/FaxTab.svelte';
	import MailTab from '#lib/settings/tabs/MailTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}
	<SettingsSection applies={t('settings.applies_now')}>
		<MailTab />
		<FaxTab />
	</SettingsSection>
{:else}
	<NoAccess />
{/if}
