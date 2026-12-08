<!--
  One wallboard (/wallboard/{id}): the board full size, for a screen in
  the room. It loads the board, then again whenever the console's events
  socket says one of its queues changed (queue.changed), and every five
  seconds for the waits. Full screen hides the rest of the console.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { ApiError } from '#lib/api/client.ts';
	import { getWallboardLive, type WallboardBoard } from '#lib/api/supervisor.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { onConsoleEvents } from '#lib/shell/live-events.svelte.ts';
	import { poll } from '#lib/state/live.ts';
	import { liveUpdates } from '#lib/state/live-updates.svelte.ts';
	import Board from '#lib/supervisor/Board.svelte';
	import { isQueueEvent } from '#lib/supervisor/events.ts';
	import Button from '#lib/ui/Button.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import Skeleton from '#lib/ui/Skeleton.svelte';
	import { setPageTitle } from '#lib/shell/page.svelte.ts';

	const id = $derived(page.params.id ?? '');

	let board = $state.raw<WallboardBoard | null>(null);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let now = $state(Date.now());
	let area = $state<HTMLElement | null>(null);
	let full = $state(false);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		try {
			const b = await getWallboardLive(id);
			if (gen !== generation) return;
			board = b;
			now = Date.now();
			loadError = null;
			setPageTitle(b.name);
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status !== 500 ? err.message : t('wallboard.board_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	let soon: ReturnType<typeof setTimeout> | null = null;
	function loadSoon() {
		if (soon) return;
		soon = setTimeout(() => {
			soon = null;
			void load();
		}, 500);
	}

	$effect(() => {
		void id;
		loading = true;
		const stop = untrack(() => poll(load, { every: 5000 }));
		const off = onConsoleEvents((e) => {
			if (liveUpdates.paused || !board) return;
			if (
				e.type === 'resync' ||
				isQueueEvent(
					e,
					board.queues.map((q) => q.id)
				)
			)
				loadSoon();
		});
		return () => {
			stop();
			off();
			if (soon) clearTimeout(soon);
		};
	});

	// The waits count on between loads
	$effect(() => {
		if (liveUpdates.paused) return;
		const timer = setInterval(() => (now = Date.now()), 1000);
		return () => clearInterval(timer);
	});

	$effect(() => {
		const sync = () => (full = document.fullscreenElement === area && area !== null);
		document.addEventListener('fullscreenchange', sync);
		return () => document.removeEventListener('fullscreenchange', sync);
	});

	async function toggleFull() {
		try {
			if (document.fullscreenElement) await document.exitFullscreen();
			else await area?.requestFullscreen();
		} catch {
			loadError = t('wallboard.fullscreen_failed');
		}
	}
</script>

<div class="page page-wide wallboard-page">
	<div class="board-actions">
		<a class="back-link" href={link('/supervisor/wallboard')}>{t('wallboard.back')}</a>
		<Button
			class="act-fullscreen"
			icon={full ? 'fullscreen_exit' : 'fullscreen'}
			onclick={() => void toggleFull()}
			>{full ? t('wallboard.fullscreen_exit') : t('wallboard.fullscreen')}</Button
		>
	</div>
	<div class="board-area" class:is-full={full} bind:this={area}>
		{#if loading && !board}
			<p class="sr-only" role="status">{t('wallboard.loading')}</p>
			<Skeleton lines={6} />
		{:else if loadError && !board}
			<Notice tone="danger" role="alert" message={loadError} />
			<Button onclick={() => void load()}>{t('errors.try_again')}</Button>
		{:else if board}
			{#if loadError}
				<Notice tone="warning" message={loadError} />
			{/if}
			<Board {board} {now} headingLevel={1} />
		{/if}
	</div>
</div>

<style>
	.board-actions {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-3);
		margin-bottom: var(--space-4);
	}
	.back-link {
		min-height: 44px;
		display: inline-flex;
		align-items: center;
	}
	.board-area.is-full {
		overflow: auto;
		padding: var(--space-6);
		background: var(--bg);
	}
</style>
