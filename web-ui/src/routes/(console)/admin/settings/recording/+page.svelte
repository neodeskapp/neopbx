<script lang="ts">
	import RecordingsTab from '#lib/settings/tabs/RecordingsTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<RecordingsTab />{:else}<NoAccess />{/if}
