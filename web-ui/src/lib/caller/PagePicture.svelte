<!--
  One page of a fax as the server draws it, held in memory while the fax
  is open (fax-pictures.svelte.ts): white paper with a hairline edge, so
  it reads on the light and the dark background. The picture is asked at
  the width the page takes on the screen, at the screen's density; until
  it is here the paper is blank.
-->
<script lang="ts">
	import { faxPictures } from './fax-pictures.svelte.ts';

	interface Props {
		/** The fax whose document is drawn */
		id: string;
		page: number;
		alt: string;
	}

	let { id, page, alt }: Props = $props();

	let shown = $state(0);
	const want = $derived(Math.round(shown * (typeof devicePixelRatio === 'number' ? devicePixelRatio : 1)));
	const src = $derived(want ? faxPictures.url(id, page, want) : undefined);

	$effect(() => {
		if (want) void faxPictures.load(id, page, want);
	});
</script>

<div class="np-page" bind:clientWidth={shown}>
	{#if src}<img {src} {alt} draggable="false" />{:else}<span class="sr-only">{alt}</span>{/if}
</div>

<style>
	.np-page {
		display: block;
		width: 100%;
		aspect-ratio: 1728 / 2386;
		border: 1px solid var(--np-line);
		background: #fff;
	}
	img {
		display: block;
		width: 100%;
		height: 100%;
		object-fit: contain;
	}
</style>
