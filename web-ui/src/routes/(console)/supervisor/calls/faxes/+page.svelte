<script lang="ts">
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import FaxPage from './FaxPage.svelte';
</script>

{#if can('fax.view')}<FaxPage
		area="supervisor"
		entry="calls"
		tabTitleKey="server.nav.faxes"
	/>{:else}<NoAccess />{/if}
