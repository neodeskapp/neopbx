<!--
  The NeoPBX logo, from the files of the branding repository
  (static/img/brand, copied unchanged from neodeskapp/branding neopbx/svg):
  the version for the background the console shows, light or dark.

  name: the app name. "NeoPBX" (or empty) draws the full logo; any other
  name draws the mark followed by that name as text.
  mark: draw the mark alone (where it is tight; below 24 px use the mark).
  The full logo is labelled with the name; the mark alone is decoration.
-->
<script lang="ts">
	import { link } from '#lib/nav.ts';
	import { theme } from '#lib/state/theme.svelte.ts';

	let { name = 'NeoPBX', mark = false }: { name?: string; mark?: boolean } = $props();

	const trimmed = $derived(name.trim());
	const full = $derived(!mark && (!trimmed || trimmed.toLowerCase() === 'neopbx'));
	const background = $derived(theme.shown === 'dark' ? 'dark' : 'light');
	const src = $derived(link(`/img/brand/${full ? 'logo' : 'mark'}-on-${background}.svg`));
</script>

{#if full}
	<img class="brand-logo brand-logo-full" {src} alt={trimmed || 'NeoPBX'} />
{:else}
	<img class="brand-logo brand-logo-mark" {src} alt="" />
	{#if !mark}<span class="brand-name">{trimmed}</span>{/if}
{/if}

<style>
	.brand-logo {
		display: block;
		flex: none;
	}
	/* Fills the width the parent gives it; the height follows */
	.brand-logo-full {
		width: 100%;
		height: auto;
	}
	.brand-logo-mark {
		width: 24px;
		height: 24px;
	}
	.brand-name {
		overflow: hidden;
		color: var(--text);
		font-weight: 700;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
</style>
