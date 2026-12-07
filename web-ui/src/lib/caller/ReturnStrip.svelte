<!--
  "Back to the call": the strip at the top of the phone's screen while a
  call is up and the person looks at another tab. Tinted, with the lime
  rule on top, the name and the timer.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Glyph from './Glyph.svelte';

	let { name, time, onclick }: { name: string; time: string; onclick: () => void } = $props();
</script>

<button type="button" class="np-return" {onclick}>
	<span class="name">{name}</span><span class="time">{time}</span><span class="label"
		>{t('webcaller.back_to_call')}</span
	><Glyph name="next" />
</button>

<style>
	.np-return {
		display: grid;
		flex: none;
		grid-template-columns: minmax(0, 1fr) auto auto auto;
		align-items: center;
		gap: var(--np-space-2);
		width: 100%;
		min-height: 48px;
		padding: 0 var(--np-space-3) 0 var(--np-space-5);
		border: 0;
		background: var(--np-tint);
		box-shadow:
			inset 0 2px 0 var(--np-lime),
			inset 0 -1px 0 var(--np-line);
		color: var(--np-ink);
		font: inherit;
		font-weight: 500;
		text-align: start;
		cursor: pointer;
	}
	.name {
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.time,
	.label,
	.np-return :global(.np-glyph) {
		color: var(--np-ink-2);
	}
	.time {
		font-variant-numeric: var(--np-numbers);
	}
	.label {
		font-weight: 400;
	}
	.np-return:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: -2px;
	}
</style>
