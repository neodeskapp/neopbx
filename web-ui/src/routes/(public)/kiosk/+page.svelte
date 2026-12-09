<!--
  The kiosk screen (/kiosk#<token>): one wallboard and nothing else, with
  the read-only token of its kiosk link and no sign-in. The token stays in
  the address's fragment, which the browser never sends to a server; the
  page sends it in a header. It loads the board every five seconds and
  counts the waits on in between; a new token in the address loads at once. A link that was ended or replaced says
  so and keeps trying, so a screen comes back when a new link is set up
  the same way.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import { getKioskBoard, type WallboardBoard } from '#lib/api/supervisor.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { poll } from '#lib/state/live.ts';
	import Board from '#lib/supervisor/Board.svelte';
	import { tokenFromHash } from '#lib/supervisor/board.ts';
	import Notice from '#lib/ui/Notice.svelte';
	import Skeleton from '#lib/ui/Skeleton.svelte';

	let token = $state('');
	let board = $state.raw<WallboardBoard | null>(null);
	let loading = $state(true);
	let problem = $state<string | null>(null);
	let now = $state(Date.now());

	async function load() {
		if (!token) {
			problem = t('wallboard.kiosk_no_token');
			loading = false;
			return;
		}
		try {
			board = await getKioskBoard(token);
			now = Date.now();
			problem = null;
			document.title = board.name;
		} catch (err) {
			if (err instanceof ApiError && err.status === 401) {
				board = null;
				problem = t('wallboard.kiosk_invalid');
			} else {
				problem = t('wallboard.board_failed');
			}
		} finally {
			loading = false;
		}
	}

	$effect(() => {
		const read = () => (token = tokenFromHash(window.location.hash));
		read();
		// A new token in the address loads its board at once, not at the next poll (#568)
		const changed = () => {
			read();
			untrack(() => void load());
		};
		window.addEventListener('hashchange', changed);
		const stop = untrack(() => poll(load, { every: 5000, essential: true }));
		return () => {
			window.removeEventListener('hashchange', changed);
			stop();
		};
	});

	$effect(() => {
		const timer = setInterval(() => (now = Date.now()), 1000);
		return () => clearInterval(timer);
	});
</script>

<main class="kiosk">
	{#if loading && !board}
		<p class="sr-only" role="status">{t('wallboard.loading')}</p>
		<Skeleton lines={6} />
	{:else if board}
		{#if problem}
			<Notice tone="warning" message={problem} />
		{/if}
		<Board {board} {now} headingLevel={1} />
	{:else}
		<Notice tone="danger" role="alert" message={problem ?? t('wallboard.board_failed')} />
	{/if}
</main>

<style>
	.kiosk {
		min-height: 100vh;
		box-sizing: border-box;
		padding: var(--space-6) var(--space-6);
		background: var(--bg);
		color: var(--text);
	}
	@media (max-width: 640px) {
		.kiosk {
			padding: var(--space-4);
		}
	}
</style>
