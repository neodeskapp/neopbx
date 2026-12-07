<!--
  A call that rings here. On the phone (`panel` false) it fills the
  screen: which line was called at the top, the person in the middle with
  a soft pulse, Decline and Answer as 72 px circles at the bottom. On the
  desktop it is a compact panel at the top of the call column, with pills.
  Answer takes the focus, so Enter answers; Escape declines (the layout's
  keyboard map). `othersUp` says that answering holds the current call.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Avatar from './Avatar.svelte';
	import Pill from './Pill.svelte';
	import RoundAction from './RoundAction.svelte';
	import type { RingingView } from './types.ts';

	interface Props {
		call: RingingView;
		panel?: boolean;
		othersUp?: boolean;
		/** Answer takes the focus when it shows, so Enter answers */
		autofocus?: boolean;
		onanswer: () => void;
		ondecline: () => void;
		onvoicemail?: () => void;
		onreply?: (anchor: HTMLElement | null) => void;
	}

	let {
		call,
		panel = false,
		othersUp = false,
		autofocus = true,
		onanswer,
		ondecline,
		onvoicemail,
		onreply
	}: Props = $props();

	let answer = $state<HTMLButtonElement | null>(null);
	onMount(() => {
		if (autofocus) answer?.focus({ preventScroll: true });
	});
</script>

<section
	class={['np-incoming', panel && 'panel']}
	aria-label={t('webcaller.incoming.announce', { name: call.name })}
>
	<p class="line">{call.line}</p>
	<div class="party">
		<Avatar name={call.name} size={panel ? 'm' : 'l'} ring />
		<div class="copy">
			<h2 class="name">{call.name}</h2>
			{#if call.detail}<p class="meta">{call.detail}</p>{/if}
		</div>
	</div>
	{#if othersUp}<p class="note">{t('webcaller.incoming.holds_current')}</p>{/if}
	{#if onvoicemail || onreply}
		<div class="quiet-actions">
			{#if onvoicemail}
				<button type="button" class="quiet-action" onclick={onvoicemail}>
					{t('caller.incoming.send_voicemail')}
				</button>
			{/if}
			{#if onreply}
				<button
					type="button"
					class="quiet-action"
					aria-haspopup="dialog"
					onclick={(e) => onreply(e.currentTarget)}
				>
					{t('caller.incoming.reply')}
				</button>
			{/if}
		</div>
	{/if}
	<div class="actions">
		{#if panel}
			<Pill
				tone="red"
				glyph="end"
				tall
				label={t('webcaller.incoming.decline')}
				keyshortcuts="Escape"
				onclick={ondecline}
			/>
			<Pill
				tone="lime"
				glyph="call"
				tall
				label={t('webcaller.incoming.answer')}
				keyshortcuts="Enter"
				bind:element={answer}
				onclick={onanswer}
			/>
		{:else}
			<RoundAction
				tone="red"
				glyph="end"
				label={t('webcaller.incoming.decline')}
				keyshortcuts="Escape"
				onclick={ondecline}
			/>
			<RoundAction
				tone="lime"
				glyph="call"
				label={t('webcaller.incoming.answer')}
				keyshortcuts="Enter"
				bind:element={answer}
				onclick={onanswer}
			/>
		{/if}
	</div>
</section>

<style>
	.np-incoming {
		display: flex;
		flex-direction: column;
		min-height: 100%;
		padding: 0 var(--np-space-5) var(--np-space-5);
	}
	.line {
		margin: 0;
		padding-top: var(--np-space-6);
		font-size: var(--np-size-3);
		font-weight: 500;
		line-height: var(--np-line-3);
		text-align: center;
	}
	.party {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--np-space-4);
		margin: auto 0;
		text-align: center;
	}
	.name {
		margin: 0;
		font: 500 var(--np-size-5) / var(--np-line-5) var(--np-font-display);
		letter-spacing: -0.02em;
		overflow-wrap: anywhere;
		unicode-bidi: plaintext;
	}
	.meta {
		margin: var(--np-space-2) 0 0;
		color: var(--np-ink-2);
	}
	.note {
		margin: 0 0 var(--np-space-3);
		color: var(--np-ink-2);
		text-align: center;
	}
	.quiet-actions {
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: var(--np-space-1);
		margin-top: var(--np-space-4);
	}
	.quiet-action {
		display: inline-flex;
		align-items: center;
		min-height: var(--np-touch);
		padding: 0 var(--np-space-3);
		border: 0;
		border-radius: var(--np-radius-m);
		background: none;
		color: var(--np-ink-2);
		font-size: var(--np-size-2);
		font-weight: 500;
		line-height: var(--np-line-2);
		cursor: pointer;
	}
	.quiet-action:focus-visible {
		color: var(--np-ink);
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.quiet-action:hover {
			background: var(--np-hover);
			color: var(--np-ink);
		}
	}
	.actions {
		display: grid;
		grid-template-columns: 1fr 1fr;
		justify-items: center;
		margin-top: var(--np-space-5);
	}
	.panel {
		min-height: 0;
		padding: var(--np-space-4) var(--np-space-5) var(--np-space-5);
		border-bottom: 1px solid var(--np-line);
	}
	.panel .line {
		padding-top: 0;
		color: var(--np-ink-2);
		font-size: var(--np-size-2);
		font-weight: 400;
		text-align: start;
	}
	.panel .party {
		flex-direction: row;
		margin: 0;
		padding-top: var(--np-space-3);
		text-align: start;
	}
	.panel .name {
		font-size: var(--np-size-4);
		line-height: var(--np-line-4);
	}
	.panel .meta {
		margin-top: 0;
	}
	.panel .note {
		margin: var(--np-space-3) 0 0;
		text-align: start;
	}
	.panel .quiet-actions {
		justify-content: flex-start;
		margin: var(--np-space-3) calc(var(--np-space-3) * -1) 0;
	}
	.panel .actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--np-space-2);
		margin-top: var(--np-space-3);
	}
	.panel .actions > :global(.np-pill) {
		flex: 1 1 0;
		min-width: max-content;
	}
</style>
