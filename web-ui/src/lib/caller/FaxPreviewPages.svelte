<!--
  The pages of a fax being written, as the recipient gets them (the
  server's preview, cover page included). `layout`: "grid" puts pages
  side by side, "column" one under the other at full width, "strip" a
  row that scrolls sideways. While a new preview loads the old pages stay,
  dimmed.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import type { FaxSend } from './fax-send.svelte.ts';

	interface Props {
		send: FaxSend;
		layout: 'grid' | 'column' | 'strip';
	}

	let { send, layout }: Props = $props();
	const uid = $props.id();
</script>

<section class={['np-fax-preview', layout]} aria-labelledby={`${uid}-h`} aria-busy={send.previewing}>
	<h3 id={`${uid}-h`} class="sr-only">{t('caller.fax.preview')}</h3>
	{#if send.preview}
		<ol class={['pages', send.previewing && 'stale']}>
			{#each send.preview.images as src, i (i)}
				<li>
					<img {src} alt={t('caller.fax.page_of', { page: i + 1, pages: send.preview.pages })} />
					{#if layout !== 'column'}<span class="n" aria-hidden="true">{i + 1}</span>{/if}
				</li>
			{/each}
		</ol>
	{:else if !send.problem}
		<p class="quiet">
			{t(
				send.previewing
					? 'caller.fax.preview_loading'
					: send.number
						? 'caller.fax.preview_empty'
						: 'caller.fax.preview_to'
			)}
		</p>
	{/if}
</section>

<style>
	.np-fax-preview {
		min-width: 0;
	}
	.pages {
		display: grid;
		gap: var(--np-space-4);
		margin: 0;
		padding: 0;
		list-style: none;
		transition: opacity 120ms;
	}
	.stale {
		opacity: 0.5;
	}
	.grid .pages {
		grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
	}
	.strip .pages {
		grid-auto-columns: 112px;
		grid-auto-flow: column;
		gap: var(--np-space-3);
		padding-block-end: var(--np-space-2);
		overflow-x: auto;
		scrollbar-width: thin;
	}
	li {
		display: grid;
		gap: var(--np-space-1);
		justify-items: center;
	}
	img {
		display: block;
		width: 100%;
		height: auto;
		aspect-ratio: 1728 / 2386;
		border: 1px solid var(--np-line);
		background: #fff;
	}
	.n {
		color: var(--np-ink-2);
		font-size: var(--np-size-1);
		font-variant-numeric: tabular-nums;
	}
	.quiet {
		margin: 0;
		color: var(--np-ink-2);
	}
</style>
