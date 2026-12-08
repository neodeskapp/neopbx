<script lang="ts">
	import FaxTab from '#lib/settings/tabs/FaxTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<FaxTab />{:else}<NoAccess />{/if}
