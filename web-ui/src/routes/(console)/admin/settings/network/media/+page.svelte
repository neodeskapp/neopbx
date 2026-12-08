<script lang="ts">
	import MediaTab from '#lib/settings/tabs/MediaTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<MediaTab />{:else}<NoAccess />{/if}
