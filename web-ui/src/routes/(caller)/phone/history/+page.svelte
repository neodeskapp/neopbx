<!--
  /phone/history is now /phone/recent; old links and bookmarks land there.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { link } from '#lib/nav.ts';

	onMount(() => {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link('/phone/recent'), { replaceState: true });
	});
</script>
