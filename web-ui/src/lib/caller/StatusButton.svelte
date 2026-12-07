<!--
  One's own status as a quiet button (mark, word, chevron) that opens the
  status sheet: on the dial pad on the phone, in the top bar on the
  desktop. Only when the server has statuses.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import Glyph from './Glyph.svelte';
	import { statusMark } from './people.ts';
	import PresenceMark from './PresenceMark.svelte';
	import { myStatus } from './status.svelte.ts';
	import { ui } from './ui.svelte.ts';

	const s = $derived(myStatus.current);
</script>

{#if caller.profile?.features.status && s}
	{@const word = myStatus.word(s.status)}
	<button
		type="button"
		class="np-status-button"
		aria-haspopup="dialog"
		aria-label={t('caller.status.button', { status: word })}
		onclick={(e) => ui.openSheet('status', e.currentTarget)}
	>
		<PresenceMark mark={statusMark(s.status)} /><span>{word}</span><Glyph name="down" size={18} />
	</button>
{/if}

<style>
	.np-status-button {
		display: inline-flex;
		align-items: center;
		gap: var(--np-space-2);
		min-width: 0;
		min-height: var(--np-touch);
		padding: 0 var(--np-space-2);
		border: 0;
		border-radius: var(--np-radius-m);
		background: none;
		color: var(--np-ink);
		font: inherit;
		font-weight: 500;
		white-space: nowrap;
		cursor: pointer;
	}
	.np-status-button > :global(.np-glyph) {
		color: var(--np-ink-2);
	}
	.np-status-button:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.np-status-button:hover {
			background: var(--np-hover);
		}
	}
</style>
