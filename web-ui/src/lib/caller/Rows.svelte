<!--
  A group of rows with a hairline on top, and optionally its small label
  above ("Today", "Favourites"). `role` radiogroup for sheet choices.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';

	interface Props {
		label?: string;
		/** Name the group for screen readers without showing the label */
		name?: string;
		role?: 'radiogroup' | 'group' | 'list';
		children: Snippet;
	}

	let { label = '', name, role, children }: Props = $props();
</script>

{#if label}<h3 class="np-group-label">{label}</h3>{/if}
<div class="np-rows" {role} aria-label={role ? (name ?? label) : undefined}>
	{@render children()}
</div>

<style>
	.np-group-label {
		margin: 0;
		padding: var(--np-space-4) var(--np-space-1) var(--np-space-2);
		color: var(--np-ink-2);
		font-size: var(--np-size-1);
		font-weight: 500;
		line-height: var(--np-line-1);
	}
	.np-rows {
		border-top: 1px solid var(--np-line);
	}
</style>
