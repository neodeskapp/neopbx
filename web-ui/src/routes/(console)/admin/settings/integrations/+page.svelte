<!--
  Settings > Integrations and API (/admin/settings/integrations): mobile
  push and click to call (server.config), caller lookup, webhooks and the
  Discord bots (integration.view), API tokens (token.create) and the API reference, on
  one page. Each part shows only to whom its old page showed. The lists keep their own place in the address
  (?tokens=all&tokens_page=&webhooks_page=).
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import SettingsSection from '#lib/settings/SettingsSection.svelte';
	import MobilePushSettings from '#lib/settings/tabs/MobilePushSettings.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import ClickToCallPage from '../../../phone/click-to-call/ClickToCallPage.svelte';
	import ApiPart from './ApiPart.svelte';
	import DiscordPart from './DiscordPart.svelte';
	import LookupPart from './LookupPart.svelte';
	import TokensPart from './TokensPart.svelte';
	import WebhooksPart from './WebhooksPart.svelte';

	const config = $derived(can('server.config'));
	const integrations = $derived(can('integration.view'));
	const tokens = $derived(can('token.create'));
</script>

{#if config || integrations || tokens}
	<SettingsSection applies={t('settings.applies_now')}>
		{#if config}
			<MobilePushSettings />
			<ClickToCallPage inSettings />
		{/if}
		{#if integrations}<LookupPart />{/if}
		{#if tokens}<TokensPart />{/if}
		{#if integrations}<WebhooksPart />{/if}
		{#if integrations}<DiscordPart />{/if}
		<ApiPart />
	</SettingsSection>
{:else}
	<NoAccess />
{/if}
