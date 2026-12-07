<!--
  Client-side redirect from a legacy console address to its new Rail address,
  preserving query parameters, deep links and hashes.
-->
<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { appPath, link } from '#lib/nav.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import { resolveLegacyRedirect } from './redirects.ts';

	let { to }: { to?: string } = $props();

	$effect(() => {
		if (!session.ready) return;
		const dest =
			to ??
			resolveLegacyRedirect(appPath(page.url.pathname), page.url.searchParams, page.url.hash, session.nav);
		const target = link(dest);
		if (location.pathname + location.search + location.hash === target) return;
		// eslint-disable-next-line svelte/no-navigation-without-resolve -- link() adds the base
		void goto(target, { replaceState: true });
	});
</script>
