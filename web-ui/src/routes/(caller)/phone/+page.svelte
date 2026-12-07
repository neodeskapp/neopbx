<!--
  /phone, the caller's start: the dial pad on the phone; where the dial pad
  has its own column, the recent calls. /phone?dial=<number> puts a number
  on the dial pad, /phone?answer=<call id> takes a call a push notification
  announced (the layout does both).
-->
<script lang="ts">
	import DialPad from '#lib/caller/DialPad.svelte';
	import RecentList from '#lib/caller/RecentList.svelte';
	import { viewport } from '#lib/caller/viewport.svelte.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
</script>

{#if viewport.layout === 'phone'}
	<h1 class="sr-only" tabindex="-1">{t('caller.tabs.dial')}</h1>
	<DialPad />
{:else}
	<h1 class="sr-only" tabindex="-1">{t('caller.tabs.recent')}</h1>
	<RecentList />
{/if}
