<!--
  One key of the dial pad: the digit in Funnel Display, the letters under
  it, a 72 px ring (64 px with `small`). `pressed` shows the pressed state
  while the same key is typed on the keyboard. The name is the digit, or
  "Star" and "Hash".
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';

	interface Props {
		key: string;
		letters?: string;
		small?: boolean;
		pressed?: boolean;
		disabled?: boolean;
		onpress: (key: string) => void;
	}

	let { key, letters = '', small = false, pressed = false, disabled = false, onpress }: Props = $props();

	/** Star and hash are named; a digit is its own name (the letters are decoration) */
	const label = $derived(key === '*' ? t('caller.key.star') : key === '#' ? t('caller.key.hash') : undefined);
	const symbol = $derived(key === '*' || key === '#');
</script>

<button
	type="button"
	class={['np-key', small && 'small', pressed && 'is-pressed']}
	aria-label={label}
	data-key={key}
	{disabled}
	onclick={() => onpress(key)}
>
	<span class={['digit', symbol && 'symbol']} aria-hidden={symbol ? 'true' : undefined}
		>{key === '*' ? '∗' : key}</span
	>
	{#if !small}<span class="letters" aria-hidden="true">{letters}</span>{/if}
</button>

<style>
	.np-key {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: 1px;
		width: var(--np-key);
		height: var(--np-key);
		padding: 0;
		border: 1px solid var(--np-line-strong);
		border-radius: 50%;
		background: none;
		color: var(--np-ink);
		cursor: pointer;
		-webkit-tap-highlight-color: transparent;
		transition:
			background-color var(--np-motion-press),
			border-color var(--np-motion-press),
			transform var(--np-motion-press) var(--np-ease-out);
	}
	.np-key.small {
		width: var(--np-control);
		height: var(--np-control);
	}
	.digit {
		font: 400 var(--np-size-5) / 1 var(--np-font-display);
		font-variant-numeric: var(--np-numbers);
	}
	.digit.symbol {
		font-size: var(--np-size-4);
		line-height: var(--np-line-1);
	}
	.letters {
		min-height: var(--np-line-1);
		color: var(--np-ink-2);
		font-size: var(--np-size-1);
		font-weight: 500;
		line-height: var(--np-line-1);
		letter-spacing: 0.1em;
	}
	.np-key:active:not(:disabled),
	.np-key.is-pressed {
		border-color: var(--np-ink-3);
		background: var(--np-pressed);
		transform: scale(0.95);
	}
	.np-key:disabled {
		opacity: 0.38;
		cursor: default;
	}
	.np-key:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.np-key:hover:not(:disabled) {
			background: var(--np-hover);
		}
	}
</style>
