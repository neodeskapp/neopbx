<!--
  The profile picture over a person's initials, the one picture layer of
  every avatar (console and caller). It fills its parent, which is
  position: relative and gives the shape, and stays unseen until it has
  loaded, so the initials under it show without a flash; a picture that
  fails to load stays unseen. Give `src`, or `id`, `username` or `number`
  to find it in the list of who has a picture (state/avatars). `small`
  loads the 96 px copy. onshown tells the parent once it covers the
  initials. Decorative: alt="".
-->
<script lang="ts">
	import { pictureUrl, refreshAvatarDirectory } from '#lib/state/avatars.svelte.ts';

	interface Props {
		src?: string;
		id?: string | number | null;
		username?: string | null;
		number?: string | null;
		small?: boolean;
		onshown?: (shown: boolean) => void;
	}

	let { src, id, username, number, small = true, onshown }: Props = $props();

	const asks = $derived(src === undefined && (!!id || !!username || !!number));
	$effect(() => {
		if (asks) refreshAvatarDirectory();
	});
	const url = $derived(src ?? (asks ? pictureUrl({ id, username, number }, small) : ''));
	let failed = $state('');
	let loaded = $state('');
	const shown = $derived(!!url && loaded === url && failed !== url);
	$effect(() => {
		onshown?.(shown);
	});
</script>

{#if url && failed !== url}<img
		src={url}
		alt=""
		class={['avatar-picture', shown && 'is-shown']}
		onload={() => (loaded = url)}
		onerror={() => (failed = url)}
	/>{/if}

<style>
	.avatar-picture {
		position: absolute;
		inset: 0;
		display: block;
		width: 100%;
		height: 100%;
		border-radius: inherit;
		background: var(--np-bg, var(--bg));
		object-fit: cover;
		opacity: 0;
	}
	.is-shown {
		opacity: 1;
	}
</style>
