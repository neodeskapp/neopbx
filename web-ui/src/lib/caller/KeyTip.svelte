<!--
  The tooltip of a control on the desktop: its name and its key as key
  caps ("Mute M"). It shows on hover and on keyboard focus of the control
  it sits in (the control needs class "np-has-tip"); the control points at
  it with aria-describedby={id}.
-->
<script lang="ts">
	interface Props {
		id: string;
		label: string;
		keys: string[];
		/** Under the control instead of above it */
		below?: boolean;
	}

	let { id, label, keys, below = false }: Props = $props();
</script>

<span class={['np-tip', below && 'below']} role="tooltip" {id}>
	{label}{#each keys as k (k)}<kbd>{k}</kbd>{/each}
</span>

<style>
	.np-tip {
		position: absolute;
		inset-block-end: calc(100% + 6px);
		inset-inline-start: 50%;
		z-index: 3;
		display: inline-flex;
		align-items: center;
		gap: var(--np-space-2);
		padding: var(--np-space-1) var(--np-space-1) var(--np-space-1) var(--np-space-2);
		border-radius: var(--np-radius-s);
		background: var(--np-ink);
		color: var(--np-inverse);
		font-size: var(--np-size-1);
		font-weight: 500;
		line-height: var(--np-line-1);
		white-space: nowrap;
		opacity: 0;
		pointer-events: none;
		transform: translate(-50%, 2px);
		transition:
			opacity var(--np-motion-press),
			transform var(--np-motion-press) var(--np-ease-out);
	}
	:global([dir='rtl']) .np-tip {
		transform: translate(50%, 2px);
	}
	.np-tip.below {
		inset-block-start: calc(var(--np-control) + 4px);
		inset-block-end: auto;
	}
	kbd {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 20px;
		height: 20px;
		padding: 0 5px;
		border: 1px solid color-mix(in srgb, var(--np-inverse) 40%, transparent);
		border-bottom-width: 2px;
		border-radius: 5px;
		background: transparent;
		color: var(--np-inverse);
		font: 500 var(--np-size-1) / 1 var(--np-font-text);
	}
	:global(.np-has-tip:hover) > .np-tip,
	:global(.np-has-tip:focus-visible) > .np-tip {
		opacity: 1;
		transform: translate(-50%, 0);
	}
	:global([dir='rtl'] .np-has-tip:hover) > .np-tip,
	:global([dir='rtl'] .np-has-tip:focus-visible) > .np-tip {
		transform: translate(50%, 0);
	}
	@media (hover: none) {
		.np-tip {
			display: none;
		}
	}
</style>
