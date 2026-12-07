<script lang="ts">
	import CertificatesTab from '#lib/settings/tabs/CertificatesTab.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
</script>

{#if can('server.config')}<CertificatesTab />{:else}<NoAccess />{/if}
