<!--
  Statuses (/statuses, presence.view): the extensions of the departments
  the permission reaches, with their status, message and end, and busy
  while on a call (GET /api/statuses, every 15 seconds while the tab
  shows). A filter by status lives in the address. An account that may
  read others' rules (status.edit, extension.view or extension.edit)
  opens an extension's page with a click.
-->
<script lang="ts">
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { STATUSES, listStatuses, type ExtensionStatus, type StatusValue } from '#lib/api/forwarding.ts';
	import { STATUS_KEY, mayOpenOthers, statusLabel, statusMark } from '#lib/forwarding/forwarding.ts';
	import { formatDateTime } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can, session } from '#lib/state/session.svelte.ts';
	import { poll } from '#lib/state/live.ts';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import Pagination from '#lib/ui/Pagination.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Toolbar from '#lib/ui/Toolbar.svelte';
	import type { Column } from '#lib/ui/table.ts';

	const PAGE_SIZE = 100;
	const allowed = $derived(can('presence.view') && session.nav.some((a) => a.id === 'supervisor'));
	const opens = mayOpenOthers(can);

	const filter = $derived((page.url.searchParams.get('status') ?? '') as StatusValue | '');
	const pageNo = $derived(Math.max(1, Number(page.url.searchParams.get('page')) || 1));

	function show(status: string, p: number) {
		const q = [status ? `status=${encodeURIComponent(status)}` : '', p > 1 ? `page=${p}` : '']
			.filter(Boolean)
			.join('&');
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/supervisor/live/statuses${q ? `?${q}` : ''}`), { replace: true, reset: false });
	}

	let rows = $state.raw<ExtensionStatus[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		try {
			const res = await listStatuses({ status: filter, limit: PAGE_SIZE, offset: (pageNo - 1) * PAGE_SIZE });
			if (gen !== generation) return;
			rows = res.items;
			total = res.total;
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof Error && err.message ? err.message : t('forwarding.list_failed');
			throw err;
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		if (!allowed) return;
		void filter;
		void pageNo;
		loading = true;
		return poll(load, { every: 15_000 });
	});

	const filterOptions = $derived([
		{ value: '', label: t('forwarding.filter_any') },
		...STATUSES.map((s) => ({ value: s, label: t(STATUS_KEY[s]) }))
	]);

	function open(x: ExtensionStatus) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/supervisor/live/statuses/${encodeURIComponent(x.extension_id)}`));
	}

	const columns = $derived<Column<ExtensionStatus>[]>([
		{
			id: 'extension',
			label: t('forwarding.col_extension'),
			cell: extensionCell,
			primary: true,
			minWidth: '12rem'
		},
		{ id: 'status', label: t('forwarding.col_status'), cell: statusCell, class: 'col-nowrap' },
		{ id: 'message', label: t('forwarding.col_message'), cell: messageCell, minWidth: '12rem' },
		{ id: 'until', label: t('forwarding.col_until'), cell: untilCell, class: 'col-nowrap' }
	]);
</script>

{#snippet extensionCell(x: ExtensionStatus)}{t('forwarding.extension_option', {
		number: x.number,
		name: x.name
	})}{/snippet}
{#snippet statusCell(x: ExtensionStatus)}{@const m = statusMark(x)}<Status
		tone={m.tone}
		label={m.busy ? t('forwarding.busy_now') : statusLabel(x.status, x.names, t)}
	/>{/snippet}
{#snippet messageCell(x: ExtensionStatus)}{#if x.message}{x.message}{:else}<Empty />{/if}{/snippet}
{#snippet untilCell(x: ExtensionStatus)}{#if x.until}{formatDateTime(x.until)}{:else}<Empty />{/if}{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide statuses-page">
		<div class="page-head">
			<h1>{entryTitle(session.nav, 'supervisor', 'live', t('server.nav.statuses'))}</h1>
		</div>
		<EntryTabs area="supervisor" entry="live" />
		<section class="section" aria-labelledby="statuses-title">
			<h2 id="statuses-title" class="sr-only">{t('server.nav.statuses')}</h2>
			<Toolbar>
				<Select
					class="status-filter"
					aria-label={t('forwarding.filter')}
					options={filterOptions}
					value={filter}
					onchange={(e) => show(e.currentTarget.value, 1)}
				/>
			</Toolbar>
			{#if !loading && !loadError}
				<div aria-live="polite">
					<CountLine
						text={t(pluralKey('forwarding.count_one', 'forwarding.count_other', total))}
						values={{ count: total }}
					/>
				</div>
			{/if}
			<div class="statuses-table">
				<Table
					{rows}
					{columns}
					key={(x) => x.extension_id}
					label={t('server.nav.statuses')}
					onrowclick={opens ? open : undefined}
					loading={loading && !rows.length}
					loadingText={t('forwarding.loading')}
					error={loadError}
					onretry={() => void load().catch(() => {})}
					emptyText={filter ? t('forwarding.list_none_match') : t('forwarding.list_empty')}
				/>
			</div>
			{#if total > PAGE_SIZE}
				<Pagination
					page={pageNo}
					{total}
					pageSize={PAGE_SIZE}
					label={t('forwarding.pages')}
					onchange={(p) => show(filter, p)}
				/>
			{/if}
		</section>
	</div>
{/if}

<style>
	.statuses-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
