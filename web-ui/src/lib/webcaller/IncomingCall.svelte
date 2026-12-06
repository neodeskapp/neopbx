<!--
  A call that rings here: who calls, Answer and Decline. While another
  call is up, Answer puts that one on hold. The region is announced to
  screen readers when it appears (the layout says it once, assertively),
  and Answer takes the focus, so Enter answers.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import type { CallSnapshot } from '#lib/softphone/types.ts';

	let {
		call,
		name,
		othersUp,
		onanswer,
		ondecline
	}: {
		call: CallSnapshot;
		name: string;
		othersUp: boolean;
		onanswer: () => void;
		ondecline: () => void;
	} = $props();

	let answerButton = $state<HTMLElement | null>(null);
	$effect(() => {
		answerButton?.focus({ preventScroll: true });
	});

	const shown = $derived(name || call.remote.name || call.remote.number);
</script>

<section class="incoming" aria-labelledby="incoming-{call.id}">
	<p class="kicker">{t('webcaller.incoming.title')}</p>
	<h2 id="incoming-{call.id}" class="who">{shown}</h2>
	{#if shown !== call.remote.number && call.remote.number}<p class="number mono">{call.remote.number}</p>{/if}
	{#if othersUp}<p class="hint">{t('webcaller.incoming.holds_current')}</p>{/if}
	<div class="actions">
		<Button variant="primary" icon="call" bind:element={answerButton} onclick={onanswer}
			>{t('webcaller.incoming.answer')}</Button
		>
		<Button variant="danger-quiet" icon="call_end" onclick={ondecline}
			>{t('webcaller.incoming.decline')}</Button
		>
	</div>
</section>

<style>
	.incoming {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--space-2);
		padding: var(--space-5) var(--space-4);
		border-block: 1px solid var(--rule);
		text-align: center;
	}
	.kicker,
	.hint {
		color: var(--text-muted);
	}
	.who {
		font-size: var(--text-xl);
		overflow-wrap: anywhere;
	}
	.actions {
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: var(--space-3);
		margin-top: var(--space-3);
	}
</style>
