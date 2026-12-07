<!--
  A search field of the caller: a hairline box with a magnifier, 44 px.
-->
<script lang="ts">
	import Glyph from './Glyph.svelte';

	interface Props {
		value: string;
		label: string;
		placeholder?: string;
		element?: HTMLInputElement | null;
		oninput?: (value: string) => void;
	}

	let {
		value = $bindable(''),
		label,
		placeholder = '',
		element = $bindable(null),
		oninput
	}: Props = $props();
</script>

<label class="np-field">
	<Glyph name="search" size={20} />
	<input
		bind:this={element}
		type="search"
		bind:value
		aria-label={label}
		{placeholder}
		autocomplete="off"
		spellcheck="false"
		oninput={() => oninput?.(value)}
	/>
</label>

<style>
	.np-field {
		display: flex;
		flex: 1;
		align-items: center;
		gap: var(--np-space-2);
		min-width: 0;
		min-height: var(--np-touch);
		padding: 0 var(--np-space-3);
		border: 1px solid var(--np-line-strong);
		border-radius: var(--np-radius-m);
		background: var(--np-bg);
		color: var(--np-ink-2);
	}
	.np-field:focus-within {
		outline: 2px solid var(--np-focus);
		outline-offset: 1px;
	}
	input {
		flex: 1;
		min-width: 0;
		min-height: 40px;
		border: 0;
		background: none;
		color: var(--np-ink);
		font: inherit;
		outline: none;
	}
	input::placeholder {
		color: var(--np-ink-2);
		opacity: 1;
	}
	input::-webkit-search-cancel-button {
		display: none;
	}
	@media (pointer: coarse) {
		input {
			font-size: var(--np-size-3);
		}
	}
</style>
