<!--
  /phone/voicemail: the messages of one's own box with the play bar and
  the transcript (lib/caller/VoicemailList).
-->
<script lang="ts">
	import VoicemailList from '#lib/caller/VoicemailList.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
</script>

<h1 class="sr-only" tabindex="-1">{t('caller.tabs.voicemail')}</h1>
<VoicemailList />
