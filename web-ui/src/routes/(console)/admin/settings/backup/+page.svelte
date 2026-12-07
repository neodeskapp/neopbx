<script lang="ts">
	import BackupsTab from '#lib/settings/tabs/BackupsTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('backup.view')}<BackupsTab />{:else}<NoAccess />{/if}
