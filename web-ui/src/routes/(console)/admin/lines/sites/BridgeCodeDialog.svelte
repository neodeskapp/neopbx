<!--
  A bridge's pairing code, once after the bridge was made, after a new
  password and on request. It carries the address and the login, so the
  dialog says to hand it only to the other server's admin.
-->
<script lang="ts">
	import type { BridgeWithCode } from '#lib/api/bridges.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import ValueField from '#lib/ui/ValueField.svelte';

	let { bridge, onclose }: { bridge: BridgeWithCode; onclose: () => void } = $props();
</script>

<Dialog class="bridge-code-dialog" title={t('bridges.code_title', { name: bridge.name })} {onclose}>
	<div class="code">
		{#if bridge.pairing_code}
			<Notice tone="warning" role="status" message={t('bridges.code_secret')} />
			<ValueField value={bridge.pairing_code} label={t('bridges.code_label')} />
			<p class="note">{t('bridges.code_use')}</p>
		{:else}
			<Notice tone="info" message={t('bridges.code_waits')} />
		{/if}
	</div>
	{#snippet footer()}
		<Button variant="primary" onclick={onclose}>{t('bridges.done')}</Button>
	{/snippet}
</Dialog>

<style>
	.code {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.note {
		margin: 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
