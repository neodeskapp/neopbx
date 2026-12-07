<script lang="ts">
	import CallingTab from '#lib/settings/tabs/CallingTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<CallingTab />{:else}<NoAccess />{/if}
