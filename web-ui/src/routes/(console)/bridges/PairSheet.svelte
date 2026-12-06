<!--
  Pair with a code (trunk.edit from a system role): the second step of
  setting a bridge up. The code of the other server's bridge carries its
  address and the login; this server adds the prefix its people dial and
  the numbers calls from there may reach.
-->
<script lang="ts">
	import { pairBridge } from '#lib/api/bridges.ts';
	import { codeLooksRight, exposedOk, prefixOk } from '#lib/bridges/bridges.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import Textarea from '#lib/ui/Textarea.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	let { onclose, onpaired }: { onclose: () => void; onpaired: () => void } = $props();

	const form = createForm({
		initial: { code: '', name: '', prefix: '', exposed: '' },
		validate: (v) => ({
			code: codeLooksRight(v.code) ? undefined : t('bridges.code_invalid'),
			prefix: prefixOk(v.prefix.trim()) ? undefined : t('bridges.prefix_invalid'),
			exposed: exposedOk(v.exposed) ? undefined : t('bridges.exposed_invalid')
		}),
		submit: async (v) => {
			const b = await pairBridge(v.code.trim(), {
				...(v.name.trim() ? { name: v.name.trim() } : {}),
				prefix: v.prefix.trim(),
				exposed: v.exposed.replace(/\s/g, '')
			});
			toast.success(t('bridges.paired', { name: b.name }));
			onpaired();
		}
	});
</script>

<Sheet
	class="pair-sheet"
	title={t('bridges.pair_title')}
	status={form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<p class="note">{t('bridges.pair_intro')}</p>
		<Field label={t('bridges.code_label')} hint={t('bridges.code_hint')} error={form.errors.code} required>
			{#snippet children(f)}<Textarea
					{...f}
					data-autofocus
					rows={4}
					spellcheck={false}
					bind:value={form.values.code}
				/>{/snippet}
		</Field>
		<Field label={t('bridges.name')} hint={t('bridges.pair_name_hint')}>
			{#snippet children(f)}<Input {...f} maxlength={80} bind:value={form.values.name} />{/snippet}
		</Field>
		<Field
			label={t('bridges.prefix')}
			hint={t('bridges.prefix_hint')}
			error={form.errors.prefix}
			width="short"
		>
			{#snippet children(f)}<Input
					{...f}
					inputmode="numeric"
					maxlength={4}
					bind:value={form.values.prefix}
				/>{/snippet}
		</Field>
		<Field label={t('bridges.exposed')} hint={t('bridges.exposed_hint')} error={form.errors.exposed}>
			{#snippet children(f)}<Input {...f} placeholder="100-199" bind:value={form.values.exposed} />{/snippet}
		</Field>
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('bridges.pair')}</Button>
	{/snippet}
</Sheet>

<style>
	.note {
		margin: 0 0 var(--space-4);
		max-width: var(--measure);
		color: var(--text-muted);
	}
</style>
