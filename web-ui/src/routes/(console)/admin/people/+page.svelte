<!--
  Users (/users, account.view): the accounts of the departments the
  permission reaches. Search, status and department filters and the page
  live in the address (lib/people/people.ts userViewFromParams), so a
  reload or a shared link shows the same list. The server filters and
  pages (GET /api/users?q=&status=&department_id=&limit=&offset=).

  A click on a row opens the account's page (/users/<id>). Add account
  (account.create) opens the sheet; the row menu edits, disables, enables
  and deletes. Everything else (memberships, system role, panel access,
  sessions, password link, second factor, Sign in as) is on the account's
  page. A 403 on any action says why at the row's toast.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import { deleteUser, disableUser, enableUser, listUsers, type User as Account } from '#lib/api/users.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import {
		accountStatus,
		userViewFromParams,
		userViewSearch,
		type UserListView
	} from '#lib/people/people.ts';
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { takeIntent } from '#lib/shell/intent.svelte.ts';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can, canWrite, session } from '#lib/state/session.svelte.ts';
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
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import Toolbar from '#lib/ui/Toolbar.svelte';
	import User from '#lib/ui/User.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import UserSheet from './UserSheet.svelte';

	const PAGE_SIZE = 50;

	const allowed = can('account.view');
	const canCreate = canWrite('account.create');
	const canEdit = canWrite('account.edit');
	const canDelete = canWrite('account.delete');
	const meId = session.user?.id ?? '';

	/* ── The view, from the address ── */

	const view = $derived(userViewFromParams(page.url.searchParams));
	let searchInput = $state(untrack(() => view.q));

	/** Go to this page's own address with another view (link() adds the base) */
	function show(next: UserListView, push = true) {
		const url = link(`/admin/people${userViewSearch(next)}`);
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(url, { replace: !push, reset: false });
	}

	$effect(() => {
		if (canCreate && takeIntent('add-person')) editing = { user: null };
	});

	// Typing stays instant; the list follows a moment later, on page 1
	$effect(() => {
		const q = searchInput.trim();
		if (q === untrack(() => view.q)) return;
		const timer = setTimeout(() => show({ ...untrack(() => view), q, page: 1 }, false), 250);
		return () => clearTimeout(timer);
	});
	// Back and Forward change the address: the field follows
	$effect(() => {
		const q = view.q;
		untrack(() => {
			if (q !== searchInput.trim()) searchInput = q;
		});
	});

	/* ── Data ── */

	let rows = $state.raw<Account[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		const v = view;
		loading = true;
		try {
			const result = await listUsers({
				q: v.q,
				status: v.status,
				department_id: v.department,
				limit: PAGE_SIZE,
				offset: (v.page - 1) * PAGE_SIZE
			});
			if (gen !== generation) return;
			rows = result.items;
			total = result.total;
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('users.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		if (!allowed) return;
		void view;
		untrack(() => void load());
	});

	let departments = $state.raw<Department[]>([]);
	$effect(() => {
		if (!allowed || !can('department.view')) return;
		const ctrl = new AbortController();
		allDepartments(ctrl.signal).then(
			(list) => (departments = list),
			() => (departments = [])
		);
		return () => ctrl.abort();
	});

	const filtered = $derived(!!(view.q || view.status || view.department));

	const statusOptions = $derived([
		{ value: '', label: t('users.filter_status_any') },
		{ value: 'active', label: t('users.status_active') },
		{ value: 'disabled', label: t('users.status_disabled') }
	]);
	const departmentOptions = $derived([
		{ value: '', label: t('users.filter_department_any') },
		...departments.map((d) => ({ value: d.id, label: d.name }))
	]);

	/* ── Actions ── */

	let editing = $state<{ user: Account | null } | null>(null);

	function openRow(u: Account) {
		// link() adds the base; resolve() is for route paths
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/admin/people/users/${encodeURIComponent(u.id)}`));
	}

	const failed = (err: unknown, fallback: string) =>
		toast.error(err instanceof Error && err.message ? err.message : fallback);

	async function setDisabled(u: Account, disable: boolean) {
		if (disable) {
			const ok = await confirm({
				title: t('users.disable_title'),
				message: t('users.disable_confirm', { name: u.display_name }),
				confirmLabel: t('users.disable'),
				confirmIcon: ICONS.disable,
				danger: true
			});
			if (!ok) return;
		}
		try {
			await (disable ? disableUser(u.id) : enableUser(u.id));
			toast.success(t(disable ? 'users.disabled_done' : 'users.enabled_done', { name: u.display_name }));
			void load();
		} catch (err) {
			failed(err, t('users.action_failed'));
		}
	}

	async function remove(u: Account) {
		const ok = await confirm({
			title: t('users.delete_title'),
			message: t('users.delete_confirm', { name: u.display_name }),
			confirmLabel: t('users.delete'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await deleteUser(u.id);
			toast.success(t('users.deleted_done', { name: u.display_name }));
			void load();
		} catch (err) {
			failed(err, t('users.action_failed'));
		}
	}

	/* ── Columns ── */

	const columns = $derived<Column<Account>[]>([
		{ id: 'name', label: t('users.col_name'), cell: nameCell, primary: true, minWidth: '14rem' },
		{ id: 'email', label: t('users.col_email'), cell: emailCell },
		{ id: 'departments', label: t('users.col_departments'), cell: departmentsCell, minWidth: '12rem' },
		{ id: 'status', label: t('users.col_status'), cell: statusCell, class: 'col-nowrap' },
		{ id: 'second_factor', label: t('users.col_second_factor'), cell: factorCell, class: 'col-nowrap' },
		{ id: 'last', label: t('users.col_last_sign_in'), cell: lastCell, class: 'col-nowrap' },
		{ id: 'actions', label: t('users.actions'), labelHidden: true, cell: actionsCell, align: 'actions' }
	]);
</script>

{#snippet nameCell(u: Account)}
	<span class="user-name"><User user={u} avatar /></span>
	{#if u.display_name !== u.username}<span class="cell-sub">{u.username}</span>{/if}
	{#if u.id === meId}<span class="cell-sub">{t('users.this_is_you')}</span>{/if}
{/snippet}

{#snippet emailCell(u: Account)}{#if u.email}{u.email}{:else}<Empty />{/if}{/snippet}

{#snippet departmentsCell(u: Account)}
	{#if u.system_role}<span class="cell-line">{u.system_role_label}</span>{/if}
	{#each u.memberships as m (m.department_id)}
		<span class="cell-line"
			>{t('users.membership_line', { department: m.department_name, role: m.role_label })}</span
		>
	{:else}
		{#if !u.system_role}<Empty word={t('users.no_department')} />{/if}
	{/each}
{/snippet}

{#snippet statusCell(u: Account)}{@const s = accountStatus(u)}<Status
		tone={s.tone}
		label={t(s.key)}
	/>{/snippet}

{#snippet factorCell(u: Account)}<Status
		tone={u.second_factor ? 'good' : 'neutral'}
		label={u.second_factor ? t('users.factor_on') : t('users.factor_off')}
	/>{/snippet}

{#snippet lastCell(u: Account)}<Time value={u.last_sign_in_at} empty={t('users.never')} />{/snippet}

{#snippet actionsCell(u: Account)}
	<MenuButton kebab label={t('users.actions_for', { name: u.display_name })}>
		<MenuItem icon={ICONS.open} onselect={() => openRow(u)}>{t('users.open')}</MenuItem>
		{#if canEdit && u.id !== meId}
			<MenuItem class="act-edit" icon={ICONS.edit} onselect={() => (editing = { user: u })}
				>{t('users.edit_menu')}</MenuItem
			>
			{#if u.status === 'active'}
				<MenuItem class="act-disable" icon={ICONS.disable} onselect={() => void setDisabled(u, true)}
					>{t('users.disable_menu')}</MenuItem
				>
			{:else}
				<MenuItem class="act-enable" icon={ICONS.enable} onselect={() => void setDisabled(u, false)}
					>{t('users.enable')}</MenuItem
				>
			{/if}
		{/if}
		{#if canDelete && u.id !== meId}
			<MenuDivider />
			<MenuItem class="act-delete" icon={ICONS.delete} danger onselect={() => void remove(u)}
				>{t('users.delete_menu')}</MenuItem
			>
		{/if}
	</MenuButton>
{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide users-page">
		<div class="page-head">
			<h1>{entryTitle(session.nav, 'admin', 'people', t('server.nav.users'))}</h1>
			{#if canCreate}
				<div class="page-actions">
					<Button
						class="add-user"
						variant="primary"
						icon={ICONS.add}
						onclick={() => (editing = { user: null })}>{t('users.add')}</Button
					>
				</div>
			{/if}
		</div>
		<EntryTabs area="admin" entry="people" />
		<ReadOnlyHint writes={['account.create', 'account.edit', 'account.delete']} />

		<section class="section" aria-labelledby="users-list-title">
			<h2 id="users-list-title" class="sr-only">{t('server.nav.users')}</h2>
			<Toolbar class="users-filters">
				{#snippet search()}<SearchField label={t('users.search')} bind:value={searchInput} />{/snippet}
				<Select
					class="status-filter"
					aria-label={t('users.filter_status')}
					options={statusOptions}
					value={view.status}
					onchange={(e) =>
						show({ ...view, status: e.currentTarget.value as UserListView['status'], page: 1 })}
				/>
				{#if departments.length > 1}
					<Select
						class="department-filter"
						aria-label={t('users.filter_department')}
						options={departmentOptions}
						value={view.department}
						onchange={(e) => show({ ...view, department: e.currentTarget.value, page: 1 })}
					/>
				{/if}
				{#if filtered}
					<Button
						class="clear-filters"
						size="sm"
						variant="ghost"
						onclick={() => {
							searchInput = '';
							show({ q: '', status: '', department: '', page: 1 });
						}}>{t('users.filters_clear')}</Button
					>
				{/if}
			</Toolbar>
			{#if !loading && !loadError}
				<div class="list-count" aria-live="polite">
					<CountLine
						text={t(pluralKey('users.count_one', 'users.count_other', total))}
						values={{ count: total }}
					/>
				</div>
			{/if}
			<div class="users-table">
				<Table
					rows={loading && !rows.length ? [] : rows}
					{columns}
					key={(u) => u.id}
					label={t('server.nav.users')}
					onrowclick={openRow}
					loading={loading && !rows.length}
					loadingText={t('users.loading')}
					error={loadError}
					onretry={() => void load()}
					emptyText={filtered ? t('users.none_match') : t('users.empty')}
				/>
			</div>
			{#if total > PAGE_SIZE}
				<Pagination
					page={view.page}
					{total}
					pageSize={PAGE_SIZE}
					label={t('users.pages')}
					onchange={(p) => show({ ...view, page: p })}
				/>
			{/if}
		</section>
	</div>

	{#if editing}
		<UserSheet
			user={editing.user}
			{departments}
			onclose={() => (editing = null)}
			onsaved={() => void load()}
		/>
	{/if}
{/if}

<style>
	.list-count {
		margin: 0;
	}
	.users-table :global(.user-name) {
		font-weight: 600;
	}
	.users-table :global(.cell-sub) {
		display: block;
		padding-inline-start: calc(24px + var(--space-2));
		color: var(--text-muted);
		font-size: var(--text-sm);
		font-weight: 400;
	}
	.users-table :global(.cell-line) {
		display: block;
	}
	.users-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
	@media (max-width: 640px) {
		.users-page :global(.users-filters > .form-select) {
			flex: 1 1 100%;
			width: 100%;
		}
	}
	@media (pointer: coarse) {
		.users-table :global(.row-open) {
			display: inline-flex;
			flex-direction: column;
			justify-content: center;
			min-height: 44px;
		}
	}
</style>
