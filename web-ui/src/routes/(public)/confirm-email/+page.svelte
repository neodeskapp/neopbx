<!--
  /confirm-email#<token>: where the mail that confirms a new address leads,
  lib/public/ConfirmEmailView. The token comes after #, which the browser
  never sends to the server; the page keeps it for this tab and takes it
  out of the address bar.
-->
<script lang="ts">
	import ConfirmEmailView from '#lib/public/ConfirmEmailView.svelte';
	import { CONFIRM_TOKEN_KEY, forgetLinkToken, takeLinkToken } from '#lib/public/link-token.ts';

	const token = takeLinkToken(CONFIRM_TOKEN_KEY);
</script>

<ConfirmEmailView {token} onspent={() => forgetLinkToken(CONFIRM_TOKEN_KEY)} />
