<script lang="ts">
	import SsoTab from '#lib/settings/tabs/SsoTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('integration.view')}<SsoTab />{:else}<NoAccess />{/if}
