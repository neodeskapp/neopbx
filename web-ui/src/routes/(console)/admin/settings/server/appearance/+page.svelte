<script lang="ts">
	import AppearanceTab from '#lib/settings/tabs/AppearanceTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<AppearanceTab />{:else}<NoAccess />{/if}
