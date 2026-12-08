<!--
  Settings > Recording and speech (/admin/settings/recording): how calls
  are recorded and the recording rules, then transcripts, on one page with
  one Save bar. The settings need server.config, the rules recording.edit
  (panel section recordings); each part shows only to whom it did before.
  Storage, archive and the speech engines sit under their More.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import SettingsSection from '#lib/settings/SettingsSection.svelte';
	import RecordingsTab from '#lib/settings/tabs/RecordingsTab.svelte';
	import SpeechTab from '#lib/settings/tabs/SpeechTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import RecordingRulesPart from './RecordingRulesPart.svelte';

	const config = $derived(can('server.config'));
	const rules = $derived(can('recording.edit'));
</script>

{#if config || rules}
	<SettingsSection
		applies={t('settings.applies_now')}
		covers={[t('settings.recordings.right_away'), t('speech.right_away')]}
	>
		{#if config}<RecordingsTab />{/if}
		{#if rules}<RecordingRulesPart />{/if}
		{#if config}<SpeechTab />{/if}
	</SettingsSection>
{:else}
	<NoAccess />
{/if}
