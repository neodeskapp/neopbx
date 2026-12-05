<!--
  The dial pad: twelve keys with their letters. Each press calls onkey
  with the key; holding 0 for half a second, or a right click on it, gives
  "+". Keys are buttons of at least 56 px, reached with Tab and pressed
  with Enter or Space; the number field next to it takes typing.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { KEYPAD } from './dial.ts';

	let {
		onkey,
		label,
		compact = false
	}: { onkey: (key: string) => void; label: string; compact?: boolean } = $props();

	let holdTimer: ReturnType<typeof setTimeout> | null = null;
	let held = false;

	function down(key: string) {
		held = false;
		if (key !== '0') return;
		holdTimer = setTimeout(() => {
			held = true;
			onkey('+');
		}, 500);
	}

	function up() {
		if (holdTimer) clearTimeout(holdTimer);
		holdTimer = null;
	}

	function press(key: string) {
		if (held) {
			held = false;
			return;
		}
		onkey(key);
	}
</script>

<div class={['pad', compact && 'is-compact']} role="group" aria-label={label}>
	{#each KEYPAD as k (k.key)}
		<button
			type="button"
			class="key"
			aria-label={k.key === '0' ? t('webcaller.key_zero') : undefined}
			onpointerdown={() => down(k.key)}
			onpointerup={up}
			onpointerleave={up}
			oncontextmenu={(e) => {
				if (k.key !== '0') return;
				e.preventDefault();
				onkey('+');
			}}
			onclick={() => press(k.key)}
		>
			<span class="digit">{k.key}</span>
			<span class="letters" aria-hidden="true">{k.letters}</span>
		</button>
	{/each}
</div>

<style>
	.pad {
		display: grid;
		grid-template-columns: repeat(3, minmax(56px, 1fr));
		gap: var(--space-2);
		max-width: 320px;
		width: 100%;
		margin-inline: auto;
	}
	.key {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		min-height: 64px;
		padding: var(--space-1);
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--bg);
		color: var(--text);
		font: inherit;
		cursor: pointer;
		touch-action: manipulation;
		user-select: none;
	}
	.is-compact .key {
		min-height: 56px;
	}
	.key:hover {
		background: var(--hover);
	}
	.key:focus-visible {
		outline: var(--focus-ring);
		outline-offset: var(--focus-offset);
	}
	.digit {
		font-size: var(--text-xl);
		line-height: 1.1;
	}
	.letters {
		min-height: 1em;
		font-size: var(--text-xs);
		color: var(--text-muted);
	}
</style>
