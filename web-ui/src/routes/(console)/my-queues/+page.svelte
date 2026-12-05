<!--
  My queues (/my-queues, every signed-in person): the queues one's own
  extension is an agent of, with one's login and state in each and how many
  callers wait. A switch per queue logs in or out; Log into all and Log out
  of all do it for every queue; Take a break holds back every queue's calls
  until End break. Without an extension the page says so.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		getMyAgent,
		listMyQueues,
		setMyAgent,
		setMyQueue,
		type MyAgent,
		type MyQueue
	} from '#lib/api/queues.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { AGENT_STATE_KEY, AGENT_STATE_TONE } from '#lib/queues/queues.ts';
	import { poll } from '#lib/state/live.ts';
	import Button from '#lib/ui/Button.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Switch from '#lib/ui/Switch.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';

	let rows = $state.raw<MyQueue[]>([]);
	let agent = $state.raw<MyAgent | null>(null);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let noExtension = $state(false);
	let busy = $state(false);

	async function load() {
		try {
			const [list, me] = await Promise.all([listMyQueues(), getMyAgent()]);
			rows = list.items;
			agent = me;
			noExtension = false;
			loadError = null;
		} catch (err) {
			if (err instanceof ApiError && err.code === 'queue_no_extension') {
				noExtension = true;
				loadError = null;
			} else {
				loadError = err instanceof Error && err.message ? err.message : t('queues.mine_failed');
			}
		} finally {
			loading = false;
		}
	}

	$effect(() => untrack(() => poll(load, { every: 5000 })));

	async function toggle(q: MyQueue, on: boolean) {
		try {
			await setMyQueue(q.queue_id, on);
			toast.success(t(on ? 'queues.you_logged_in' : 'queues.you_logged_out', { name: q.name }));
		} catch (err) {
			toast.error(err instanceof Error && err.message ? err.message : t('queues.action_failed'));
		}
		void load();
	}

	async function change(body: { on_break?: boolean; logged_in?: boolean }, done: string) {
		busy = true;
		try {
			agent = await setMyAgent(body);
			toast.success(t(done));
		} catch (err) {
			toast.error(err instanceof Error && err.message ? err.message : t('queues.action_failed'));
		} finally {
			busy = false;
		}
		void load();
	}

	const columns = $derived<Column<MyQueue>[]>([
		{ id: 'queue', label: t('queues.queue'), cell: queueCell, primary: true },
		{ id: 'state', label: t('queues.state'), cell: stateCell },
		{ id: 'waiting', label: t('queues.waiting'), cell: waitingCell, class: 'col-nowrap' },
		{ id: 'login', label: t('queues.logged_in'), cell: loginCell, align: 'actions' as const }
	]);
</script>

{#snippet queueCell(q: MyQueue)}{q.name}<span class="cell-sub"
		>{t('queues.number_line', { number: q.number })}</span
	>{/snippet}
{#snippet stateCell(q: MyQueue)}{#if q.state}<Status
			tone={AGENT_STATE_TONE[q.state]}
			label={t(AGENT_STATE_KEY[q.state])}
		/>{:else}<Status
			tone="neutral"
			label={t(q.logged_in ? 'queues.logged_in' : 'queues.state_logged_out')}
		/>{/if}{/snippet}
{#snippet waitingCell(q: MyQueue)}{#if q.waiting !== null}{formatNumber(q.waiting)}{/if}{/snippet}
{#snippet loginCell(q: MyQueue)}<Switch
		label={t('queues.logged_in_to', { name: q.name })}
		checked={q.logged_in}
		onchange={(e) => void toggle(q, e.currentTarget.checked)}
	/>{/snippet}

<div class="page page-wide my-queues-page">
	<div class="page-head">
		<h1>{t('server.nav.my_queues')}</h1>
		{#if agent && rows.length}
			<div class="page-actions">
				{#if agent.on_break}
					<Button
						class="end-break"
						variant="primary"
						icon={ICONS.start}
						{busy}
						onclick={() => void change({ on_break: false }, 'queues.break_ended')}
						>{t('queues.end_break')}</Button
					>
				{:else}
					<Button
						class="take-break"
						variant="primary"
						icon={ICONS.stop}
						{busy}
						onclick={() => void change({ on_break: true }, 'queues.break_started')}
						>{t('queues.take_break')}</Button
					>
				{/if}
			</div>
		{/if}
		<p class="page-description">{t('queues.mine_description')}</p>
	</div>

	<section class="section" aria-labelledby="my-queues-title">
		<h2 id="my-queues-title" class="sr-only">{t('server.nav.my_queues')}</h2>
		{#if noExtension}
			<Notice tone="info" message={t('api_errors.queue_no_extension')} />
		{:else}
			{#if agent}
				<p class="summary" aria-live="polite">
					{t('queues.mine_summary', {
						in: formatNumber(agent.logged_in_queues),
						total: formatNumber(agent.queues)
					})}
					{#if agent.on_break && agent.break_started_at}
						{t('queues.on_break_since')} <Time value={agent.break_started_at} />
					{/if}
				</p>
			{/if}
			<div class="my-queues-table">
				<Table
					{rows}
					{columns}
					key={(q) => q.queue_id}
					label={t('server.nav.my_queues')}
					loading={loading && !rows.length}
					loadingText={t('queues.loading')}
					error={loadError}
					onretry={() => void load()}
					emptyText={t('queues.mine_empty')}
				/>
			</div>
			{#if rows.length}
				<div class="all-actions">
					<Button
						class="login-all"
						icon="login"
						disabled={busy}
						onclick={() => void change({ logged_in: true }, 'queues.all_logged_in')}
						>{t('queues.log_in_all')}</Button
					>
					<Button
						class="logout-all"
						icon="logout"
						disabled={busy}
						onclick={() => void change({ logged_in: false }, 'queues.all_logged_out')}
						>{t('queues.log_out_all')}</Button
					>
				</div>
				<p class="section-note">{t('queues.codes_note')}</p>
			{/if}
		{/if}
	</section>
</div>

<style>
	.summary {
		margin: 0 0 var(--space-3);
	}
	.my-queues-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.my-queues-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
	.all-actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		margin-top: var(--space-3);
	}
</style>
