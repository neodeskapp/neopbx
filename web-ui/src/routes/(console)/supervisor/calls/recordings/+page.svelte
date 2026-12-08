<script lang="ts">
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import RecordingsPage from './RecordingsPage.svelte';
</script>

{#if can('recording.view')}<RecordingsPage area="supervisor" entry="calls" />{:else}<NoAccess />{/if}
