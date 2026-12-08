<!--
  /invite#v=1&secret=<secret>: where an app invitation leads in a browser,
  lib/public/InviteView. The secret comes after #, which the browser never
  sends to the server. The page keeps it for this tab (so a reload keeps it)
  and takes it out of the address bar. A link opened in this tab while it
  shows the page changes only the part after #: the page checks the new
  secret.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import InviteView from '#lib/public/InviteView.svelte';
	import { forgetInviteSecret, takeInviteSecret } from '#lib/public/invite-token.ts';

	let secret = $state(takeInviteSecret());
	/** Counts the links opened in this tab: the same link again is checked again too */
	let opened = $state(0);

	onMount(() => {
		const onHashChange = () => {
			const next = takeInviteSecret();
			if (!next) return;
			secret = next;
			opened++;
		};
		window.addEventListener('hashchange', onHashChange);
		return () => window.removeEventListener('hashchange', onHashChange);
	});
</script>

{#key `${opened}:${secret}`}
	<InviteView {secret} onspent={forgetInviteSecret} />
{/key}
