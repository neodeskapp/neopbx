<!--
  The Fax tab: loads the faxes and draws the concept chosen for the page.
  Kit builds take ?fax=a|b|c; everything else draws concept a.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import FaxByNumber from './FaxByNumber.svelte';
	import FaxLikeVoicemail from './FaxLikeVoicemail.svelte';
	import FaxPagesFirst from './FaxPagesFirst.svelte';
	import { callerFax } from './fax.svelte.ts';
	import ListState from './ListState.svelte';
	import StateScreen from './StateScreen.svelte';

	onMount(() => void callerFax.load());
</script>

{#if callerFax.state === 'none'}
	<StateScreen glyph="fax" title={t('caller.fax.no_box_title')} text={t('caller.fax.no_box_text')} />
{:else if callerFax.state === 'loading'}
	<div class="pad"><ListState state="loading" /></div>
{:else if callerFax.state === 'error'}
	<div class="pad">
		<ListState state="error" message={callerFax.error} onretry={() => void callerFax.load()} />
	</div>
{:else if callerFax.concept === 'b'}
	<FaxByNumber />
{:else if callerFax.concept === 'c'}
	<FaxPagesFirst />
{:else}
	<FaxLikeVoicemail />
{/if}

<style>
	.pad {
		padding: 0 var(--np-space-4);
	}
</style>
