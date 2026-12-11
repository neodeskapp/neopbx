<!--
  One page of a fax as the server draws it (GET /api/faxes/{id}/pages/{n}):
  white paper with a hairline edge, so it reads on the light and the dark
  background. `sizes` says how wide it is drawn; the browser picks the
  picture of the width it needs at the screen's density.
-->
<script lang="ts">
	import { pageURL } from '#lib/api/fax.ts';

	interface Props {
		/** The fax whose document is drawn */
		id: string;
		page: number;
		alt: string;
		/** How wide the page is drawn, as for an img's sizes */
		sizes: string;
		/** Load before it scrolls into view */
		eager?: boolean;
	}

	let { id, page, alt, sizes, eager = false }: Props = $props();

	const WIDTHS = [160, 320, 640, 1200, 1728];
	const srcset = $derived(WIDTHS.map((w) => `${pageURL(id, page, w)} ${w}w`).join(', '));
</script>

<img
	class="np-page"
	src={pageURL(id, page, 640)}
	{srcset}
	{sizes}
	{alt}
	loading={eager ? 'eager' : 'lazy'}
	decoding="async"
	draggable="false"
/>

<style>
	.np-page {
		display: block;
		width: 100%;
		height: auto;
		aspect-ratio: 1728 / 2386;
		border: 1px solid var(--np-line);
		background: #fff;
	}
</style>
