<!--
  A setting row with a select: the label at the start, the select at the
  end (speaker, microphone, ring tone). The first choice of a device list
  is the system's default.
-->
<script lang="ts">
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Glyph from './Glyph.svelte';

	interface Props {
		label: string;
		value: string;
		/** A device list: the system's default comes first */
		devices?: readonly { id: string; label: string }[];
		/** The key for a device without a name ("Speaker {n}") */
		unnamed?: string;
		/** Plain choices instead of devices */
		options?: readonly { value: string; label: string }[];
		onchange: (value: string) => void;
	}

	let { label, value, devices, unnamed = '', options, onchange }: Props = $props();
	const uid = `np-select-${Math.random().toString(36).slice(2, 8)}`;

	const choices = $derived(
		options ?? [
			{ value: '', label: t('webcaller.settings.default_device') },
			...(devices ?? []).map((d, i) => ({
				value: d.id,
				label: d.label || t(unnamed, { n: formatNumber(i + 1) })
			}))
		]
	);
</script>

<div class="np-setting">
	<label for={uid}>{label}</label>
	<span class="select">
		<select id={uid} {value} onchange={(e) => onchange((e.currentTarget as HTMLSelectElement).value)}>
			{#each choices as c (c.value)}<option value={c.value}>{c.label}</option>{/each}
		</select>
		<Glyph name="down" size={18} />
	</span>
</div>

<style>
	.np-setting {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--np-space-3);
		min-height: 56px;
		border-bottom: 1px solid var(--np-line);
	}
	.select {
		position: relative;
		display: inline-flex;
		align-items: center;
		min-width: 0;
	}
	select {
		max-width: 210px;
		min-height: var(--np-touch);
		padding: 0 36px 0 var(--np-space-3);
		border: 1px solid var(--np-line-strong);
		border-radius: var(--np-radius-s);
		background: var(--np-bg);
		color: var(--np-ink);
		font: inherit;
		appearance: none;
	}
	:global([dir='rtl']) select {
		padding: 0 var(--np-space-3) 0 36px;
	}
	select:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 1px;
	}
	.select > :global(.np-glyph) {
		position: absolute;
		inset-inline-end: 8px;
		color: var(--np-ink-2);
		pointer-events: none;
	}
</style>
