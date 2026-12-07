<script lang="ts">
	import GeneralTab from '#lib/settings/tabs/GeneralTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<GeneralTab />{:else}<NoAccess />{/if}
