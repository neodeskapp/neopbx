<!--
  The pages of an opened fax: one page large and the strip of all pages
  beside it (above it on a phone). A page of the strip shows that page;
  arrow keys and Page Up, Page Down move through the pages while the
  reader has the focus.
-->
<script lang="ts">
	import type { Fax } from '#lib/api/fax.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { faxPictures } from './pictures.svelte.ts';
	import type { FaxStore } from './store.svelte.ts';
	import PagePicture from './PagePicture.svelte';

	interface Props {
		fax: Fax;
		/** The list the fax is in: whether the server draws pages */
		store: FaxStore;
		/** Beside the list on a wide screen: the strip at the side */
		side: boolean;
	}

	let { fax: f, store, side }: Props = $props();

	const uid = $props.id();
	let current = $state(1);
	const pages = $derived(Array.from({ length: f.pages }, (_, i) => i + 1));
	let bigWidth = $state(0);

	// The pages next to the one in view are there before the arrow key asks for them
	$effect(() => {
		const w = Math.round(bigWidth * (typeof devicePixelRatio === 'number' ? devicePixelRatio : 1));
		if (!w || !store.drawsPages) return;
		for (const n of [current + 1, current - 1]) if (n >= 1 && n <= f.pages) void faxPictures.load(f.id, n, w);
	});

	function go(to: number) {
		current = Math.min(Math.max(to, 1), f.pages);
		document.getElementById(`${uid}-p${current}`)?.scrollIntoView({ block: 'nearest', inline: 'nearest' });
	}

	function onkeydown(e: KeyboardEvent) {
		if ((e.target as HTMLElement).closest('input, textarea, select')) return;
		const by = { ArrowDown: 1, PageDown: 1, ArrowRight: 1, ArrowUp: -1, PageUp: -1, ArrowLeft: -1 }[e.key];
		if (by === undefined) return;
		const to = Math.min(Math.max(current + by, 1), f.pages);
		if (to === current) return;
		e.preventDefault();
		go(to);
	}
</script>

{#if f.pages > 0 && !store.drawsPages}
	<p class="quiet">{t('caller.fax.no_pictures')}</p>
{:else if f.pages > 0}
	<!-- The reader takes the keys that move through the pages -->
	<!-- svelte-ignore a11y_no_noninteractive_tabindex, a11y_no_noninteractive_element_interactions -->
	<div
		class={['np-fax-reader', side && f.pages > 1 && 'side']}
		role="region"
		tabindex="0"
		aria-label={t('caller.fax.page_of', { page: current, pages: f.pages })}
		{onkeydown}
	>
		{#if f.pages > 1}
			<ol class="strip" aria-label={t('caller.fax.pages_strip')}>
				{#each pages as n (n)}
					<li>
						<button
							type="button"
							id={`${uid}-p${n}`}
							aria-current={n === current ? 'true' : undefined}
							aria-label={t('caller.fax.page', { page: n })}
							onclick={() => go(n)}
						>
							<PagePicture id={f.id} page={n} alt="" />
							<span class="n" aria-hidden="true">{n}</span>
						</button>
					</li>
				{/each}
			</ol>
		{/if}
		<div class="big" bind:clientWidth={bigWidth}>
			{#key current}
				<PagePicture
					id={f.id}
					page={current}
					alt={t('caller.fax.page_of', { page: current, pages: f.pages })}
				/>
			{/key}
		</div>
	</div>
{/if}

<style>
	.np-fax-reader {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: var(--np-space-4);
		outline: none;
	}
	.np-fax-reader:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 4px;
	}
	.np-fax-reader.side {
		grid-template-columns: 96px minmax(0, 1fr);
		align-items: start;
	}
	.strip {
		display: flex;
		gap: var(--np-space-2);
		margin: 0;
		padding: 0 0 var(--np-space-1);
		overflow: auto;
		list-style: none;
		scrollbar-width: thin;
	}
	.side .strip {
		position: sticky;
		top: 0;
		flex-direction: column;
		max-height: calc(100vh - 200px);
		padding: 0 var(--np-space-2) 0 0;
	}
	.strip button {
		display: grid;
		justify-items: center;
		gap: var(--np-space-1);
		width: 72px;
		padding: 4px;
		border: 0;
		border-radius: var(--np-radius-s);
		background: none;
		color: var(--np-ink-2);
		font: inherit;
		font-size: var(--np-size-1);
		font-variant-numeric: tabular-nums;
		cursor: pointer;
	}
	.side .strip button {
		width: 88px;
	}
	.strip button[aria-current='true'] {
		background: var(--np-fill);
		color: var(--np-ink);
		font-weight: 600;
	}
	.strip button:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	.big {
		min-width: 0;
	}
	.quiet {
		margin: 0;
		color: var(--np-ink-2);
	}
	@media (hover: hover) {
		.strip button:hover {
			background: var(--np-hover);
		}
	}
</style>
