<script lang="ts">
	import NetworkTab from '#lib/settings/tabs/NetworkTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<NetworkTab />{:else}<NoAccess />{/if}
