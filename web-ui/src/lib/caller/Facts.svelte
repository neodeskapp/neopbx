<!--
  Facts of a detail as rows with hairlines: the name at the start, the
  value at the end ("When", "Today, 09:42").
-->
<script lang="ts">
	let { items }: { items: { label: string; value: string }[] } = $props();
</script>

<dl class="np-facts">
	{#each items as f (f.label)}
		<div>
			<dt>{f.label}</dt>
			<dd>{f.value}</dd>
		</div>
	{/each}
</dl>

<style>
	.np-facts {
		margin: 0;
		border-top: 1px solid var(--np-line);
	}
	div {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--np-space-4);
		min-height: 48px;
		border-bottom: 1px solid var(--np-line);
	}
	dt {
		color: var(--np-ink-2);
	}
	dd {
		margin: 0;
		font-variant-numeric: var(--np-numbers);
		text-align: end;
	}
</style>
