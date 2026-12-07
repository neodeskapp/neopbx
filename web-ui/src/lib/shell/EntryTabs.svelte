<!--
  One horizontal row of sub-page tabs under a page's h1 (design/console Rail).
  Reads the signed-in account's visible tabs from bootstrap `nav` and hides
  itself completely when the entry has only one visible tab.
-->
<script lang="ts">
	import { page } from '$app/state';
	import { appPath, link } from '#lib/nav.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import { findEntry, findNavMatch } from './nav-model.ts';

	interface Props {
		area?: string;
		entry?: string;
	}

	let { area: areaId, entry: entryId }: Props = $props();

	const match = $derived(findNavMatch(session.nav, appPath(page.url.pathname), page.url.searchParams));
	const entry = $derived(
		areaId && entryId ? findEntry(session.nav, areaId, entryId) : match.entry
	);
	const tabs = $derived(entry?.tabs ?? []);
	const activeTabId = $derived(match.tab?.id ?? '');
</script>

{#if entry && tabs.length > 1}
	<nav class="page-tabs" aria-label={entry.text}>
		{#each tabs as tab (tab.id)}
			<a
				class="page-tab"
				href={link(tab.href)}
				aria-current={tab.id === activeTabId ? 'page' : undefined}
			>
				{tab.text}
			</a>
		{/each}
	</nav>
{/if}

<style>
	.page-tabs {
		display: flex;
		align-items: center;
		gap: 6px;
		border-bottom: 1px solid var(--np-line);
		overflow-x: auto;
		scrollbar-width: none;
	}
	.page-tabs::-webkit-scrollbar {
		display: none;
	}
	.page-tab {
		position: relative;
		flex: none;
		padding: 8px 12px 11px;
		color: var(--np-ink-2);
		font-size: 14px;
		font-weight: 500;
		text-decoration: none;
		white-space: nowrap;
		transition:
			background-color var(--np-motion-fill),
			color var(--np-motion-fill);
	}
	.page-tab:first-child {
		padding-inline-start: 0;
	}
	.page-tab[aria-current='page'] {
		color: var(--np-ink);
		font-weight: 600;
	}
	.page-tab[aria-current='page']::after {
		position: absolute;
		inset-inline: 12px;
		bottom: -1px;
		height: 2px;
		background: var(--np-ink);
		content: '';
	}
	.page-tab:first-child[aria-current='page']::after {
		inset-inline-start: 0;
	}
	@media (hover: hover) {
		.page-tab:not([aria-current='page']):hover {
			border-radius: 6px 6px 0 0;
			background: var(--np-hover);
			color: var(--np-ink);
		}
	}
	@media (max-width: 767px) {
		.page-tab {
			display: inline-flex;
			align-items: center;
			min-height: 44px;
			padding: 0 12px;
		}
		.page-tab:first-child {
			padding-inline-start: 0;
		}
	}
</style>
