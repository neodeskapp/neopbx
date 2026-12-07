<!--
  Hang up: red, 56 px high and as wide as the call area, the widest thing
  on the call screen. It is never hidden or moved, also not while a call
  reconnects. `tip` adds the desktop's tooltip with Esc.
-->
<script lang="ts">
	import Glyph from './Glyph.svelte';
	import KeyTip from './KeyTip.svelte';

	interface Props {
		label: string;
		tip?: { id: string; label: string; key: string } | null;
		onclick: () => void;
	}

	let { label, tip = null, onclick }: Props = $props();
</script>

<button
	type="button"
	class={['np-hangup', tip && 'np-has-tip']}
	aria-label={label}
	aria-describedby={tip?.id}
	aria-keyshortcuts={tip ? 'Escape' : undefined}
	{onclick}
>
	<Glyph name="end" /><span>{label}</span>
	{#if tip}<KeyTip id={tip.id} label={tip.label} keys={[tip.key]} />{/if}
</button>

<style>
	.np-hangup {
		position: relative;
		display: flex;
		flex: none;
		align-items: center;
		justify-content: center;
		gap: var(--np-space-2);
		width: 100%;
		height: var(--np-call-button);
		padding: 0 var(--np-space-4);
		border: 0;
		border-radius: var(--np-radius-round);
		background: var(--np-red);
		color: var(--np-on-red);
		font: inherit;
		font-size: var(--np-size-3);
		font-weight: 600;
		line-height: var(--np-line-3);
		cursor: pointer;
		transition:
			background-color var(--np-motion-press),
			transform var(--np-motion-press) var(--np-ease-out);
	}
	.np-hangup:active {
		background: var(--np-red-pressed);
		transform: scale(var(--np-press-scale));
	}
	.np-hangup:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.np-hangup:hover {
			background: var(--np-red-hover);
		}
	}
</style>
