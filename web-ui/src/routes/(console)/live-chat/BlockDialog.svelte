<!--
  Block a visitor's address: how long, and why. The block goes on the
  attack protection's address list, so the address reaches neither the
  widgets nor the console nor SIP until it ends.
-->
<script lang="ts">
	import { blockVisitor, type Visitor } from '#lib/api/livechat.ts';
	import { formatDateTime } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { BLOCK_HOURS } from '#lib/livechat/widgets.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';

	interface Props {
		visitor: Visitor;
		onclose: () => void;
		ondone: (until: string) => void;
	}

	let { visitor, onclose, ondone }: Props = $props();

	const HOURS_KEY: Record<(typeof BLOCK_HOURS)[number], string> = {
		1: 'live_chat.block_hour',
		24: 'live_chat.block_day',
		168: 'live_chat.block_week',
		720: 'live_chat.block_month'
	};

	let hours = $state('24');
	let reason = $state('');
	let busy = $state(false);
	let error = $state('');

	async function submit(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		error = '';
		try {
			const b = await blockVisitor(visitor.id, { hours: Number(hours), reason: reason.trim() });
			ondone(formatDateTime(b.expires_at));
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('live_chat.action_failed');
		} finally {
			busy = false;
		}
	}
</script>

<Dialog
	class="block-dialog"
	size="small"
	title={t('live_chat.block_title', { address: visitor.address })}
	message={t('live_chat.block_message')}
	{onclose}
>
	<form id="block-form" onsubmit={submit} novalidate>
		<Field label={t('live_chat.block_for')}>
			{#snippet children(f)}<Select
					{...f}
					class="block-hours"
					data-autofocus
					options={BLOCK_HOURS.map((h) => ({ value: String(h), label: t(HOURS_KEY[h]) }))}
					bind:value={hours}
				/>{/snippet}
		</Field>
		<Field
			label={t('live_chat.block_reason')}
			hint={t('live_chat.block_reason_hint')}
			error={error || undefined}
		>
			{#snippet children(f)}<Input
					{...f}
					class="block-reason"
					maxlength={200}
					bind:value={reason}
				/>{/snippet}
		</Field>
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="danger" type="submit" form="block-form" {busy}>{t('live_chat.block_confirm')}</Button>
	{/snippet}
</Dialog>
