<script lang="ts">
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import FaxPage from '../../../supervisor/calls/faxes/FaxPage.svelte';
</script>

{#if can('fax.edit')}
	<FaxPage area="admin" entry="incoming-calls" tabTitleKey="server.nav.fax_numbers" defaultTab="boxes" />
{:else}
	<NoAccess />
{/if}
