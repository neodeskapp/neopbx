<!--
  The phone system the caller is on, by its name, as a quiet button that
  opens the phone system sheet.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import Glyph from './Glyph.svelte';
	import { ui } from './ui.svelte.ts';
</script>

<button
	type="button"
	class="np-system-button"
	aria-haspopup="dialog"
	aria-label={t('caller.system.button', { name: session.appName })}
	onclick={(e) => ui.openSheet('system', e.currentTarget)}
>
	<span class="name">{session.appName}</span><Glyph name="down" size={18} />
</button>

<style>
	.np-system-button {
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
	.name {
		overflow: hidden;
		max-width: 190px;
		text-overflow: ellipsis;
	}
	.np-system-button > :global(.np-glyph) {
		color: var(--np-ink-2);
	}
	.np-system-button:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.np-system-button:hover {
			background: var(--np-hover);
		}
	}
</style>
