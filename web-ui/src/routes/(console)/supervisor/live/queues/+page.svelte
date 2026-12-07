<!--
  Queue monitor (/queue-monitor, queue.view or a queue's supervisor): the
  live state of one queue at a time (?queue=). Who waits and for how long,
  the day's numbers, and every agent with state, login and break. A
  supervisor logs agents in and out and starts or ends their break; with
  the right to listen in, Listen, Whisper and Barge in ring the person's
  own phone, which then joins the agent's call. The sessions that run are
  listed with their mode; one's own sessions change their mode in place
  and have Stop, others' only show it (#564). queue.edit
  names the queue's supervisors. The page follows the console's events and
  loads every three seconds.
-->
<script lang="ts">
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import type { AgentState } from '#lib/api/queues.ts';
	import {
		MODES,
		endMonitorSession,
		getMonitorQueue,
		listMonitorQueues,
		listMonitorSessions,
		setMonitorAgent,
		setMonitorMode,
		type Mode,
		type MonitorAgent,
		type MonitorCaller,
		type MonitorQueue,
		type MonitorQueueItem,
		type MonitorSession
	} from '#lib/api/supervisor.ts';
	import { formatDuration, formatNumber } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { AGENT_STATE_KEY, AGENT_STATE_TONE, waitedSeconds } from '#lib/queues/queues.ts';
	import { onConsoleEvents } from '#lib/shell/live-events.svelte.ts';
	import { poll } from '#lib/state/live.ts';
	import { liveUpdates } from '#lib/state/live-updates.svelte.ts';
	import { canWrite, session } from '#lib/state/session.svelte.ts';
	import { isQueueEvent } from '#lib/supervisor/events.ts';
	import { MODE_ACTION_KEY, MODE_ICON, MODE_KEY } from '#lib/supervisor/forms.ts';
	import { listenIn } from '#lib/supervisor/listen.ts';
	import Button from '#lib/ui/Button.svelte';
	import LiveStatus from '#lib/ui/LiveStatus.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuDivider from '#lib/ui/MenuDivider.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import SegmentedFilter from '#lib/ui/SegmentedFilter.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import SupervisorsDialog from './SupervisorsDialog.svelte';

	const canEditQueues = canWrite('queue.edit');

	let queues = $state.raw<MonitorQueueItem[]>([]);
	let listLoading = $state(true);
	let listError = $state<string | null>(null);
	let queue = $state.raw<MonitorQueue | null>(null);
	let loading = $state(false);
	let loadError = $state<string | null>(null);
	let sessions = $state.raw<MonitorSession[]>([]);
	let now = $state(Date.now());
	let editingSupervisors = $state(false);
	let generation = 0;

	const selected = $derived(page.url.searchParams.get('queue') ?? queues[0]?.id ?? '');

	async function loadList() {
		try {
			queues = await listMonitorQueues();
			listError = null;
		} catch (err) {
			listError =
				err instanceof ApiError && err.status !== 500 ? err.message : t('queue_monitor.list_failed');
		} finally {
			listLoading = false;
		}
	}

	async function load() {
		const id = selected;
		if (!id) return;
		const gen = ++generation;
		try {
			const [q, s] = await Promise.all([getMonitorQueue(id), listMonitorSessions()]);
			if (gen !== generation) return;
			queue = q;
			sessions = s;
			now = Date.now();
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError =
				err instanceof ApiError && err.status !== 500 ? err.message : t('queue_monitor.load_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		untrack(() => void loadList());
	});

	let soon: ReturnType<typeof setTimeout> | null = null;
	$effect(() => {
		const id = selected;
		if (!id) return;
		loading = true;
		queue = null;
		const stop = untrack(() => poll(load, { every: 3000 }));
		const off = onConsoleEvents((e) => {
			if (liveUpdates.paused) return;
			if (e.type === 'resync' || e.type.startsWith('call.') || isQueueEvent(e, [id])) {
				if (soon) return;
				soon = setTimeout(() => {
					soon = null;
					void load();
				}, 300);
			}
		});
		return () => {
			stop();
			off();
			if (soon) clearTimeout(soon);
			soon = null;
		};
	});

	$effect(() => {
		if (liveUpdates.paused) return;
		const timer = setInterval(() => (now = Date.now()), 1000);
		return () => clearInterval(timer);
	});

	function choose(id: string) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/supervisor/live/queues?queue=${encodeURIComponent(id)}`), {
			replace: true,
			reset: false
		});
	}

	const queueOptions = $derived(queues.map((q) => ({ value: q.id, label: `${q.number} ${q.name}` })));

	/* ── Agents ── */

	function failure(err: unknown): string {
		return err instanceof ApiError && err.status !== 500 ? err.message : t('queue_monitor.action_failed');
	}

	async function change(a: MonitorAgent, body: { logged_in?: boolean; on_break?: boolean }, doneKey: string) {
		if (!queue) return;
		try {
			await setMonitorAgent(queue.id, a.extension_id, body);
			toast.success(t(doneKey, { name: a.name }));
			void load();
		} catch (err) {
			toast.error(failure(err));
		}
	}

	async function listen(a: MonitorAgent, mode: Mode) {
		if (!a.call_id) return;
		if ((await listenIn(a.call_id, mode, a.name, a.extension_id)) !== null) void load();
	}

	/* ── Sessions ── */

	const modeOptions = $derived(MODES.map((m) => ({ value: m, label: t(MODE_KEY[m]) })));

	async function setMode(s: MonitorSession, mode: Mode) {
		try {
			await setMonitorMode(s.call_id, mode);
			toast.success(t('queue_monitor.mode_done', { mode: t(MODE_KEY[mode]), name: s.party.name }));
			void load();
		} catch (err) {
			toast.error(failure(err));
		}
	}

	async function stop(s: MonitorSession) {
		const ok = await confirm({
			title: t('queue_monitor.stop_title'),
			message: t('queue_monitor.stop_confirm', { supervisor: s.supervisor.name, name: s.party.name }),
			confirmLabel: t('queue_monitor.stop'),
			confirmIcon: 'call_end',
			danger: true
		});
		if (!ok) return;
		try {
			await endMonitorSession(s.call_id);
			toast.success(t('queue_monitor.stopped', { name: s.party.name }));
			void load();
		} catch (err) {
			toast.error(failure(err));
		}
	}

	const callerColumns = $derived<Column<MonitorCaller>[]>([
		{ id: 'position', label: t('queues.position'), cell: positionCell, class: 'col-nowrap' },
		{ id: 'caller', label: t('queues.caller'), cell: callerCell, primary: true },
		{ id: 'waited', label: t('queues.waited'), cell: waitedCell, class: 'col-nowrap' }
	]);
	const agentColumns = $derived<Column<MonitorAgent>[]>([
		{ id: 'agent', label: t('queues.agent'), cell: agentCell, primary: true },
		{ id: 'state', label: t('queues.state'), cell: stateCell },
		{ id: 'answered', label: t('queues.answered'), cell: answeredCell, align: 'num' },
		{ id: 'actions', label: t('queues.actions'), labelHidden: true, cell: actionsCell, align: 'actions' }
	]);
	const sessionColumns = $derived<Column<MonitorSession>[]>([
		{ id: 'supervisor', label: t('queue_monitor.col_supervisor'), cell: supervisorCell, primary: true },
		{ id: 'party', label: t('queue_monitor.col_party'), cell: partyCell },
		{ id: 'mode', label: t('queue_monitor.col_mode'), cell: modeCell },
		{ id: 'actions', label: t('queues.actions'), labelHidden: true, cell: stopCell, align: 'actions' }
	]);

	function stateOf(a: MonitorAgent): { key: string; tone: string } {
		if (a.state)
			return { key: AGENT_STATE_KEY[a.state as AgentState], tone: AGENT_STATE_TONE[a.state as AgentState] };
		if (a.on_break) return { key: AGENT_STATE_KEY.on_break, tone: AGENT_STATE_TONE.on_break };
		return { key: a.logged_in ? 'queues.logged_in' : 'queues.state_logged_out', tone: 'neutral' };
	}
</script>

{#snippet positionCell(c: MonitorCaller)}{formatNumber(c.position)}{/snippet}
{#snippet callerCell(c: MonitorCaller)}{c.name ||
		c.number ||
		t('queues.caller_hidden')}{#if c.name && c.number}<span class="cell-sub">{c.number}</span
		>{/if}{#if c.priority}<span class="cell-sub">{t('queues.caller_priority')}</span>{/if}{/snippet}
{#snippet waitedCell(c: MonitorCaller)}{formatDuration(
		waitedSeconds(c.waiting_since, now)
	)}{#if c.sla_breached}<span class="cell-sub">{t('queues.caller_sla')}</span>{/if}{/snippet}
{#snippet agentCell(a: MonitorAgent)}{a.name}<span class="cell-sub"
		>{t('queues.number_line', { number: a.number })}</span
	>{#if a.monitor_call_id}<span class="cell-sub">{t('queue_monitor.listened')}</span>{/if}{/snippet}
{#snippet stateCell(a: MonitorAgent)}{@const s = stateOf(a)}<Status
		tone={s.tone}
		label={t(s.key)}
	/>{/snippet}
{#snippet answeredCell(a: MonitorAgent)}{formatNumber(a.answered)}{/snippet}
{#snippet actionsCell(a: MonitorAgent)}
	{#if queue && (queue.may_change_agents || (queue.may_listen && a.call_id))}
		<MenuButton kebab label={t('queue_monitor.actions_for', { name: a.name })}>
			{#if queue.may_listen && a.call_id}
				{#each MODES as m (m)}
					<MenuItem class="act-{m}" icon={MODE_ICON[m]} onselect={() => void listen(a, m)}
						>{t(MODE_ACTION_KEY[m])}</MenuItem
					>
				{/each}
				{#if queue.may_change_agents}<MenuDivider />{/if}
			{/if}
			{#if queue.may_change_agents}
				<MenuItem
					class="act-login"
					icon={a.logged_in ? 'logout' : 'login'}
					onselect={() =>
						void change(
							a,
							{ logged_in: !a.logged_in },
							a.logged_in ? 'queues.agent_logged_out_done' : 'queues.agent_logged_in_done'
						)}>{a.logged_in ? t('queues.log_out') : t('queues.log_in')}</MenuItem
				>
				<MenuItem
					class="act-break"
					icon="pause"
					onselect={() =>
						void change(
							a,
							{ on_break: !a.on_break },
							a.on_break ? 'queue_monitor.break_ended' : 'queue_monitor.break_started'
						)}>{a.on_break ? t('queue_monitor.end_break') : t('queue_monitor.start_break')}</MenuItem
				>
			{/if}
		</MenuButton>
	{/if}
{/snippet}
{#snippet supervisorCell(s: MonitorSession)}{s.supervisor.name}<span class="cell-sub"
		>{s.supervisor.number}</span
	>{/snippet}
{#snippet partyCell(s: MonitorSession)}{s.party.name}<span class="cell-sub"
		>{t('queue_monitor.since', { duration: formatDuration(waitedSeconds(s.started_at, now)) })}</span
	>{/snippet}
{#snippet modeCell(s: MonitorSession)}{#if s.own}<SegmentedFilter
			label={t('queue_monitor.mode_for', { name: s.party.name })}
			options={modeOptions}
			value={s.mode}
			onchange={(m) => void setMode(s, m as Mode)}
		/>{:else}{t(MODE_KEY[s.mode])}{/if}{/snippet}
{#snippet stopCell(s: MonitorSession)}{#if s.own}<Button
			size="sm"
			variant="danger-quiet"
			icon="call_end"
			onclick={() => void stop(s)}>{t('queue_monitor.stop_menu')}</Button
		>{/if}{/snippet}

<div class="page page-wide queue-monitor-page">
	<div class="page-head">
		<h1>{entryTitle(session.nav, 'supervisor', 'live', t('server.nav.queue_monitor'))}</h1>
		{#if canEditQueues && queue}
			<div class="page-actions">
				<Button class="act-supervisors" icon={ICONS.user} onclick={() => (editingSupervisors = true)}
					>{t('queue_monitor.supervisors')}</Button
				>
			</div>
		{/if}
		<LiveStatus />
	</div>
	<EntryTabs area="supervisor" entry="live" />

	{#if listLoading}
		<p role="status">{t('queue_monitor.loading')}</p>
	{:else if listError}
		<Notice tone="danger" role="alert" message={listError} />
		<Button onclick={() => void loadList()}>{t('errors.try_again')}</Button>
	{:else if !queues.length}
		<p class="qm-empty">{t('queue_monitor.empty')}</p>
	{:else}
		<div class="qm-pick">
			<label for="qm-queue">{t('queue_monitor.queue')}</label>
			<Select
				id="qm-queue"
				class="qm-queue"
				width="host"
				options={queueOptions}
				value={selected}
				onchange={(e) => choose(e.currentTarget.value)}
			/>
		</div>

		{#if loadError && !queue}
			<Notice tone="danger" role="alert" message={loadError} />
			<Button onclick={() => void load()}>{t('errors.try_again')}</Button>
		{:else if queue}
			{#if !queue.live}
				<Notice tone="info" message={t('queues.live_off')} />
			{:else}
				<div class="qm-numbers">
					{#if queue.waiting > 0}
						<p class="qm-headline">
							{t(pluralKey('queue_monitor.waiting_one', 'queue_monitor.waiting_other', queue.waiting), {
								count: formatNumber(queue.waiting),
								duration: formatDuration(waitedSeconds(queue.longest_waiting_since, now))
							})}
						</p>
					{/if}
					<p>
						{queue.service_level_percent !== null
							? t('queue_monitor.day_sla', {
									answered: formatNumber(queue.answered),
									abandoned: formatNumber(queue.abandoned),
									percent: formatNumber(queue.service_level_percent)
								})
							: t('queue_monitor.day', {
									answered: formatNumber(queue.answered),
									abandoned: formatNumber(queue.abandoned)
								})}
					</p>
				</div>
				<section class="section qm-section" aria-labelledby="qm-callers">
					<h2 id="qm-callers">{t('queues.callers_title')}</h2>
					<Table
						rows={queue.callers}
						columns={callerColumns}
						key={(c) => String(c.position)}
						label={t('queues.callers_title')}
						emptyText={t('queues.live_nobody')}
					/>
				</section>
			{/if}
			<section class="section qm-section" aria-labelledby="qm-agents">
				<h2 id="qm-agents">{t('queues.agents_title')}</h2>
				<Table
					rows={queue.agents}
					columns={agentColumns}
					key={(a) => a.extension_id}
					label={t('queues.agents_title')}
					{loading}
					loadingText={t('queue_monitor.loading')}
					emptyText={t('queues.no_agents_yet')}
				/>
			</section>
			{#if sessions.length}
				<section class="section qm-section" aria-labelledby="qm-sessions">
					<h2 id="qm-sessions">{t('queue_monitor.sessions_title')}</h2>
					<Table
						rows={sessions}
						columns={sessionColumns}
						key={(s) => s.call_id}
						label={t('queue_monitor.sessions_title')}
						emptyText={t('queue_monitor.no_sessions')}
					/>
				</section>
			{/if}
		{:else}
			<p role="status">{t('queue_monitor.loading')}</p>
		{/if}
	{/if}
</div>

{#if editingSupervisors && queue}
	<SupervisorsDialog queueId={queue.id} queueName={queue.name} onclose={() => (editingSupervisors = false)} />
{/if}

<style>
	.qm-pick {
		display: flex;
		flex-direction: column;
		gap: var(--space-2);
		margin-bottom: var(--space-4);
		max-width: var(--measure);
	}
	.qm-pick label {
		font-weight: 600;
	}
	.qm-numbers p {
		margin: 0 0 var(--space-2);
	}
	.qm-headline {
		font-size: var(--text-lg);
		font-weight: 600;
	}
	.qm-section h2 {
		margin: var(--space-4) 0 var(--space-2);
		font-size: var(--text-md);
	}
	.qm-section :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.qm-empty {
		color: var(--text-muted);
	}
</style>
