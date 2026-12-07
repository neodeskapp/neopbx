<!--
  Numbers (/numbers, number.view): the numbers from outside (DIDs), each
  on a trunk, owned by a department, with where its calls go. Search, the
  trunk and the department filters and the page are in the address
  (?q=&trunk=&department=&page=), so a department's numbers are a link
  of their own. The server filters and pages (GET /api/dids). Add numbers
  (number.edit) opens the sheet for one number or a range; the row menu
  changes and deletes a number. A department role sees and changes its
  departments' numbers.
-->
<script lang="ts">
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import {
		deleteDID,
		listDIDs,
		listDestinations,
		listTrunks,
		type DID,
		type DestinationOption,
		type Trunk
	} from '#lib/api/trunks.ts';
	import { destinationParts } from '#lib/callrules/callrules.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can, canWrite, session } from '#lib/state/session.svelte.ts';
	import { numberViewFromParams, numberViewSearch, type NumberView } from '#lib/trunks/trunks.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuDivider from '#lib/ui/MenuDivider.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Pagination from '#lib/ui/Pagination.svelte';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Toolbar from '#lib/ui/Toolbar.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import DIDSheet from './DIDSheet.svelte';

	const PAGE_SIZE = 50;

	const allowed = can('number.view');
	const canEdit = canWrite('number.edit');

	const view = $derived(numberViewFromParams(page.url.searchParams));
	let searchInput = $state(untrack(() => view.q));

	function show(next: NumberView, push = true) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/admin/incoming-calls${numberViewSearch(next)}`), { replace: !push, reset: false });
	}

	$effect(() => {
		const q = searchInput.trim();
		if (q === untrack(() => view.q)) return;
		const timer = setTimeout(() => show({ ...untrack(() => view), q, page: 1 }, false), 250);
		return () => clearTimeout(timer);
	});
	$effect(() => {
		const q = view.q;
		untrack(() => {
			if (q !== searchInput.trim()) searchInput = q;
		});
	});

	let rows = $state.raw<DID[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		const v = view;
		loading = true;
		try {
			const result = await listDIDs({
				q: v.q || undefined,
				trunk_id: v.trunk || undefined,
				department_id: v.department || undefined,
				limit: PAGE_SIZE,
				offset: (v.page - 1) * PAGE_SIZE
			});
			if (gen !== generation) return;
			rows = result.items;
			total = result.total;
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('numbers.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		if (!allowed) return;
		void view;
		untrack(() => void load());
	});

	let trunks = $state.raw<Trunk[]>([]);
	let departments = $state.raw<Department[]>([]);
	let destinations = $state.raw<DestinationOption[]>([]);
	$effect(() => {
		if (!allowed) return;
		const ctrl = new AbortController();
		if (can('trunk.view'))
			listTrunks(ctrl.signal).then(
				(p) => (trunks = p.items),
				() => (trunks = [])
			);
		if (can('department.view'))
			allDepartments(ctrl.signal).then(
				(list) => (departments = list),
				() => (departments = [])
			);
		listDestinations({}, ctrl.signal).then(
			(list) => (destinations = list),
			() => (destinations = [])
		);
		return () => ctrl.abort();
	});

	const filtered = $derived(!!(view.q || view.trunk || view.department));
	const trunkName = (id: string) => trunks.find((x) => x.id === id)?.name ?? '';
	const deptName = (id: string) => departments.find((x) => x.id === id)?.name ?? '';

	let editing = $state<{ did: DID | null } | null>(null);

	async function remove(d: DID) {
		const ok = await confirm({
			title: t('numbers.delete_title'),
			message: t('numbers.delete_confirm', { number: d.number }),
			confirmLabel: t('numbers.delete'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await deleteDID(d.id);
			toast.success(t('numbers.deleted_done', { number: d.number }));
			void load();
		} catch (err) {
			toast.error(err instanceof Error && err.message ? err.message : t('numbers.action_failed'));
		}
	}

	const columns = $derived<Column<DID>[]>([
		{ id: 'number', label: t('numbers.number'), cell: numberCell, primary: true, minWidth: '11rem' },
		{ id: 'trunk', label: t('numbers.trunk'), cell: trunkCell },
		...(departments.length > 1
			? [{ id: 'department', label: t('numbers.department'), cell: deptCell } as Column<DID>]
			: []),
		{ id: 'destination', label: t('numbers.destination'), cell: destCell, minWidth: '12rem' },
		...(canEdit
			? [
					{
						id: 'actions',
						label: t('numbers.actions'),
						labelHidden: true,
						cell: actionsCell,
						align: 'actions'
					} as Column<DID>
				]
			: [])
	]);
</script>

{#snippet numberCell(d: DID)}
	<span class="num">{d.number}</span>
	{#if d.name}<span class="cell-sub">{d.name}</span>{/if}
{/snippet}
{#snippet trunkCell(d: DID)}{trunkName(d.trunk_id) || d.trunk_id}{/snippet}
{#snippet deptCell(d: DID)}{deptName(d.department_id) || d.department_id}{/snippet}
{#snippet destCell(d: DID)}
	{#if d.destination}
		{@const o = destinations.find((x) => x.kind === d.destination?.kind && x.id === d.destination?.id)}
		{#if o}{@const p = destinationParts(o)}{t('callrules.dest_option', {
				kind: p.kindKey ? t(p.kindKey) : p.kind,
				number: p.number,
				name: p.name || p.number
			})}{:else}{t('callrules.dest_hidden', { kind: d.destination.kind, id: d.destination.id })}{/if}
	{:else}<Empty word={t('numbers.destination_trunk')} />{/if}
{/snippet}
{#snippet actionsCell(d: DID)}
	<MenuButton kebab label={t('numbers.actions_for', { number: d.number })}>
		<MenuItem icon={ICONS.edit} onselect={() => (editing = { did: d })}>{t('numbers.edit_menu')}</MenuItem>
		<MenuDivider />
		<MenuItem icon={ICONS.delete} danger onselect={() => void remove(d)}>{t('numbers.delete_menu')}</MenuItem>
	</MenuButton>
{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide numbers-page">
		<div class="page-head">
			<h1>{entryTitle(session.nav, 'admin', 'incoming_calls', t('server.nav.numbers'))}</h1>
			{#if canEdit && trunks.length}
				<div class="page-actions">
					<Button
						class="add-number"
						variant="primary"
						icon={ICONS.add}
						onclick={() => (editing = { did: null })}>{t('numbers.add')}</Button
					>
				</div>
			{/if}
		</div>
		<EntryTabs area="admin" entry="incoming_calls" />
		<ReadOnlyHint writes={['number.edit']} />

		<section class="section" aria-labelledby="numbers-title">
			<h2 id="numbers-title" class="sr-only">{t('server.nav.numbers')}</h2>
			<Toolbar class="numbers-filters">
				{#snippet search()}<SearchField label={t('numbers.search')} bind:value={searchInput} />{/snippet}
				{#if trunks.length > 1}
					<Select
						class="trunk-filter"
						aria-label={t('numbers.filter_trunk')}
						options={[
							{ value: '', label: t('numbers.filter_trunk_any') },
							...trunks.map((x) => ({ value: x.id, label: x.name }))
						]}
						value={view.trunk}
						onchange={(e) => show({ ...view, trunk: e.currentTarget.value, page: 1 })}
					/>
				{/if}
				{#if departments.length > 1}
					<Select
						class="department-filter"
						aria-label={t('numbers.filter_department')}
						options={[
							{ value: '', label: t('numbers.filter_department_any') },
							...departments.map((x) => ({ value: x.id, label: x.name }))
						]}
						value={view.department}
						onchange={(e) => show({ ...view, department: e.currentTarget.value, page: 1 })}
					/>
				{/if}
				{#if filtered}
					<Button
						size="sm"
						variant="ghost"
						onclick={() => {
							searchInput = '';
							show({ q: '', trunk: '', department: '', page: 1 });
						}}>{t('numbers.filters_clear')}</Button
					>
				{/if}
			</Toolbar>
			{#if !loading && !loadError}
				<div class="list-count" aria-live="polite">
					<CountLine
						text={t(pluralKey('numbers.count_one', 'numbers.count_other', total))}
						values={{ count: total }}
					/>
				</div>
			{/if}
			<div class="numbers-table">
				<Table
					rows={loading && !rows.length ? [] : rows}
					{columns}
					key={(d) => d.id}
					label={t('server.nav.numbers')}
					onrowclick={canEdit ? (d) => (editing = { did: d }) : undefined}
					loading={loading && !rows.length}
					loadingText={t('numbers.loading')}
					error={loadError}
					onretry={() => void load()}
					emptyText={filtered ? t('numbers.none_match') : t('numbers.empty')}
				/>
			</div>
			{#if total > PAGE_SIZE}
				<Pagination
					page={view.page}
					{total}
					pageSize={PAGE_SIZE}
					label={t('numbers.pages')}
					onchange={(p) => show({ ...view, page: p })}
				/>
			{/if}
		</section>
	</div>

	{#if editing}
		<DIDSheet
			did={editing.did}
			{trunks}
			{departments}
			trunkId={view.trunk}
			onclose={() => (editing = null)}
			onsaved={() => void load()}
		/>
	{/if}
{/if}

<style>
	.list-count {
		margin: 0;
	}
	.numbers-table :global(.num) {
		font-variant-numeric: tabular-nums;
		font-weight: 600;
	}
	.numbers-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
		font-weight: 400;
	}
	@media (max-width: 640px) {
		.numbers-page :global(.numbers-filters > .form-select) {
			flex: 1 1 100%;
			width: 100%;
		}
	}
	@media (pointer: coarse) {
		.numbers-table :global(.row-open) {
			display: inline-flex;
			flex-direction: column;
			justify-content: center;
			min-height: 44px;
		}
	}
</style>
