<!--
  The meeting page's own part of the web app (/meet/...): no console shell,
  works with or without a session, so guests see nothing of the console.
  Loads the strings and the theme like the sign-in page, and the CSRF token
  the page's writes carry (/api/auth/state, which also says whether a
  session is signed in).
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import { onMount } from 'svelte';
	import { setCsrfToken } from '#lib/api/client.ts';
	import { getAuthState } from '#lib/api/signin.ts';
	import { tf } from '#lib/i18n/i18n.svelte.ts';
	import { publicPage, startPublic } from '#lib/public/boot.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import DialogHost from '#lib/ui/DialogHost.svelte';
	import SkipLink from '#lib/ui/SkipLink.svelte';
	import ToastHost from '#lib/ui/ToastHost.svelte';

	let { children }: { children: Snippet } = $props();

	let starting = $state(false);
	let ready = $state(false);
	let failed = $state(false);

	async function start() {
		starting = true;
		failed = false;
		await startPublic();
		try {
			setCsrfToken((await getAuthState()).csrf_token);
			ready = publicPage.ready;
		} catch {
			failed = true;
		}
		starting = false;
	}

	onMount(() => void start());
</script>

{#if ready}
	<SkipLink />
	<main id="main-content" class="meeting-shell" tabindex="-1">
		{@render children()}
	</main>
	<DialogHost />
	<ToastHost />
{:else if publicPage.failed || failed}
	<main class="start-error" role="alert">
		<p>{tf('errors.network', 'Could not reach the server. Check your connection and try again.')}</p>
		<Button onclick={() => void start()} busy={starting}>{tf('errors.try_again', 'Try again')}</Button>
	</main>
{/if}

<style>
	.meeting-shell {
		min-height: 100dvh;
		padding: var(--space-4);
		background: var(--bg);
	}
	.start-error {
		display: flex;
		flex-direction: column;
		align-items: flex-start;
		gap: var(--space-3);
		max-width: calc(var(--measure) + 2 * var(--space-4));
		margin: 0 auto;
		padding: 12vh var(--space-4) var(--space-6);
	}
	.start-error p {
		color: var(--danger);
	}
</style>
