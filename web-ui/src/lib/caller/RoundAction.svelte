<!--
  Answer and Decline on the phone's incoming call: a 72 px circle, lime or
  red, with its word under it.
-->
<script lang="ts">
	import Glyph, { type GlyphName } from './Glyph.svelte';

	interface Props {
		label: string;
		tone: 'lime' | 'red';
		glyph: GlyphName;
		keyshortcuts?: string;
		element?: HTMLButtonElement | null;
		onclick: () => void;
	}

	let { label, tone, glyph, keyshortcuts, element = $bindable(null), onclick }: Props = $props();
</script>

<button bind:this={element} type="button" class="np-round" aria-keyshortcuts={keyshortcuts} {onclick}>
	<span class={['face', tone]}><Glyph name={glyph} size={28} /></span><span>{label}</span>
</button>

<style>
	.np-round {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--np-space-2);
		padding: 0;
		border: 0;
		background: none;
		color: var(--np-ink);
		font: inherit;
		font-weight: 500;
		cursor: pointer;
	}
	.np-round:focus-visible {
		outline: none;
	}
	.np-round:focus-visible .face {
		outline: 2px solid var(--np-focus);
		outline-offset: 3px;
	}
	.face {
		display: grid;
		place-items: center;
		width: var(--np-answer);
		height: var(--np-answer);
		border-radius: 50%;
		transition: transform var(--np-motion-press) var(--np-ease-out);
	}
	.np-round:active .face {
		transform: scale(var(--np-press-scale));
	}
	.face.lime {
		background: var(--np-lime);
		color: var(--np-on-lime);
	}
	.face.red {
		background: var(--np-red);
		color: var(--np-on-red);
	}
	@media (hover: hover) {
		.np-round:hover .face.lime {
			background: var(--np-lime-hover);
		}
		.np-round:hover .face.red {
			background: var(--np-red-hover);
		}
	}
</style>
