<script lang="ts">
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import TranscriptsPage from './TranscriptsPage.svelte';
</script>

{#if can('recording.view') || can('voicemail.view')}<TranscriptsPage
		area="supervisor"
		entry="calls"
	/>{:else}<NoAccess />{/if}
