<!--
  Settings root (/admin/settings): opens the first section this account may see.
-->
<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { link } from '#lib/nav.ts';
	import { visibleSettingsSections } from '#lib/settings/sections.ts';
	import { can, sectionDenied } from '#lib/state/session.svelte.ts';

	const first = $derived(visibleSettingsSections(can, sectionDenied)[0] ?? null);

	$effect(() => {
		if (!first) return;
		const rest = page.url.search + page.url.hash;
		// eslint-disable-next-line svelte/no-navigation-without-resolve -- link() adds the base
		void goto(link(first.href + rest), { replaceState: true });
	});
</script>
