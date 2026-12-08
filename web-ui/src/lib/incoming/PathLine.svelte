<!--
  A number's path as readable lines (design/console Rail, "Call path as a
  readable line"): per condition (always, or open hours and outside them)
  the first step, a menu's keys or the step after it. The server computes
  the steps (docs/incoming-paths.md); path.ts names them. Each line is also
  one sentence for screen readers.
-->
<script lang="ts">
	import type { IncomingPath } from '#lib/api/incoming.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { CONDITION_KEY, rows, sentence } from './path.ts';

	let { path }: { path: IncomingPath } = $props();

	const lines = $derived(rows(path, t));
</script>

<div class="path-tracks">
	{#each lines as r (r.cond)}
		<p class="path-line">
			<span class="sr-only">{sentence(r, t)}</span>
			<span class="path-cond" aria-hidden="true">{t(CONDITION_KEY[r.cond])}</span>
			<span class={['path-node', r.first.tone]} aria-hidden="true">{r.first.text}</span>
			{#if r.branches.length}
				<span class="path-arrow" aria-hidden="true">→</span>
				<span class="path-branches" aria-hidden="true">
					{#each r.branches as b (b.key)}
						<span class="path-branch"><b>{b.key}</b>{b.text}</span>
					{/each}
				</span>
			{:else if r.next}
				<span class="path-arrow" aria-hidden="true">→</span>
				<span class="path-node subtle" aria-hidden="true">{r.next.text}</span>
			{/if}
		</p>
	{/each}
</div>

<style>
	.path-tracks {
		display: grid;
		gap: 8px;
		min-width: 0;
	}
	.path-line {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 6px 8px;
		min-width: 0;
		margin: 0;
		font-size: 13px;
	}
	.path-cond {
		flex: none;
		width: 94px;
		color: var(--np-ink-2);
		font-size: 12px;
		font-weight: 500;
	}
	.path-node {
		display: inline-flex;
		align-items: center;
		max-width: 100%;
		padding: 3px 10px;
		border: 1px solid var(--np-line);
		border-radius: var(--np-radius-s);
		background: var(--np-fill);
		color: var(--np-ink);
		font-weight: 500;
		overflow-wrap: anywhere;
	}
	.path-node.subtle {
		background: transparent;
		color: var(--np-ink-2);
		font-weight: 400;
	}
	.path-node.warn {
		border-color: color-mix(in srgb, var(--np-amber) 45%, var(--np-line));
		background: var(--np-amber-tint);
		color: var(--np-amber);
	}
	.path-node.danger {
		border-color: color-mix(in srgb, var(--np-red) 45%, var(--np-line));
		background: var(--np-red-tint);
		color: var(--np-red-ink);
	}
	.path-arrow {
		color: var(--np-ink-2);
		user-select: none;
	}
	.path-branches {
		display: inline-flex;
		flex-wrap: wrap;
		gap: 4px 10px;
		color: var(--np-ink-2);
	}
	.path-branch b {
		margin-inline-end: 3px;
		color: var(--np-ink);
		font-weight: 600;
	}
	@media (max-width: 640px) {
		.path-cond {
			width: 100%;
		}
	}
</style>
