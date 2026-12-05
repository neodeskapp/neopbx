<!--
  Audit log (/audit, audit.view): who changed what, newest first. A system
  role sees every entry, anyone else the entries of the departments
  audit.view reaches (the server decides). Filters: the area of the
  action, the days, and an actor or target that a link brought (the
  account's page links to its entries). They live in the address
  (lib/people/people.ts auditViewFromParams). A click on an entry opens it
  in a sheet with every detail the server stored; secrets come as
  "[redacted]".
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { listAudit, type AuditEntry } from '#lib/api/audit.ts';
	import { ApiError } from '#lib/api/client.ts';
	import { dayStart, shiftDay } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { AUDIT_AREA_KEY, TARGET_KEY, VIA_KEY } from '#lib/people/labels.ts';
	import {
		auditArea,
		auditViewFromParams,
		auditViewSearch,
		detailRows,
		type AuditView
	} from '#lib/people/people.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Pagination from '#lib/ui/Pagination.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import Toolbar from '#lib/ui/Toolbar.svelte';
	import ValueCopy from '#lib/ui/ValueCopy.svelte';
	import type { Column } from '#lib/ui/table.ts';

	const PAGE_SIZE = 50;
	const allowed = can('audit.view');

	const view = $derived(auditViewFromParams(page.url.searchParams));

	function show(next: AuditView) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/audit${auditViewSearch(next)}`), { reset: false });
	}

	let rows = $state.raw<AuditEntry[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		const v = view;
		loading = true;
		try {
			const from = v.from ? dayStart(v.from)?.toISOString() : undefined;
			const to = v.to ? dayStart(shiftDay(v.to, 1))?.toISOString() : undefined;
			const result = await listAudit({
				action: v.area ? `${v.area}.` : undefined,
				actor_id: v.actor || undefined,
				target_type: v.targetType || undefined,
				target_id: v.targetId || undefined,
				from,
				to,
				limit: PAGE_SIZE,
				offset: (v.page - 1) * PAGE_SIZE
			});
			if (gen !== generation) return;
			rows = result.items;
			total = result.total;
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status !== 500 ? err.message : t('audit.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		if (!allowed) return;
		void view;
		untrack(() => void load());
	});

	const filtered = $derived(
		!!(view.area || view.actor || view.targetType || view.targetId || view.from || view.to)
	);

	const areaOptions = $derived([
		{ value: '', label: t('audit.area_any') },
		...Object.entries(AUDIT_AREA_KEY).map(([value, key]) => ({ value, label: t(key) }))
	]);

	let open = $state.raw<AuditEntry | null>(null);

	const areaLabel = (action: string) => {
		const key = AUDIT_AREA_KEY[auditArea(action)];
		return key ? t(key) : auditArea(action);
	};

	const targetLabel = (type: string) => (TARGET_KEY[type] ? t(TARGET_KEY[type] ?? '') : type);

	const columns = $derived<Column<AuditEntry>[]>([
		{ id: 'at', label: t('audit.col_time'), cell: atCell, primary: true, class: 'col-nowrap' },
		{ id: 'who', label: t('audit.col_who'), cell: whoCell, minWidth: '10rem' },
		{ id: 'action', label: t('audit.col_action'), cell: actionCell },
		{ id: 'target', label: t('audit.col_target'), cell: targetCell },
		{ id: 'via', label: t('audit.col_via'), cell: viaCell, class: 'col-nowrap' }
	]);

	const facts = $derived(
		open
			? [
					{ label: t('audit.col_time'), value: timeFact },
					{ label: t('audit.col_who'), value: open.actor_name, empty: t('audit.nobody') },
					...(open.impersonator_name
						? [{ label: t('audit.impersonator'), value: open.impersonator_name }]
						: []),
					{ label: t('audit.col_via'), value: t(VIA_KEY[open.via] ?? open.via) },
					{ label: t('audit.address'), value: open.ip },
					{ label: t('audit.col_action'), value: actionFact },
					{
						label: t('audit.col_target'),
						value: open.target_type ? `${targetLabel(open.target_type)} ${open.target_id}` : ''
					}
				]
			: []
	);
	const details = $derived(
		open ? detailRows(open.details).map((d) => ({ label: d.name, value: d.value })) : []
	);
</script>

{#snippet atCell(e: AuditEntry)}<Time value={e.at} seconds />{/snippet}
{#snippet whoCell(e: AuditEntry)}{#if e.actor_name}{e.actor_name}{:else}<Empty
			word={t('audit.nobody')}
		/>{/if}{#if e.impersonator_name}<span class="cell-sub"
			>{t('audit.as_by', { admin: e.impersonator_name })}</span
		>{/if}{/snippet}
{#snippet actionCell(e: AuditEntry)}{areaLabel(e.action)}<span class="cell-sub">{e.action}</span>{/snippet}
{#snippet targetCell(e: AuditEntry)}{#if e.target_type}{targetLabel(e.target_type)}<span class="cell-sub"
			>{e.target_id}</span
		>{:else}<Empty />{/if}{/snippet}
{#snippet viaCell(e: AuditEntry)}{t(VIA_KEY[e.via] ?? e.via)}{/snippet}
{#snippet timeFact()}{#if open}<Time value={open.at} relative={false} seconds />{/if}{/snippet}
{#snippet actionFact()}{#if open}<ValueCopy
			value={open.action}
			label={t('audit.col_action')}
		/>{/if}{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide audit-page">
		<div class="page-head">
			<h1>{t('server.nav.audit')}</h1>
			<p class="page-description">{t('audit.description')}</p>
		</div>

		<section class="section" aria-labelledby="audit-title">
			<h2 id="audit-title" class="sr-only">{t('server.nav.audit')}</h2>
			<Toolbar class="audit-filters">
				<Select
					class="area-filter"
					aria-label={t('audit.area')}
					options={areaOptions}
					value={view.area}
					onchange={(e) => show({ ...view, area: e.currentTarget.value, page: 1 })}
				/>
				<label class="day-filter">
					<span>{t('audit.from')}</span>
					<Input
						type="date"
						small
						value={view.from}
						onchange={(e) => show({ ...view, from: e.currentTarget.value, page: 1 })}
					/>
				</label>
				<label class="day-filter">
					<span>{t('audit.to')}</span>
					<Input
						type="date"
						small
						value={view.to}
						onchange={(e) => show({ ...view, to: e.currentTarget.value, page: 1 })}
					/>
				</label>
				{#if filtered}
					<Button
						class="clear-filters"
						size="sm"
						variant="ghost"
						onclick={() =>
							show({ area: '', actor: '', targetType: '', targetId: '', from: '', to: '', page: 1 })}
						>{t('audit.filters_clear')}</Button
					>
				{/if}
			</Toolbar>
			{#if view.actor || view.targetId}
				<p class="scope-line">
					{view.actor
						? t('audit.only_actor', { id: view.actor })
						: t('audit.only_target', { type: targetLabel(view.targetType), id: view.targetId })}
				</p>
			{/if}
			{#if !loading && !loadError}
				<div class="list-count" aria-live="polite">
					<CountLine
						text={t(pluralKey('audit.count_one', 'audit.count_other', total))}
						values={{ count: total }}
					/>
				</div>
			{/if}
			<div class="audit-table">
				<Table
					{rows}
					{columns}
					key={(e) => e.id}
					label={t('server.nav.audit')}
					onrowclick={(e) => (open = e)}
					loading={loading && !rows.length}
					loadingText={t('audit.loading')}
					error={loadError}
					onretry={() => void load()}
					emptyText={filtered ? t('audit.none_match') : t('audit.empty')}
				/>
			</div>
			{#if total > PAGE_SIZE}
				<Pagination
					page={view.page}
					{total}
					pageSize={PAGE_SIZE}
					label={t('audit.pages')}
					onchange={(p) => show({ ...view, page: p })}
				/>
			{/if}
		</section>
	</div>

	{#if open}
		<Sheet
			class="audit-entry-sheet"
			title={areaLabel(open.action)}
			subtitle={open.action}
			onclose={() => (open = null)}
		>
			<section aria-labelledby="audit-entry-facts">
				<h3 id="audit-entry-facts" class="sr-only">{t('audit.entry')}</h3>
				<Facts items={facts} />
			</section>
			<section class="details" aria-labelledby="audit-entry-details">
				<h3 id="audit-entry-details">{t('audit.details')}</h3>
				{#if details.length}<Facts items={details} />{:else}<p class="note">{t('audit.no_details')}</p>{/if}
			</section>
			{#snippet footer()}
				<Button onclick={() => (open = null)}>{t('common.close')}</Button>
			{/snippet}
		</Sheet>
	{/if}
{/if}

<style>
	.list-count,
	.scope-line {
		margin: 0;
	}
	.scope-line {
		color: var(--text-muted);
	}
	.day-filter {
		display: inline-flex;
		align-items: center;
		gap: var(--space-2);
		color: var(--text-muted);
	}
	.audit-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.audit-table :global(td.col-nowrap),
	.audit-table :global(th.col-nowrap) {
		white-space: nowrap;
	}
	.details {
		margin-block-start: var(--space-5);
	}
	.details h3 {
		margin: 0 0 var(--space-2);
	}
	.note {
		margin: 0;
		color: var(--text-muted);
	}
</style>
