<!--
  Live calls (/calls/live, call.view): the calls up now, who talks to
  whom, on which trunk, since when. The list loads from GET /api/calls/live
  and then follows the console's live events (lib/calls/live.ts,
  docs/live-events.md) without a reload; "resync" and a change of the link
  to Asterisk load it again. While live updates are paused the list stays
  as it is, says that changes wait, and the call timers stand still.

  End call (call.control) asks first and ends the call for every side
  (POST /api/calls/{id}/hangup). The server decides which calls a person
  may end; a refusal says why in a toast. Listen, Whisper and Barge in
  (call.listen, docs/supervisor.md) ring the person's own phone, which
  then joins an answered call; never an emergency call.
-->
<script lang="ts">
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import { untrack } from 'svelte';
	import { hangUpCall, liveCalls, type LiveCall } from '#lib/api/calls.ts';
	import { ApiError } from '#lib/api/client.ts';
	import {
		applyEvent,
		isCallEvent,
		mapOf,
		ordered,
		runningSeconds,
		sideText,
		stateOf
	} from '#lib/calls/live.ts';
	import { textDir } from '#lib/calls/calllog.ts';
	import { formatClock } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { onConsoleEvents } from '#lib/shell/live-events.svelte.ts';
	import { HeldPushes } from '#lib/state/held-pushes.svelte.ts';
	import { liveUpdates, markUpdated } from '#lib/state/live-updates.svelte.ts';
	import { can, canWrite, session } from '#lib/state/session.svelte.ts';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import LiveStatus from '#lib/ui/LiveStatus.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import NewEntries from '#lib/ui/NewEntries.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import Toolbar from '#lib/ui/Toolbar.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import { MODES } from '#lib/api/supervisor.ts';
	import { MODE_ACTION_KEY, MODE_ICON } from '#lib/supervisor/forms.ts';
	import { listenIn } from '#lib/supervisor/listen.ts';
	import MenuDivider from '#lib/ui/MenuDivider.svelte';

	const allowed = can('call.view');
	const canEnd = canWrite('call.control');
	const canListen = can('call.listen');
	const mayListen = (c: LiveCall) => canListen && c.state === 'talking' && !c.emergency;

	let calls = $state.raw<Map<string, LiveCall>>(new Map());
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		const from = held.begin();
		try {
			const page = await liveCalls();
			if (gen !== generation) return;
			calls = mapOf(page.items);
			loadError = null;
			markUpdated();
			held.loaded(from);
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status !== 500 ? err.message : t('live_calls.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	// While paused, a change only says that it waits; showing it loads the list
	const held = new HeldPushes(load);

	$effect(() => {
		if (!allowed) return;
		untrack(() => void load());
		return onConsoleEvents((e) => {
			if (!isCallEvent(e)) return;
			if (liveUpdates.paused) {
				held.push();
				return;
			}
			const applied = applyEvent(calls, e);
			if (applied.kind === 'resync') void load();
			else if (applied.kind === 'changed') {
				calls = applied.calls;
				markUpdated();
			}
		});
	});

	/* ── The timers: a second's tick, standing still while paused ── */

	let now = $state(Date.now());
	$effect(() => {
		if (liveUpdates.paused) return;
		now = Date.now();
		const timer = setInterval(() => (now = Date.now()), 1000);
		return () => clearInterval(timer);
	});

	/* ── Search, in the browser: the list is what is up now ── */

	let query = $state('');
	const list = $derived(ordered(calls));
	const shown = $derived.by(() => {
		const q = query.trim().toLowerCase();
		if (!q) return list;
		return list.filter((c) =>
			[
				c.from.name,
				c.from.extension,
				c.from.number,
				c.to.name,
				c.to.extension,
				c.to.number,
				c.trunk_name
			].some((s) => s.toLowerCase().includes(q))
		);
	});

	/* ── End a call ── */

	let ending = $state<string | null>(null);
	let tableBox = $state<HTMLElement | null>(null);

	async function end(c: LiveCall) {
		const from = sideText(c.from).name || t('calls.anonymous');
		const to = sideText(c.answered_by ?? c.to).name;
		const ok = await confirm({
			title: t('live_calls.end_title'),
			message: t('live_calls.end_message', { from, to }),
			confirmLabel: t('live_calls.end_confirm'),
			confirmIcon: ICONS.stop,
			danger: true
		});
		if (!ok) return;
		ending = c.id;
		try {
			await hangUpCall(c.id);
			toast.success(t('live_calls.ended', { from, to }));
		} catch (err) {
			toast.error(err instanceof ApiError && err.status !== 500 ? err.message : t('live_calls.end_failed'));
		} finally {
			ending = null;
		}
	}

	const columns = $derived<Column<LiveCall>[]>([
		{ id: 'from', label: t('live_calls.col_from'), cell: fromCell, primary: true, minWidth: '9rem' },
		{ id: 'to', label: t('live_calls.col_to'), cell: toCell, minWidth: '9rem' },
		{ id: 'state', label: t('live_calls.col_state'), cell: stateCell },
		{ id: 'trunk', label: t('live_calls.col_trunk'), cell: trunkCell },
		{ id: 'since', label: t('live_calls.col_since'), cell: sinceCell, class: 'col-nowrap' },
		{
			id: 'running',
			label: t('live_calls.col_running'),
			cell: runningCell,
			align: 'num',
			class: 'col-nowrap'
		},
		...(canEnd || canListen
			? [
					{
						id: 'actions',
						label: t('live_calls.col_actions'),
						labelHidden: true,
						cell: actionsCell,
						align: 'actions' as const
					}
				]
			: [])
	]);
</script>

{#snippet side(p: { name: string; extension: string; number: string })}{#if sideText(p).name}<bdi
			dir={textDir(sideText(p).name)}>{sideText(p).name}</bdi
		>{:else}{t('calls.anonymous')}{/if}{#if sideText(p).detail}<span class="cell-sub"
			><bdi dir="ltr">{sideText(p).detail}</bdi></span
		>{/if}{/snippet}
{#snippet fromCell(c: LiveCall)}{@render side(c.from)}{/snippet}
{#snippet toCell(c: LiveCall)}{@render side(
		c.answered_by && c.answered_by.name ? c.answered_by : c.to
	)}{/snippet}
{#snippet stateCell(c: LiveCall)}<Status tone={stateOf(c).tone} label={t(stateOf(c).key)} />{/snippet}
{#snippet trunkCell(c: LiveCall)}{#if c.trunk_name || c.trunk_id}{c.trunk_name || c.trunk_id}{:else}<Empty
			word={t('live_calls.internal')}
		/>{/if}{/snippet}
{#snippet sinceCell(c: LiveCall)}<Time
		value={c.answered_at ?? c.started_at}
		kind="time"
		seconds
		relative={false}
	/>{/snippet}
{#snippet runningCell(c: LiveCall)}<bdi class="timer" dir="ltr">{formatClock(runningSeconds(c, now))}</bdi
	>{/snippet}
{#snippet actionsCell(c: LiveCall)}
	{#if canEnd || mayListen(c)}<MenuButton
			label={t('live_calls.actions_for', { name: sideText(c.from).name || t('calls.anonymous') })}
			kebab
		>
			{#if mayListen(c)}
				{#each MODES as m (m)}
					<MenuItem
						class="act-{m}"
						icon={MODE_ICON[m]}
						onselect={() => void listenIn(c.id, m, sideText(c.answered_by ?? c.to).name)}
						>{t(MODE_ACTION_KEY[m])}</MenuItem
					>
				{/each}
				{#if canEnd}<MenuDivider />{/if}
			{/if}
			{#if canEnd}
				<MenuItem icon={ICONS.stop} danger disabled={ending === c.id} onselect={() => void end(c)}
					>{t('live_calls.end')}</MenuItem
				>
			{/if}
		</MenuButton>{/if}
{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide live-calls-page">
		<div class="page-head">
			<h1>{entryTitle(session.nav, 'supervisor', 'live', t('server.nav.live_calls'))}</h1>
			<LiveStatus />
		</div>
		<EntryTabs area="supervisor" entry="live" />

		<section class="section" aria-labelledby="live-title">
			<h2 id="live-title" class="sr-only">{t('server.nav.live_calls')}</h2>
			<Toolbar>
				{#snippet search()}
					<SearchField label={t('live_calls.search')} bind:value={query} small />
				{/snippet}
			</Toolbar>
			{#if !loading && !loadError}
				<div class="list-count" aria-live="polite">
					<CountLine
						text={t(pluralKey('live_calls.count_one', 'live_calls.count_other', list.length))}
						values={{ count: list.length }}
					/>
				</div>
			{/if}
			<NewEntries {held} focus={() => tableBox} />
			<div class="live-table" bind:this={tableBox}>
				<Table
					rows={shown}
					{columns}
					key={(c) => c.id}
					label={t('server.nav.live_calls')}
					loading={loading && !list.length}
					loadingText={t('live_calls.loading')}
					error={loadError}
					onretry={() => void load()}
					emptyText={query.trim() ? t('live_calls.none_match') : t('live_calls.empty')}
					virtualThreshold={100}
					scrollX
				/>
			</div>
		</section>
	</div>
{/if}

<style>
	.list-count {
		margin: 0;
	}
	.live-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.live-table :global(td.col-nowrap),
	.live-table :global(th.col-nowrap) {
		white-space: nowrap;
	}
	.timer {
		font-variant-numeric: tabular-nums;
	}
</style>
