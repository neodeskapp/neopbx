<!--
  The twelve keys in a 3 by 4 grid, and on the dial pad a small plus key
  and the delete key on the row under them, each under a key column.
  `pressed` names the key typed on the keyboard just now. `dense` is the
  desktop's tighter grid; `small` the 64 px keys of the keypad sheet.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { KEYPAD } from '#lib/webcaller/dial.ts';
	import Glyph from './Glyph.svelte';
	import Key from './Key.svelte';

	interface Props {
		label: string;
		onkey: (key: string) => void;
		pressed?: string | null;
		/** Show the plus and delete keys (the dial pad, not the keypad of a call) */
		edit?: { plus: boolean; erase: boolean; onplus: () => void; onerase: () => void } | null;
		dense?: boolean;
		small?: boolean;
		disabled?: boolean;
	}

	let {
		label,
		onkey,
		pressed = null,
		edit = null,
		dense = false,
		small = false,
		disabled = false
	}: Props = $props();
</script>

<div class={['np-keypad', dense && 'dense', small && 'small']} role="group" aria-label={label}>
	{#each KEYPAD as k (k.key)}
		<Key key={k.key} letters={k.letters} {small} pressed={pressed === k.key} {disabled} onpress={onkey} />
	{/each}
	{#if edit}
		<button
			type="button"
			class="small-key plus"
			aria-label={t('caller.dial.plus')}
			disabled={!edit.plus || disabled}
			onclick={edit.onplus}><Glyph name="plus" /></button
		>
		<button
			type="button"
			class="small-key erase"
			aria-label={t('caller.dial.erase')}
			aria-keyshortcuts="Backspace"
			disabled={!edit.erase}
			onclick={edit.onerase}><Glyph name="erase" /></button
		>
	{/if}
</div>

<style>
	/* A dial pad keeps its order in right-to-left languages, as on every phone */
	.np-keypad {
		direction: ltr;
		display: grid;
		flex: none;
		grid-template-columns: repeat(3, var(--np-key));
		justify-content: center;
		gap: 12px 32px;
	}
	.np-keypad.dense {
		gap: 8px 18px;
	}
	.np-keypad.small {
		grid-template-columns: repeat(3, var(--np-control));
		gap: var(--np-space-2) var(--np-space-6);
	}
	.small-key {
		display: grid;
		place-items: center;
		justify-self: center;
		width: var(--np-touch);
		height: var(--np-touch);
		padding: 0;
		border: 0;
		border-radius: 50%;
		background: none;
		color: var(--np-ink-2);
		cursor: pointer;
	}
	.plus {
		grid-column: 1;
	}
	.erase {
		grid-column: 3;
	}
	.small-key:disabled {
		opacity: 0.3;
		cursor: default;
	}
	.small-key:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.small-key:hover:not(:disabled) {
			background: var(--np-hover);
		}
	}
</style>
