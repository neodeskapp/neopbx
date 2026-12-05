<!--
  /set-password#<token>: where a one-time password link leads,
  lib/public/SetPasswordView. The token comes after #, which the browser
  never sends to the server. The page keeps it for this tab (so a reload
  keeps it) and takes it out of the address bar. A link opened in this tab
  while it shows the page changes only the part after #: the page checks
  the new token.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import SetPasswordView from '#lib/public/SetPasswordView.svelte';
	import { forgetLinkToken, takeLinkToken } from '#lib/public/link-token.ts';

	let token = $state(takeLinkToken());
	/** Counts the links opened in this tab: the same link again is checked again too */
	let opened = $state(0);

	onMount(() => {
		const onHashChange = () => {
			const next = takeLinkToken();
			if (!next) return;
			token = next;
			opened++;
		};
		window.addEventListener('hashchange', onHashChange);
		return () => window.removeEventListener('hashchange', onHashChange);
	});
</script>

{#key `${opened}:${token}`}
	<SetPasswordView {token} onspent={forgetLinkToken} />
{/key}
