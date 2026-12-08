<!--
  Office hours (/office-hours, officehours.view): the schedules the
  permission reaches, with their state now. Add office hours
  (officehours.edit) opens the sheet and then the new schedule's page; a
  click on a row opens its page with the week grid, the holidays and what
  follows it.
-->
<script lang="ts">
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import { listSchedules, type Schedule } from '#lib/api/schedules.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import HoursStatus from '#lib/officehours/HoursStatus.svelte';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can, canWrite, session } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import Pagination from '#lib/ui/Pagination.svelte';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Tag from '#lib/ui/Tag.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import { ICONS } from '#lib/util/display.ts';
	import ScheduleSheet from './ScheduleSheet.svelte';

	const PAGE_SIZE = 50;

	const allowed = can('officehours.view');
	const canCreate = canWrite('officehours.edit');

	const pageNo = $derived(Math.max(1, Number(page.url.searchParams.get('page')) || 1));

	let rows = $state.raw<Schedule[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let departments = $state.raw<Department[]>([]);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		loading = true;
		try {
			const result = await listSchedules({ limit: PAGE_SIZE, offset: (pageNo - 1) * PAGE_SIZE });
			if (gen !== generation) return;
			rows = result.items;
			total = result.total;
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('officehours.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		if (!allowed) return;
		void pageNo;
		untrack(() => void load());
	});

	$effect(() => {
		if (!allowed || !can('department.view')) return;
		const ctrl = new AbortController();
		allDepartments(ctrl.signal).then(
			(d) => (departments = d),
			() => (departments = [])
		);
		return () => ctrl.abort();
	});

	const departmentName = (id: string) => departments.find((d) => d.id === id)?.name ?? '';

	let adding = $state(false);

	function open(s: Schedule) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/admin/incoming-calls/office-hours/${encodeURIComponent(s.id)}`));
	}

	function goPage(p: number) {
		const dest = link(
			p > 1 ? `/admin/incoming-calls/office-hours?page=${p}` : '/admin/incoming-calls/office-hours'
		);
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(dest, { reset: false });
	}

	const columns = $derived<Column<Schedule>[]>([
		{ id: 'name', label: t('officehours.name'), cell: nameCell, primary: true, minWidth: '12rem' },
		{ id: 'state', label: t('officehours.state_now'), cell: stateCell, minWidth: '14rem' },
		{ id: 'department', label: t('officehours.department'), cell: departmentCell },
		{ id: 'code', label: t('officehours.code'), cell: codeCell, class: 'col-nowrap' }
	]);
</script>

{#snippet nameCell(s: Schedule)}{s.name}{#if s.department_hours}
		<Tag label={t('officehours.department_hours_tag')} />{/if}{/snippet}
{#snippet stateCell(s: Schedule)}<HoursStatus value={s.state} compact />{/snippet}
{#snippet departmentCell(s: Schedule)}{#if departmentName(s.department_id)}{departmentName(
			s.department_id
		)}{:else}<Empty />{/if}{/snippet}
{#snippet codeCell(s: Schedule)}{#if s.code}{t('officehours.code_short', { code: s.code })}{:else}<Empty
		/>{/if}{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide office-hours-page">
		<div class="page-head">
			<h1>{entryTitle(session.nav, 'admin', 'incoming-calls', t('server.nav.office_hours'))}</h1>
			{#if canCreate}
				<div class="page-actions">
					<Button class="add-schedule" variant="primary" icon={ICONS.add} onclick={() => (adding = true)}
						>{t('officehours.add')}</Button
					>
				</div>
			{/if}
		</div>
		<EntryTabs area="admin" entry="incoming-calls" />
		<ReadOnlyHint writes={['officehours.edit', 'officehours.override']} />

		<section class="section" aria-labelledby="schedules-title">
			<h2 id="schedules-title" class="sr-only">{t('server.nav.office_hours')}</h2>
			{#if !loading && !loadError}
				<div class="list-count" aria-live="polite">
					<CountLine
						text={t(pluralKey('officehours.count_one', 'officehours.count_other', total))}
						values={{ count: total }}
					/>
				</div>
			{/if}
			<Table
				{rows}
				{columns}
				key={(s) => s.id}
				label={t('server.nav.office_hours')}
				onrowclick={open}
				loading={loading && !rows.length}
				loadingText={t('officehours.loading')}
				error={loadError}
				onretry={() => void load()}
				emptyText={t('officehours.empty')}
			/>
			{#if total > PAGE_SIZE}
				<Pagination
					page={pageNo}
					{total}
					pageSize={PAGE_SIZE}
					label={t('officehours.pages')}
					onchange={goPage}
				/>
			{/if}
		</section>
	</div>

	{#if adding}
		<ScheduleSheet schedule={null} {departments} onclose={() => (adding = false)} onsaved={(s) => open(s)} />
	{/if}
{/if}

<style>
	.list-count {
		margin: 0;
	}
	.office-hours-page :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
