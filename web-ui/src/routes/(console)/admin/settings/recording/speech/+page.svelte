<script lang="ts">
	import SpeechTab from '#lib/settings/tabs/SpeechTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<SpeechTab />{:else}<NoAccess />{/if}
