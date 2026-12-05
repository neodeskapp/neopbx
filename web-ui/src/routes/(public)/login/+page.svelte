<!--
  /login: the sign-in page, lib/public/LoginView. Reads the address once
  (return, expired, reason) and takes the one-time notices out of it, so
  a reload does not repeat them.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import { replaceState } from '$app/navigation';
	import { page } from '$app/state';
	import LoginView from '#lib/public/LoginView.svelte';
	import { hasNotices, readLoginQuery, withoutNotices } from '#lib/public/login.ts';

	const query = readLoginQuery(page.url.search);

	onMount(() => {
		if (hasNotices(location.href))
			// eslint-disable-next-line svelte/no-navigation-without-resolve -- this page's own address without the notices
			replaceState(withoutNotices(location.href), page.state);
	});
</script>

<LoginView {query} />
