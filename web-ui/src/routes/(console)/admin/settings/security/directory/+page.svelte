<script lang="ts">
	import DirectoryTab from '#lib/settings/tabs/DirectoryTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('integration.view')}<DirectoryTab />{:else}<NoAccess />{/if}
