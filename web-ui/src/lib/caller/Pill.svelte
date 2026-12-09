<!--
  A round-ended button in lime (picks up a call) or red (ends or declines
  one): the desktop's incoming panel, the second call's card. 44 px high,
  48 with `tall`.
-->
<script lang="ts">
	import Glyph, { type GlyphName } from './Glyph.svelte';

	interface Props {
		label: string;
		/** lime picks up a call, red ends or declines one, plain is every other action */
		tone: 'lime' | 'red' | 'plain';
		glyph: GlyphName;
		tall?: boolean;
		keyshortcuts?: string;
		element?: HTMLButtonElement | null;
		onclick: () => void;
	}

	let {
		label,
		tone,
		glyph,
		tall = false,
		keyshortcuts,
		element = $bindable(null),
		onclick
	}: Props = $props();
</script>

<button
	bind:this={element}
	type="button"
	class={['np-pill', tone, tall && 'tall']}
	aria-keyshortcuts={keyshortcuts}
	{onclick}
>
	<Glyph name={glyph} /><span>{label}</span>
</button>

<style>
	.np-pill {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--np-space-2);
		min-height: var(--np-touch);
		padding: 0 var(--np-space-4);
		border: 0;
		border-radius: var(--np-radius-round);
		font: inherit;
		font-weight: 600;
		white-space: nowrap;
		cursor: pointer;
		transition:
			transform var(--np-motion-press) var(--np-ease-out),
			background-color var(--np-motion-press);
	}
	.np-pill.tall {
		min-height: 48px;
	}
	.np-pill:active {
		transform: scale(var(--np-press-scale));
	}
	.lime {
		background: var(--np-lime);
		color: var(--np-on-lime);
	}
	.red {
		background: var(--np-red);
		color: var(--np-on-red);
	}
	.plain {
		background: color-mix(in srgb, var(--np-ink) 8%, var(--np-bg));
		color: var(--np-ink);
	}
	.red:active {
		background: var(--np-red-pressed);
	}
	.np-pill:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.lime:hover {
			background: var(--np-lime-hover);
		}
		.plain:hover {
			background: color-mix(in srgb, var(--np-ink) 14%, var(--np-bg));
		}
		.red:hover {
			background: var(--np-red-hover);
		}
	}
</style>
