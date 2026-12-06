<!--
  One message: who left it, when, how long, its transcript once there is
  one, and the player. Playing a new message marks it heard. Call back
  rings the person's own phone and dials the caller; forward and delete
  are the panel's.
-->
<script lang="ts">
	import { markMessage, messageAudioURL, type Message, type MyBox } from '#lib/api/voicemail.ts';
	import { formatClock } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import Time from '#lib/ui/Time.svelte';
	import { ICONS } from '#lib/util/display.ts';
	import Player from './Player.svelte';
	import { boxLabel, callerText } from './voicemail.ts';

	interface Props {
		message: Message;
		box: MyBox;
		canDelete: boolean;
		onclose: () => void;
		onchanged: () => void;
		onforward: (m: Message) => void;
		ondelete: (m: Message) => void;
		oncall: (m: Message) => void;
	}

	let { message, box, canDelete, onclose, onchanged, onforward, ondelete, oncall }: Props = $props();

	const who = $derived(callerText(message));
	let heard = $state(false);

	async function played() {
		if (message.heard || heard) return;
		heard = true;
		try {
			await markMessage(message.id, true);
			onchanged();
		} catch {
			heard = false;
		}
	}
</script>

{#snippet received()}<Time value={message.received_at} kind="dateTime" />{/snippet}

<Sheet
	class="message-sheet"
	title={who?.name ?? t('voicemail.unknown_caller')}
	subtitle={who?.number || undefined}
	{onclose}
>
	<Player
		class="message-player"
		src={messageAudioURL(message.id)}
		label={t('voicemail.player_label', { caller: who?.name ?? t('voicemail.unknown_caller') })}
		onplay={() => void played()}
	/>
	<Facts
		label={t('voicemail.message_facts')}
		items={[
			{ label: t('voicemail.col_received'), value: received },
			{ label: t('voicemail.col_length'), value: formatClock(Math.round(message.duration_ms / 1000)) },
			{ label: t('voicemail.fact_box'), value: boxLabel(box) },
			{
				label: t('voicemail.fact_transcript'),
				value: message.transcript,
				empty:
					message.transcript_status === 'pending'
						? t('voicemail.transcript_pending')
						: t('voicemail.transcript_none')
			}
		]}
	/>
	{#snippet footer()}
		{#if canDelete}
			<Button
				class="sheet-footer-start msg-delete"
				variant="danger-quiet"
				icon={ICONS.delete}
				onclick={() => ondelete(message)}>{t('voicemail.delete_menu')}</Button
			>
		{/if}
		<Button class="msg-forward" icon={ICONS.send} onclick={() => onforward(message)}
			>{t('voicemail.forward_menu')}</Button
		>
		{#if message.caller_number}
			<Button class="msg-call" variant="primary" icon="reply" onclick={() => oncall(message)}
				>{t('voicemail.call_back')}</Button
			>
		{:else}
			<Button variant="primary" onclick={onclose}>{t('common.close')}</Button>
		{/if}
	{/snippet}
</Sheet>

<style>
	:global(.message-sheet .message-player) {
		margin-block-end: var(--space-4);
	}
</style>
