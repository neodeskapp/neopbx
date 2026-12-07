<!--
  Live chat (/live-chat): the widgets on the company's websites (chat.edit)
  and the visitors who use them (chat.view in the widget's department).
  Widgets: Add widget and a click on a row open the sheet; the row menu
  shows the embed code, gives a new key and deletes. Visitors: the last
  seen first, a click opens what the agent may know of one, with End chat
  and Block address. The tab is in the address (?tab=visitors).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import {
		deleteWidget,
		listVisitors,
		listWidgets,
		renewWidgetKey,
		type Visitor,
		type Widget
	} from '#lib/api/livechat.ts';
	import { listDestinations, type DestinationOption } from '#lib/api/trunks.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { VISITOR_STATE_KEY, VISITOR_STATE_TONE, browserName, visitorState } from '#lib/livechat/widgets.ts';
	import { link } from '#lib/nav.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can, canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuDivider from '#lib/ui/MenuDivider.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Pagination from '#lib/ui/Pagination.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Switch from '#lib/ui/Switch.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Tabs from '#lib/ui/Tabs.svelte';
	import Time from '#lib/ui/Time.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import EmbedDialog from './EmbedDialog.svelte';
	import VisitorSheet from './VisitorSheet.svelte';
	import WidgetSheet from './WidgetSheet.svelte';

	const PAGE_SIZE = 50;

	const canEdit = canWrite('chat.edit');
	const seesVisitors = can('chat.view') || can('chat.edit');
	const allowed = can('chat.edit') || seesVisitors;

	const tab = $derived(
		page.url.searchParams.get('tab') === 'visitors' || !can('chat.edit') ? 'visitors' : 'widgets'
	);
	const pageNo = $derived(Math.max(1, Number(page.url.searchParams.get('page')) || 1));
	const activeOnly = $derived(page.url.searchParams.get('active') === 'true');

	function show(next: { tab?: string; page?: number; active?: boolean }) {
		// eslint-disable-next-line svelte/prefer-svelte-reactivity -- built once for the next address, never kept
		const params = new URLSearchParams();
		const tb = next.tab ?? tab;
		if (tb === 'visitors') params.set('tab', 'visitors');
		const p = next.page ?? 1;
		if (p > 1) params.set('page', String(p));
		if (tb === 'visitors' && (next.active ?? activeOnly)) params.set('active', 'true');
		const qs = params.toString();
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(qs ? `/live-chat?${qs}` : '/live-chat'), { replace: true, reset: false });
	}

	/* Widgets */
	let widgets = $state.raw<Widget[]>([]);
	let widgetTotal = $state(0);
	let widgetsLoading = $state(true);
	let widgetsError = $state<string | null>(null);
	let widgetGen = 0;

	async function loadWidgets() {
		const gen = ++widgetGen;
		widgetsLoading = true;
		try {
			const r = await listWidgets({ limit: PAGE_SIZE, offset: (pageNo - 1) * PAGE_SIZE });
			if (gen !== widgetGen) return;
			widgets = r.items;
			widgetTotal = r.total;
			widgetsError = null;
		} catch (err) {
			if (gen !== widgetGen) return;
			widgetsError = err instanceof ApiError && err.status === 403 ? err.message : t('live_chat.list_failed');
		} finally {
			if (gen === widgetGen) widgetsLoading = false;
		}
	}

	/* Visitors */
	let visitors = $state.raw<Visitor[]>([]);
	let visitorTotal = $state(0);
	let visitorsLoading = $state(true);
	let visitorsError = $state<string | null>(null);
	let visitorGen = 0;

	async function loadVisitors() {
		const gen = ++visitorGen;
		visitorsLoading = true;
		try {
			const r = await listVisitors({
				active: activeOnly,
				limit: PAGE_SIZE,
				offset: (pageNo - 1) * PAGE_SIZE
			});
			if (gen !== visitorGen) return;
			visitors = r.items;
			visitorTotal = r.total;
			visitorsError = null;
		} catch (err) {
			if (gen !== visitorGen) return;
			visitorsError =
				err instanceof ApiError && err.status === 403 ? err.message : t('live_chat.visitors_failed');
		} finally {
			if (gen === visitorGen) visitorsLoading = false;
		}
	}

	$effect(() => {
		if (!allowed) return;
		void pageNo;
		void activeOnly;
		const which = tab;
		untrack(() => void (which === 'widgets' ? loadWidgets() : loadVisitors()));
	});

	/* What the widgets' columns and the sheet name */
	let departments = $state.raw<Department[]>([]);
	let destinations = $state.raw<DestinationOption[]>([]);
	$effect(() => {
		if (!canEdit) return;
		untrack(() => {
			void allDepartments().then(
				(d) => (departments = d),
				() => (departments = [])
			);
			void listDestinations({}).then(
				(d) => (destinations = d),
				() => (destinations = [])
			);
		});
	});
	const destinationName = $derived(
		new Map(destinations.map((d) => [`${d.kind}:${d.id}`, d.name ? `${d.number} ${d.name}` : d.number]))
	);
	const departmentName = $derived(new Map(departments.map((d) => [d.id, d.name])));

	let editing = $state<{ widget: Widget | null } | null>(null);
	let embedOf = $state<Widget | null>(null);
	let visitorOpen = $state<Visitor | null>(null);

	async function renew(w: Widget) {
		const ok = await confirm({
			title: t('live_chat.new_key_title'),
			message: t('live_chat.new_key_confirm', { name: w.name }),
			confirmLabel: t('live_chat.new_key'),
			confirmIcon: 'key'
		});
		if (!ok) return;
		try {
			await renewWidgetKey(w.id);
			toast.success(t('live_chat.new_key_done', { name: w.name }));
			void loadWidgets();
		} catch (err) {
			toast.error(err instanceof Error && err.message ? err.message : t('live_chat.action_failed'));
		}
	}

	async function remove(w: Widget) {
		const ok = await confirm({
			title: t('live_chat.delete_title'),
			message: t('live_chat.delete_confirm', { name: w.name }),
			confirmLabel: t('live_chat.delete'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await deleteWidget(w.id);
			toast.success(t('live_chat.deleted_done', { name: w.name }));
			void loadWidgets();
		} catch (err) {
			toast.error(err instanceof Error && err.message ? err.message : t('live_chat.action_failed'));
		}
	}

	const widgetColumns = $derived<Column<Widget>[]>([
		{ id: 'name', label: t('live_chat.col_name'), cell: nameCell, primary: true, minWidth: '12rem' },
		{ id: 'sites', label: t('live_chat.col_sites'), cell: sitesCell, minWidth: '12rem' },
		{ id: 'destination', label: t('live_chat.col_destination'), cell: destinationCell },
		{ id: 'calls', label: t('live_chat.col_calls'), cell: callsCell, class: 'col-nowrap' },
		{ id: 'state', label: t('live_chat.col_state'), cell: stateCell, class: 'col-nowrap' },
		...(departments.length > 1
			? [{ id: 'department', label: t('live_chat.col_department'), cell: departmentCell } as Column<Widget>]
			: []),
		{ id: 'actions', label: t('live_chat.actions'), labelHidden: true, cell: actionsCell, align: 'actions' }
	]);

	const visitorColumns = $derived<Column<Visitor>[]>([
		{ id: 'visitor', label: t('live_chat.col_visitor'), cell: visitorCell, primary: true, minWidth: '10rem' },
		{ id: 'widget', label: t('live_chat.col_widget'), cell: widgetCell },
		{ id: 'page', label: t('live_chat.col_page'), cell: pageCell, minWidth: '12rem' },
		{ id: 'seen', label: t('live_chat.col_seen'), cell: seenCell, class: 'col-nowrap' },
		{ id: 'vstate', label: t('live_chat.col_state'), cell: visitorStateCell, class: 'col-nowrap' }
	]);

	function destText(d: { kind: string; id: string } | null): string {
		if (!d) return '';
		return destinationName.get(`${d.kind}:${d.id}`) ?? t('live_chat.destination_hidden');
	}
</script>

{#snippet nameCell(w: Widget)}{w.name}{/snippet}
{#snippet sitesCell(w: Widget)}{#if w.allowed_origins.length}{w.allowed_origins.join(', ')}{:else}<Empty
			word={t('live_chat.no_sites')}
		/>{/if}{/snippet}
{#snippet destinationCell(w: Widget)}{#if w.destination}{destText(w.destination)}{:else}<Empty
			word={t('live_chat.offline_only')}
		/>{/if}{/snippet}
{#snippet callsCell(w: Widget)}{w.call_enabled
		? destText(w.call_destination)
		: t('live_chat.calls_off')}{/snippet}
{#snippet stateCell(w: Widget)}<Status
		tone={w.enabled ? 'good' : 'neutral'}
		label={w.enabled ? t('live_chat.state_on') : t('live_chat.state_off')}
	/>{/snippet}
{#snippet departmentCell(w: Widget)}{departmentName.get(w.department_id) ?? ''}{/snippet}
{#snippet actionsCell(w: Widget)}
	<MenuButton kebab label={t('live_chat.actions_for', { name: w.name })}>
		<MenuItem class="act-embed" icon="code" onselect={() => (embedOf = w)}
			>{t('live_chat.embed_menu')}</MenuItem
		>
		{#if canEdit}
			<MenuItem class="act-edit" icon={ICONS.edit} onselect={() => (editing = { widget: w })}
				>{t('live_chat.edit_menu')}</MenuItem
			>
			<MenuItem class="act-key" icon="key" onselect={() => void renew(w)}
				>{t('live_chat.new_key_menu')}</MenuItem
			>
			<MenuDivider />
			<MenuItem class="act-delete" icon={ICONS.delete} danger onselect={() => void remove(w)}
				>{t('live_chat.delete_menu')}</MenuItem
			>
		{/if}
	</MenuButton>
{/snippet}
{#snippet visitorCell(v: Visitor)}{v.name || t('live_chat.visitor_unnamed')}{#if v.email}<span
			class="cell-sub">{v.email}</span
		>{/if}{/snippet}
{#snippet widgetCell(v: Visitor)}{v.widget_name}{/snippet}
{#snippet pageCell(v: Visitor)}{#if v.page_title || v.page_url}{v.page_title || v.page_url}<span
			class="cell-sub">{browserName(v.user_agent)}</span
		>{:else}<Empty />{/if}{/snippet}
{#snippet seenCell(v: Visitor)}<Time value={v.last_seen_at} />{/snippet}
{#snippet visitorStateCell(v: Visitor)}{@const s = visitorState(v)}<Status
		tone={VISITOR_STATE_TONE[s]}
		label={t(VISITOR_STATE_KEY[s])}
	/>{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide live-chat-page">
		<div class="page-head">
			<h1>{t('server.nav.live_chat')}</h1>
			{#if canEdit && tab === 'widgets'}
				<div class="page-actions">
					<Button
						class="add-widget"
						variant="primary"
						icon={ICONS.add}
						onclick={() => (editing = { widget: null })}>{t('live_chat.add')}</Button
					>
				</div>
			{/if}
			<p class="page-description">{t('live_chat.description')}</p>
		</div>

		{#if can('chat.edit')}
			<Tabs
				label={t('server.nav.live_chat')}
				tabs={[
					{ id: 'widgets', label: t('live_chat.tab_widgets') },
					{ id: 'visitors', label: t('live_chat.tab_visitors') }
				]}
				value={tab}
				onchange={(id) => show({ tab: id })}
			/>
		{/if}

		{#if tab === 'widgets'}
			<section class="section" aria-labelledby="widgets-title">
				<h2 id="widgets-title" class="sr-only">{t('live_chat.tab_widgets')}</h2>
				{#if !widgetsLoading && !widgetsError}
					<div aria-live="polite">
						<CountLine
							text={t(pluralKey('live_chat.count_one', 'live_chat.count_other', widgetTotal))}
							values={{ count: widgetTotal }}
						/>
					</div>
				{/if}
				<Table
					rows={widgets}
					columns={widgetColumns}
					key={(w) => w.id}
					label={t('live_chat.tab_widgets')}
					onrowclick={canEdit ? (w) => (editing = { widget: w }) : undefined}
					loading={widgetsLoading && !widgets.length}
					loadingText={t('live_chat.loading')}
					error={widgetsError}
					onretry={() => void loadWidgets()}
					emptyText={t('live_chat.empty')}
				/>
				{#if widgetTotal > PAGE_SIZE}
					<Pagination
						page={pageNo}
						total={widgetTotal}
						pageSize={PAGE_SIZE}
						label={t('live_chat.pages')}
						onchange={(p) => show({ page: p })}
					/>
				{/if}
			</section>
		{:else if seesVisitors}
			<section class="section" aria-labelledby="visitors-title">
				<h2 id="visitors-title" class="sr-only">{t('live_chat.tab_visitors')}</h2>
				<Switch
					class="active-only"
					label={t('live_chat.active_only')}
					checked={activeOnly}
					onchange={(e) => show({ active: e.currentTarget.checked })}
				/>
				{#if !visitorsLoading && !visitorsError}
					<div aria-live="polite">
						<CountLine
							text={t(
								pluralKey('live_chat.visitors_count_one', 'live_chat.visitors_count_other', visitorTotal)
							)}
							values={{ count: visitorTotal }}
						/>
					</div>
				{/if}
				<Table
					rows={visitors}
					columns={visitorColumns}
					key={(v) => v.id}
					label={t('live_chat.tab_visitors')}
					onrowclick={(v) => (visitorOpen = v)}
					loading={visitorsLoading && !visitors.length}
					loadingText={t('live_chat.visitors_loading')}
					error={visitorsError}
					onretry={() => void loadVisitors()}
					emptyText={activeOnly ? t('live_chat.visitors_empty_active') : t('live_chat.visitors_empty')}
				/>
				{#if visitorTotal > PAGE_SIZE}
					<Pagination
						page={pageNo}
						total={visitorTotal}
						pageSize={PAGE_SIZE}
						label={t('live_chat.visitor_pages')}
						onchange={(p) => show({ page: p })}
					/>
				{/if}
			</section>
		{/if}
	</div>

	{#if editing}
		<WidgetSheet
			widget={editing.widget}
			{departments}
			onclose={() => (editing = null)}
			onsaved={(w) => {
				void loadWidgets();
				if (!editing?.widget) embedOf = w;
			}}
		/>
	{/if}
	{#if embedOf}
		<EmbedDialog widget={embedOf} onclose={() => (embedOf = null)} />
	{/if}
	{#if visitorOpen}
		<VisitorSheet
			visitor={visitorOpen}
			canBlock={can('chat.edit')}
			onclose={() => (visitorOpen = null)}
			onchanged={() => void loadVisitors()}
		/>
	{/if}
{/if}

<style>
	.live-chat-page :global(td.col-nowrap) {
		white-space: nowrap;
	}
	.live-chat-page :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
