<!--
  The one component for view filters:
  status filters above a list, list/grid switches, date presets. A group
  with an aria-label; each option is a text button with aria-pressed. The
  selected one is filled and has the full text colour; none has a frame. Counts belong in the label text
  ("Online (3)"), passed by the caller. Page tabs are Tabs, not this.
  Keyboard: Tab reaches each button, Space or Enter picks it.
-->
<script module lang="ts">
	export interface Segment<T extends string | number = string> {
		value: T;
		label: string;
		disabled?: boolean;
	}
</script>

<script lang="ts" generics="V extends string | number">
	interface Props {
		label: string;
		options: Segment<V>[];
		value?: V | undefined;
		class?: string;
		onchange?: (value: V) => void;
	}

	let { label, options, value = $bindable(), class: cls = '', onchange }: Props = $props();
</script>

<div class={['segmented', cls]} role="group" aria-label={label}>
	{#each options as o (o.value)}
		<button
			type="button"
			class="filter-btn"
			aria-pressed={value === o.value}
			disabled={o.disabled}
			onclick={() => {
				value = o.value;
				onchange?.(o.value);
			}}>{o.label}</button
		>
	{/each}
</div>

<style>
	/* One line of text buttons; the chosen one is filled. Where it doesn't
	   fit, it scrolls sideways. The padding keeps the focus ring inside the
	   scrolling box, the margin takes it back. */
	.segmented {
		display: inline-flex;
		gap: var(--space-1);
		max-width: calc(100% + 2 * var(--seg-ring));
		margin: calc(-1 * var(--seg-ring));
		padding: var(--seg-ring);
		overflow-x: auto;
		scrollbar-width: none;
		vertical-align: middle;
		--seg-ring: 4px;
	}
	.filter-btn {
		position: relative;
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-1);
		min-height: var(--control-h);
		padding: 0 var(--control-pad-x);
		border: 0;
		border-radius: var(--control-radius);
		background: transparent;
		color: var(--text-muted);
		font: inherit;
		font-weight: var(--control-weight);
		line-height: var(--control-leading);
		white-space: nowrap;
		cursor: pointer;
		transition:
			background-color var(--motion),
			color var(--motion);
	}
	.filter-btn:hover {
		background: var(--hover);
		color: var(--text);
	}
	.filter-btn[aria-pressed='true'] {
		background: var(--hover);
		color: var(--text);
		font-weight: 600;
	}
	.filter-btn:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
	/* On touch a short label ("All") still gets a 44px wide target */
	@media (pointer: coarse) {
		.filter-btn {
			min-width: var(--control-h);
		}
	}
	/* Windows contrast themes drop the fill: the chosen filter takes the
	   system's selection colours instead */
	@media (forced-colors: active) {
		.filter-btn {
			border: 1px solid ButtonText;
		}
		.filter-btn[aria-pressed='true'] {
			border-color: Highlight;
			background: Highlight;
			color: HighlightText;
			forced-color-adjust: none;
		}
	}
</style>
