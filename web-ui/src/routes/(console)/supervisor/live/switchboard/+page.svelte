<!--
  Switchboard (/switchboard, presence.view): the receptionist's view.
  Every extension the person may see with its presence and its calls, the
  calls that wait to be taken (ringing, or waiting in a queue), and the
  person's own queues as an agent with the calls offered to them.

  A call moves by drag and drop onto an extension, or with the keyboard:
  Pick (a toggle button) on a call, then Send here on an extension; Escape
  lets go. A waiting call is diverted (POST /api/calls/{id}/divert), a call
  an extension talks in is transferred (POST /api/calls/{id}/transfer).
  Pick up diverts a waiting call to the person's own extension. The page
  follows the console's events socket and loads every five seconds.
-->
<script lang="ts">
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		divertCall,
		getSwitchboard,
		setOwnBreak,
		setOwnQueueLogin,
		transferCall,
		type Switchboard,
		type SwitchboardExtension,
		type SwitchboardWaiting
	} from '#lib/api/supervisor.ts';
	import { formatDuration, formatNumber } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { onConsoleEvents } from '#lib/shell/live-events.svelte.ts';
	import { poll } from '#lib/state/live.ts';
	import { liveUpdates } from '#lib/state/live-updates.svelte.ts';
	import { can, session } from '#lib/state/session.svelte.ts';
	import { isSwitchboardEvent } from '#lib/supervisor/events.ts';
	import {
		DRAG_TYPE,
		callLine,
		decodePicked,
		dropOn,
		encodePicked,
		filterExtensions,
		pickTalking,
		pickWaiting,
		secondsSince,
		who,
		type Picked
	} from '#lib/supervisor/switchboard.ts';
	import { AGENT_STATE_KEY } from '#lib/queues/queues.ts';
	import { lamp } from '#lib/webcaller/lamp.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import LiveStatus from '#lib/ui/LiveStatus.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import Skeleton from '#lib/ui/Skeleton.svelte';
	import Status from '#lib/ui/Status.svelte';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import type { AgentState } from '#lib/api/queues.ts';

	const allowed = $derived(can('presence.view') && session.nav.some((a) => a.id === 'supervisor'));

	let board = $state.raw<Switchboard | null>(null);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let now = $state(Date.now());
	let query = $state('');
	let picked = $state.raw<Picked | null>(null);
	let dropTarget = $state<string | null>(null);
	let busy = $state(false);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		try {
			const b = await getSwitchboard();
			if (gen !== generation) return;
			board = b;
			now = Date.now();
			loadError = null;
			// A picked call that is gone cannot be sent anywhere
			if (picked && !callExists(b, picked.callId)) picked = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status !== 500 ? err.message : t('switchboard.load_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	function callExists(b: Switchboard, id: string): boolean {
		return (
			b.waiting.some((w) => w.call_id === id) ||
			b.extensions.some((x) => x.calls.some((c) => c.call_id === id))
		);
	}

	let soon: ReturnType<typeof setTimeout> | null = null;
	function loadSoon() {
		if (soon) return;
		soon = setTimeout(() => {
			soon = null;
			void load();
		}, 300);
	}

	$effect(() => {
		if (!allowed) return;
		const stop = untrack(() => poll(load, { every: 5000 }));
		const off = onConsoleEvents((e) => {
			if (!liveUpdates.paused && isSwitchboardEvent(e)) loadSoon();
		});
		return () => {
			stop();
			off();
			if (soon) clearTimeout(soon);
		};
	});

	$effect(() => {
		if (liveUpdates.paused) return;
		const timer = setInterval(() => (now = Date.now()), 1000);
		return () => clearInterval(timer);
	});

	const shown = $derived(board ? filterExtensions(board.extensions, query) : []);
	const own = $derived(board?.own_extension ?? null);

	/* ── Moving calls ── */

	function failure(err: unknown): string {
		return err instanceof ApiError && err.status !== 500 ? err.message : t('switchboard.action_failed');
	}

	async function sendTo(target: SwitchboardExtension, p: Picked | null = picked) {
		const drop = dropOn(p, target);
		if (drop.action === 'none' || busy) return;
		busy = true;
		try {
			if (drop.action === 'divert') await divertCall(drop.callId, drop.number);
			else await transferCall(drop.callId, drop.extensionId, drop.number);
			toast.success(t('switchboard.sent_done', { call: p?.label ?? '', name: who(target) }));
			picked = null;
			void load();
		} catch (err) {
			toast.error(failure(err));
		} finally {
			busy = false;
		}
	}

	async function pickUp(w: SwitchboardWaiting) {
		if (!own || busy) return;
		busy = true;
		try {
			await divertCall(w.call_id, own.number);
			toast.success(t('switchboard.picked_up', { call: who(w.from) }));
			if (picked?.callId === w.call_id) picked = null;
			void load();
		} catch (err) {
			toast.error(failure(err));
		} finally {
			busy = false;
		}
	}

	function togglePick(p: Picked) {
		picked = picked?.callId === p.callId ? null : p;
	}

	function onKeydown(e: KeyboardEvent) {
		if (e.key === 'Escape' && picked) {
			picked = null;
			e.stopPropagation();
		}
	}

	function dragStart(e: DragEvent, p: Picked) {
		if (!e.dataTransfer) return;
		e.dataTransfer.setData(DRAG_TYPE, encodePicked(p));
		e.dataTransfer.effectAllowed = 'move';
		picked = p;
	}

	function dragOver(e: DragEvent, x: SwitchboardExtension) {
		if (!e.dataTransfer?.types.includes(DRAG_TYPE)) return;
		e.preventDefault();
		e.dataTransfer.dropEffect = 'move';
		dropTarget = x.extension_id;
	}

	function drop(e: DragEvent, x: SwitchboardExtension) {
		dropTarget = null;
		const p = decodePicked(e.dataTransfer?.getData(DRAG_TYPE) ?? '');
		if (!p) return;
		e.preventDefault();
		void sendTo(x, p);
	}

	/* ── The agent's own queues ── */

	async function setLogin(queueId: string, name: string, on: boolean) {
		try {
			await setOwnQueueLogin(queueId, on);
			toast.success(t(on ? 'switchboard.logged_in_done' : 'switchboard.logged_out_done', { name }));
			void load();
		} catch (err) {
			toast.error(failure(err));
		}
	}

	async function setBreak(on: boolean) {
		try {
			await setOwnBreak(on);
			toast.success(t(on ? 'switchboard.break_started' : 'switchboard.break_ended'));
			void load();
		} catch (err) {
			toast.error(failure(err));
		}
	}

	function agentStateLabel(state: string | null): string {
		return state && state in AGENT_STATE_KEY
			? t(AGENT_STATE_KEY[state as AgentState])
			: t('switchboard.agent_off');
	}
</script>

<svelte:window onkeydown={onKeydown} />

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide switchboard-page">
		<div class="page-head">
			<h1>{entryTitle(session.nav, 'supervisor', 'live', t('server.nav.switchboard'))}</h1>
			<LiveStatus />
		</div>
		<EntryTabs area="supervisor" entry="live" />

		{#if loading && !board}
			<p class="sr-only" role="status">{t('switchboard.loading')}</p>
			<Skeleton lines={8} />
		{:else if loadError && !board}
			<Notice tone="danger" role="alert" message={loadError} />
			<Button onclick={() => void load()}>{t('errors.try_again')}</Button>
		{:else if board}
			{#if !board.live}
				<Notice tone="info" message={t('switchboard.off')} />
			{/if}
			{#if picked}
				<p class="picked-line" role="status">
					{t('switchboard.picked_hint', { call: picked.label })}
					<Button size="sm" onclick={() => (picked = null)}>{t('switchboard.let_go')}</Button>
				</p>
			{/if}
			<div class="page-cols">
				<section class="section sb-extensions" aria-labelledby="sb-ext-title">
					<h2 id="sb-ext-title">{t('switchboard.extensions_title')}</h2>
					<SearchField label={t('switchboard.search')} bind:value={query} small />
					<div class="list-count" aria-live="polite">
						<CountLine
							text={t(pluralKey('switchboard.count_one', 'switchboard.count_other', shown.length))}
							values={{ count: shown.length }}
						/>
					</div>
					{#if shown.length}
						<ul class="sb-list">
							{#each shown as x (x.extension_id)}
								{@const l = lamp({
									line: x.line as never,
									status: x.status as never,
									ringing: x.line === 'ringing'
								})}
								<li
									class="sb-ext"
									class:is-target={dropTarget === x.extension_id}
									data-number={x.number}
									ondragover={(e) => dragOver(e, x)}
									ondragleave={() => (dropTarget = dropTarget === x.extension_id ? null : dropTarget)}
									ondrop={(e) => drop(e, x)}
								>
									<div class="sb-ext-head">
										<span class="sb-name">{x.name}<span class="sb-sub">{x.number}</span></span>
										<Status tone={l.tone} label={t(l.key)} />
										{#if picked && dropOn(picked, x).action !== 'none'}
											<Button
												size="sm"
												class="act-send"
												icon="phone_forwarded"
												disabled={busy}
												onclick={() => void sendTo(x)}>{t('switchboard.send_here', { name: x.name })}</Button
											>
										{/if}
									</div>
									{#if x.status_message}
										<p class="sb-sub">{x.status_message}</p>
									{/if}
									{#each x.calls as c (c.call_id)}
										{@const line = callLine(c, now)}
										<div
											class="sb-call"
											draggable={!c.emergency}
											role="group"
											aria-label={t(line.key, {
												name: line.values.name,
												duration: formatDuration(line.values.seconds)
											})}
											ondragstart={(e) => dragStart(e, pickTalking(x, c))}
										>
											<span
												>{t(line.key, {
													name: line.values.name,
													duration: formatDuration(line.values.seconds)
												})}</span
											>
											{#if !c.emergency && c.state === 'talking'}
												<Button
													size="sm"
													class="act-pick"
													aria-pressed={picked?.callId === c.call_id}
													onclick={() => togglePick(pickTalking(x, c))}
													>{picked?.callId === c.call_id
														? t('switchboard.picked')
														: t('switchboard.pick')}</Button
												>
											{/if}
										</div>
									{/each}
								</li>
							{/each}
						</ul>
					{:else}
						<p class="sb-empty">
							{query.trim() ? t('switchboard.none_match') : t('switchboard.no_extensions')}
						</p>
					{/if}
				</section>

				<aside class="section sb-side">
					<section aria-labelledby="sb-wait-title">
						<h2 id="sb-wait-title">{t('switchboard.waiting_title')}</h2>
						{#if board.waiting.length}
							<ul class="sb-list">
								{#each board.waiting as w (w.call_id)}
									<li
										class="sb-wait"
										draggable={w.may_divert}
										ondragstart={(e) => dragStart(e, pickWaiting(w))}
									>
										<span class="sb-name">{who(w.from) || t('switchboard.anonymous')}</span>
										<span class="sb-sub"
											>{w.queue
												? t('switchboard.waits_in_queue', {
														queue: w.queue.name,
														duration: formatDuration(secondsSince(w.since, now))
													})
												: t('switchboard.rings_at', {
														name: who(w.to),
														duration: formatDuration(secondsSince(w.since, now))
													})}</span
										>
										{#if w.may_divert}
											<div class="sb-actions">
												{#if own}
													<Button
														size="sm"
														class="act-pickup"
														icon="call_received"
														disabled={busy}
														onclick={() => void pickUp(w)}>{t('switchboard.pick_up')}</Button
													>
												{/if}
												<Button
													size="sm"
													class="act-pick"
													aria-pressed={picked?.callId === w.call_id}
													onclick={() => togglePick(pickWaiting(w))}
													>{picked?.callId === w.call_id
														? t('switchboard.picked')
														: t('switchboard.pick')}</Button
												>
											</div>
										{/if}
									</li>
								{/each}
							</ul>
						{:else}
							<p class="sb-empty">{t('switchboard.nobody_waiting')}</p>
						{/if}
					</section>

					{#if board.agent}
						<section class="sb-agent" aria-labelledby="sb-agent-title">
							<h2 id="sb-agent-title">{t('switchboard.agent_title')}</h2>
							<div class="sb-actions">
								<Button
									size="sm"
									class="act-break"
									icon="pause"
									onclick={() => void setBreak(!board?.agent?.on_break)}
									>{board.agent.on_break ? t('switchboard.end_break') : t('switchboard.start_break')}</Button
								>
							</div>
							<ul class="sb-list">
								{#each board.agent.queues as q (q.queue_id)}
									<li class="sb-queue">
										<div class="sb-ext-head">
											<span class="sb-name">{q.name}<span class="sb-sub">{q.number}</span></span>
											<Status
												tone={q.logged_in ? 'good' : 'neutral'}
												label={agentStateLabel(q.logged_in ? q.state : null)}
											/>
											<Button
												size="sm"
												class="act-login"
												icon={q.logged_in ? 'logout' : 'login'}
												onclick={() => void setLogin(q.queue_id, q.name, !q.logged_in)}
												>{q.logged_in ? t('switchboard.log_out') : t('switchboard.log_in')}</Button
											>
										</div>
										{#if q.waiting !== null}
											<p class="sb-sub">
												{t(
													pluralKey(
														'switchboard.queue_waiting_one',
														'switchboard.queue_waiting_other',
														q.waiting
													),
													{
														count: formatNumber(q.waiting)
													}
												)}
											</p>
										{/if}
										{#each q.offered as o (o.since + o.number)}
											<p class="sb-offered">
												{t('switchboard.offered', {
													name: who(o) || t('switchboard.anonymous'),
													duration: formatDuration(secondsSince(o.since, now))
												})}
											</p>
										{/each}
									</li>
								{/each}
							</ul>
						</section>
					{/if}
				</aside>
			</div>
		{/if}
	</div>
{/if}

<style>
	.sb-extensions h2,
	.sb-side h2 {
		margin: 0 0 var(--space-3);
		font-size: var(--text-md);
	}
	.sb-side {
		display: flex;
		flex-direction: column;
		gap: var(--space-5);
	}
	.list-count {
		margin: var(--space-2) 0;
	}
	.sb-list {
		margin: 0;
		padding: 0;
		list-style: none;
		border-top: 1px solid var(--border);
	}
	.sb-ext,
	.sb-wait,
	.sb-queue {
		padding: var(--space-3) var(--space-2);
		border-bottom: 1px solid var(--border);
	}
	.sb-ext.is-target {
		outline: 2px solid var(--accent);
		outline-offset: -2px;
	}
	.sb-wait[draggable='true'],
	.sb-call[draggable='true'] {
		cursor: grab;
	}
	.sb-ext-head {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-3);
		min-height: 44px;
	}
	.sb-name {
		display: inline-flex;
		flex-direction: column;
		flex: 1 1 12rem;
		min-width: 0;
		font-weight: 600;
	}
	.sb-sub {
		display: block;
		margin: 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
		font-weight: 400;
	}
	.sb-call {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-2);
		margin-top: var(--space-2);
		padding-inline-start: var(--space-3);
		border-inline-start: 2px solid var(--border);
		min-height: 44px;
	}
	.sb-actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		margin-top: var(--space-2);
	}
	.sb-offered {
		margin: var(--space-1) 0 0;
	}
	.sb-empty {
		margin: var(--space-3) 0;
		color: var(--text-muted);
	}
	.picked-line {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-3);
		margin: 0 0 var(--space-4);
		font-weight: 600;
	}
</style>
