<!--
  A website visitor for an agent: the facts, End chat (the widget tells the
  visitor) and, with chat.edit, Block address… which blocks the address from
  this department's live chat widgets for some hours.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { endVisitor, type Visitor } from '#lib/api/livechat.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import VisitorFacts from '#lib/livechat/VisitorFacts.svelte';
	import Button from '#lib/ui/Button.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import BlockDialog from './BlockDialog.svelte';

	interface Props {
		visitor: Visitor;
		canBlock: boolean;
		onclose: () => void;
		onchanged: () => void;
	}

	let { visitor, canBlock, onclose, onchanged }: Props = $props();

	let current = $state<Visitor>(untrack(() => visitor));
	let busy = $state(false);
	let status = $state('');
	let blocking = $state(false);

	async function end() {
		busy = true;
		try {
			current = await endVisitor(current.id);
			status = t('live_chat.ended_done');
			onchanged();
		} catch (err) {
			status = err instanceof Error && err.message ? err.message : t('live_chat.action_failed');
		} finally {
			busy = false;
		}
	}
</script>

<Sheet
	class="visitor-sheet"
	title={current.name || t('live_chat.visitor_unnamed')}
	subtitle={current.widget_name}
	{status}
	{onclose}
>
	<VisitorFacts visitor={current} />
	{#snippet footer()}
		{#if canBlock}
			<Button
				class="sheet-footer-start block-visitor"
				variant="danger-quiet"
				onclick={() => (blocking = true)}>{t('live_chat.block')}</Button
			>
		{/if}
		<Button onclick={onclose}>{t('common.close')}</Button>
		{#if !current.ended_at && !current.offline}
			<Button class="end-visitor" variant="primary" {busy} onclick={() => void end()}
				>{t('live_chat.end_chat')}</Button
			>
		{/if}
	{/snippet}
</Sheet>

{#if blocking}
	<BlockDialog
		visitor={current}
		onclose={() => (blocking = false)}
		ondone={(until, address) => {
			blocking = false;
			toast.success(t('live_chat.blocked_done', { address: address || current.address, until }));
			onchanged();
			onclose();
		}}
	/>
{/if}
