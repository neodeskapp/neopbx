<script lang="ts">
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import ClickToCallPage from '../../../../phone/click-to-call/ClickToCallPage.svelte';
</script>

{#if can('server.config')}<ClickToCallPage inSettings />{:else}<NoAccess />{/if}
