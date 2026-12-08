<script lang="ts">
	import MailTab from '#lib/settings/tabs/MailTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<MailTab />{:else}<NoAccess />{/if}
