<script lang="ts">
	import SignInTab from '#lib/settings/tabs/SignInTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<SignInTab />{:else}<NoAccess />{/if}
