<!--
  The quiet filter of a list ("All, Missed, Incoming, Outgoing"): toggle
  buttons in a group, words only, the chosen one in ink and underlined.
-->
<script lang="ts" generics="T extends string">
	interface Props {
		label: string;
		options: { value: T; label: string }[];
		value: T;
		onchange: (value: T) => void;
	}

	let { label, options, value, onchange }: Props = $props();
</script>

<div class="np-chips" role="group" aria-label={label}>
	{#each options as o (o.value)}
		<button type="button" class="chip" aria-pressed={o.value === value} onclick={() => onchange(o.value)}
			>{o.label}</button
		>
	{/each}
</div>

<style>
	.np-chips {
		display: flex;
		flex-wrap: wrap;
		gap: var(--np-space-1);
		padding: var(--np-space-3) 0 var(--np-space-1);
	}
	.chip {
		position: relative;
		min-height: 36px;
		padding: 0 var(--np-space-3);
		border: 0;
		border-radius: var(--np-radius-round);
		background: none;
		color: var(--np-ink-2);
		font: inherit;
		font-weight: 500;
		cursor: pointer;
	}
	/* The touch target reaches 44 px */
	.chip::after {
		position: absolute;
		inset: -4px 0;
		content: '';
	}
	/* The chosen one in ink and underlined, as the tabs: no outlined pill */
	.chip[aria-pressed='true'] {
		color: var(--np-ink);
		font-weight: 600;
		text-decoration: underline;
		text-decoration-thickness: 2px;
		text-underline-offset: 8px;
	}
	.chip:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.chip:hover {
			background: var(--np-hover);
		}
	}
</style>
