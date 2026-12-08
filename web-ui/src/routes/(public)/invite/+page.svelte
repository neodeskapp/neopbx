<!--
  /invite#v=1&secret=<secret>: where an app invitation leads in a browser,
  lib/public/InviteView. The secret comes after #, which the browser never
  sends to the server. The page keeps it for this tab (so a reload keeps it)
  and takes it out of the address bar.
-->
<script lang="ts">
	import InviteView from '#lib/public/InviteView.svelte';
	import { forgetInviteSecret, takeInviteSecret } from '#lib/public/invite-token.ts';

	const secret = takeInviteSecret();
</script>

<InviteView {secret} onspent={forgetInviteSecret} />
