<script lang="ts">
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import CallsPage from './CallsPage.svelte';
</script>

{#if can('call.view')}<CallsPage area="supervisor" entry="calls" />{:else}<NoAccess />{/if}
