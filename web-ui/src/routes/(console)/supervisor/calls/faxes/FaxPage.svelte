<!--
  Fax (/fax): the faxes of the boxes one reads (one's own, those of one's
  departments, shared boxes one is a member of) and, with fax.view, of
  every box of the departments it reaches. Received and Sent list them
  newest first with a link to each PDF, filtered by box and state (the view
  is in the address: ?tab=&box=&status=&unread=1&page=). Send a fax opens
  the sheet. Boxes lists the boxes; with fax.edit they are added and
  changed there, and with number.view the voice numbers and the lines
  that listen for fax machines show below them. The fax settings are a tab of Settings.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import {
		allBoxes,
		cancelFax,
		deleteBox,
		deleteFax,
		deleteFaxes,
		documentURL,
		getLimits,
		listDetection,
		listFaxes,
		listLineDetection,
		markRead,
		removeDetection,
		removeLineDetection,
		retryFax,
		type Fax,
		type FaxBox,
		type FaxLimits
	} from '#lib/api/fax.ts';
	import { allExtensions, type ExtensionChoice } from '#lib/api/ringgroups.ts';
	import { listDIDs, type DID } from '#lib/api/schedules.ts';
	import { listTrunks } from '#lib/api/trunks.ts';
	import { listUsers, type User } from '#lib/api/users.ts';
	import {
		KIND_KEY,
		STATUS_KEY,
		canCancel,
		canDelete,
		canRetry,
		detectionRows,
		errorKey,
		faxState,
		faxViewFromParams,
		faxViewQuery,
		tabStatuses,
		type DetectionRow,
		type FaxTab,
		type FaxView
	} from '#lib/fax/fax.ts';
	import { formatModemRate, formatNumber, formatPhone } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { appPath, link } from '#lib/nav.ts';
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import { can, canWrite, session } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Pagination from '#lib/ui/Pagination.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Tabs from '#lib/ui/Tabs.svelte';
	import Time from '#lib/ui/Time.svelte';
	import Toolbar from '#lib/ui/Toolbar.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import BoxSheet from './BoxSheet.svelte';
	import DetectionDialog from './DetectionDialog.svelte';
	import SendSheet from './SendSheet.svelte';

	let {
		area,
		entry,
		tabTitleKey = 'server.nav.fax',
		defaultTab = 'received'
	}: { area?: string; entry?: string; tabTitleKey?: string; defaultTab?: FaxTab } = $props();

	const PAGE_SIZE = 50;

	const canEditBoxes = canWrite('fax.edit');
	const canSeeDetection = can('number.view');
	const canEditDetection = canWrite('number.edit');

	const view = $derived.by(() => {
		const v = faxViewFromParams(page.url.searchParams);
		if (!page.url.searchParams.has('tab') && defaultTab !== 'received') return { ...v, tab: defaultTab };
		return v;
	});

	function show(next: Partial<FaxView>) {
		const merged: FaxView = { ...view, page: 1, ...next };
		const base = appPath(page.url.pathname);
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`${base}${faxViewQuery(merged)}`), {
			replace: true,
			reset: false
		});
	}

	// The boxes: for the filter, the send sheet and the Boxes tab.
	let boxes = $state.raw<FaxBox[]>([]);
	let boxesLoading = $state(true);
	let boxesError = $state<string | null>(null);
	let limits = $state.raw<FaxLimits | null>(null);

	async function loadBoxes() {
		boxesLoading = true;
		try {
			boxes = await allBoxes();
			boxesError = null;
		} catch (err) {
			boxesError = err instanceof ApiError && err.status === 403 ? err.message : t('fax.boxes_failed');
		} finally {
			boxesLoading = false;
		}
	}

	$effect(() => {
		untrack(() => {
			void loadBoxes();
			getLimits()
				.then((l) => (limits = l))
				.catch(() => (limits = null));
		});
	});

	// The faxes of the tab.
	let rows = $state.raw<Fax[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let selection = $state(new Set<string>());
	let generation = 0;

	async function loadFaxes() {
		const v = view;
		if (v.tab === 'boxes') return;
		const gen = ++generation;
		loading = true;
		try {
			const result = await listFaxes({
				direction: v.tab === 'sent' ? 'out' : 'in',
				box_id: v.box || undefined,
				status: v.status || undefined,
				unread: v.unread,
				limit: PAGE_SIZE,
				offset: (v.page - 1) * PAGE_SIZE
			});
			if (gen !== generation) return;
			rows = result.items;
			total = result.total;
			loadError = null;
			selection = new Set([...selection].filter((id) => result.items.some((f) => f.id === id)));
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('fax.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		void view.tab;
		void view.box;
		void view.status;
		void view.unread;
		void view.page;
		untrack(() => void loadFaxes());
	});

	// Detection on voice numbers and on lines, on the Boxes tab.
	let detection = $state.raw<DetectionRow[]>([]);
	let detectionLoading = $state(false);
	let detectionError = $state<string | null>(null);
	let dids = $state.raw<DID[]>([]);
	let lines = $state.raw<{ id: string; name: string }[]>([]);

	async function loadDetection() {
		if (!canSeeDetection) return;
		detectionLoading = true;
		try {
			const [numbers, onLines] = await Promise.all([listDetection(), listLineDetection()]);
			detection = detectionRows(numbers, onLines);
			detectionError = null;
		} catch (err) {
			detectionError =
				err instanceof ApiError && err.status === 403 ? err.message : t('fax.detection_failed');
		} finally {
			detectionLoading = false;
		}
	}

	// What the box sheet picks from.
	let departments = $state.raw<Department[]>([]);
	let extensions = $state.raw<ExtensionChoice[]>([]);
	let people = $state.raw<User[]>([]);
	let extrasLoaded = false;

	async function loadExtras() {
		if (extrasLoaded) return;
		extrasLoaded = true;
		const [d, x, p, n, l] = await Promise.allSettled([
			allDepartments(),
			allExtensions(),
			listUsers({ status: 'active', limit: 500, offset: 0 }),
			canEditDetection ? listDIDs() : Promise.resolve({ items: [] as DID[] }),
			canEditDetection && can('trunk.view') ? listTrunks() : Promise.resolve({ items: [] })
		]);
		departments = d.status === 'fulfilled' ? d.value : [];
		extensions = x.status === 'fulfilled' ? x.value : [];
		people = p.status === 'fulfilled' ? p.value.items : [];
		dids = n.status === 'fulfilled' ? n.value.items : [];
		lines = l.status === 'fulfilled' ? l.value.items.map((t) => ({ id: t.id, name: t.name })) : [];
	}

	$effect(() => {
		if (view.tab !== 'boxes') return;
		untrack(() => {
			void loadDetection();
			if (canEditBoxes || canEditDetection) void loadExtras();
		});
	});

	let sending = $state(false);
	let editing = $state<FaxBox | null | undefined>(undefined);
	let addingDetection = $state(false);

	const boxName = $derived(new Map(boxes.map((b) => [b.id, b.name])));

	function failed(err: unknown) {
		toast.error(err instanceof Error && err.message ? err.message : t('fax.action_failed'));
	}

	async function read(f: Fax) {
		try {
			await markRead(f.id);
			toast.success(t('fax.marked_read'));
			void loadFaxes();
			void loadBoxes();
		} catch (err) {
			failed(err);
		}
	}

	async function retry(f: Fax) {
		try {
			await retryFax(f.id);
			toast.success(t('fax.retried'));
			void loadFaxes();
		} catch (err) {
			failed(err);
		}
	}

	async function cancel(f: Fax) {
		const ok = await confirm({
			title: t('fax.cancel_title'),
			message: t('fax.cancel_confirm', { number: f.remote_number }),
			confirmLabel: t('fax.cancel_button'),
			confirmIcon: ICONS.stop,
			danger: true
		});
		if (!ok) return;
		try {
			await cancelFax(f.id);
			toast.success(t('fax.cancelled_done'));
			void loadFaxes();
		} catch (err) {
			failed(err);
		}
	}

	async function remove(f: Fax) {
		const ok = await confirm({
			title: t('fax.delete_title'),
			message: t('fax.delete_confirm'),
			confirmLabel: t('fax.delete_button'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await deleteFax(f.id);
			toast.success(t('fax.deleted'));
			void loadFaxes();
			void loadBoxes();
		} catch (err) {
			failed(err);
		}
	}

	async function removeSelected() {
		const ids = [...selection];
		const ok = await confirm({
			title: t('fax.delete_many_title'),
			message: t('fax.delete_many_confirm', { count: formatNumber(ids.length) }),
			confirmLabel: t('fax.delete_button'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			const res = await deleteFaxes(ids);
			toast.success(t('fax.deleted_many', { count: formatNumber(res.deleted) }));
			selection = new Set();
			void loadFaxes();
			void loadBoxes();
		} catch (err) {
			failed(err);
		}
	}

	async function removeBox(b: FaxBox) {
		const ok = await confirm({
			title: t('fax.delete_box_title'),
			message: t('fax.delete_box_confirm', { name: b.name }),
			confirmLabel: t('fax.delete_button'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await deleteBox(b.id);
			toast.success(t('fax.box_deleted', { name: b.name }));
			void loadBoxes();
			void loadDetection();
		} catch (err) {
			failed(err);
		}
	}

	/** A number as people read it, a line by its name */
	function detectionName(d: DetectionRow): string {
		return d.kind === 'line' ? d.name : formatPhone(d.name);
	}

	async function removeDetectionRow(d: DetectionRow) {
		const ok = await confirm({
			title: t('fax.detection_remove_title'),
			message: t('fax.detection_remove_confirm', { number: detectionName(d) }),
			confirmLabel: t('fax.detection_remove_button'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await (d.kind === 'line' ? removeLineDetection(d.id) : removeDetection(d.id));
			toast.success(t('fax.detection_removed', { number: detectionName(d) }));
			void loadDetection();
		} catch (err) {
			failed(err);
		}
	}

	const tabs = $derived([
		{ id: 'received', label: t('fax.tab_received') },
		{ id: 'sent', label: t('fax.tab_sent') },
		{ id: 'boxes', label: t('fax.tab_boxes') }
	]);

	const boxOptions = $derived([
		{ value: '', label: t('fax.all_boxes') },
		...boxes.map((b) => ({ value: b.id, label: b.name }))
	]);
	const statusOptions = $derived([
		{ value: '', label: t('fax.all_statuses') },
		...tabStatuses(view.tab).map((s) => ({ value: s, label: t(STATUS_KEY[s as keyof typeof STATUS_KEY]) }))
	]);

	const receivedColumns = $derived<Column<Fax>[]>([
		{ id: 'received', label: t('fax.col_received'), cell: whenCell, class: 'col-nowrap' },
		{ id: 'from', label: t('fax.col_from'), cell: fromCell, primary: true, minWidth: '10rem' },
		{ id: 'box', label: t('fax.col_box'), cell: boxCell },
		{ id: 'pages', label: t('fax.col_pages'), cell: pagesCell, align: 'num' as const },
		{ id: 'status', label: t('fax.col_status'), cell: statusCell, class: 'col-nowrap' },
		{ id: 'document', label: t('fax.col_document'), cell: documentCell },
		{
			id: 'actions',
			label: t('fax.col_actions'),
			labelHidden: true,
			cell: actionsCell,
			align: 'actions' as const
		}
	]);
	const sentColumns = $derived<Column<Fax>[]>([
		{ id: 'created', label: t('fax.col_created'), cell: whenCell, class: 'col-nowrap' },
		{ id: 'to', label: t('fax.col_to'), cell: toCell, primary: true, minWidth: '10rem' },
		{ id: 'box', label: t('fax.col_box'), cell: boxCell },
		{ id: 'pages', label: t('fax.col_pages'), cell: pagesCell, align: 'num' as const },
		{ id: 'status', label: t('fax.col_status'), cell: statusCell },
		{ id: 'document', label: t('fax.col_document'), cell: documentCell },
		{
			id: 'actions',
			label: t('fax.col_actions'),
			labelHidden: true,
			cell: actionsCell,
			align: 'actions' as const
		}
	]);
	const boxColumns = $derived<Column<FaxBox>[]>([
		{ id: 'name', label: t('fax.col_name'), cell: boxNameCell, primary: true, minWidth: '10rem' },
		{ id: 'kind', label: t('fax.col_kind'), cell: kindCell },
		{ id: 'number', label: t('fax.col_number'), cell: numberCell },
		{ id: 'fax_number', label: t('fax.col_fax_number'), cell: faxNumberCell },
		{ id: 'unread', label: t('fax.col_unread'), cell: unreadCell, align: 'num' as const },
		...(canEditBoxes
			? [
					{
						id: 'actions',
						label: t('fax.col_actions'),
						labelHidden: true,
						cell: boxActionsCell,
						align: 'actions' as const
					}
				]
			: [])
	]);
	const detectionColumns = $derived<Column<DetectionRow>[]>([
		{ id: 'did', label: t('fax.col_did'), cell: didCell, primary: true },
		{ id: 'box', label: t('fax.col_box'), cell: detectionBoxCell },
		...(canEditDetection
			? [
					{
						id: 'actions',
						label: t('fax.col_actions'),
						labelHidden: true,
						cell: detectionActionsCell,
						align: 'actions' as const
					}
				]
			: [])
	]);

	const emptyText = $derived(
		view.box || view.status || view.unread
			? t('fax.empty_filtered')
			: view.tab === 'sent'
				? t('fax.empty_sent')
				: t('fax.empty_received')
	);

	function setTab(id: string) {
		selection = new Set();
		show({ tab: id as FaxTab, status: '', unread: false });
	}
</script>

{#snippet whenCell(f: Fax)}<Time value={f.created_at} />{/snippet}
{#snippet fromCell(f: Fax)}{formatPhone(f.remote_number) ||
		t('fax.unknown_number')}{#if f.remote_station_id && f.remote_station_id !== f.remote_number}<span
			class="cell-sub">{t('fax.station', { id: f.remote_station_id })}</span
		>{/if}{/snippet}
{#snippet toCell(f: Fax)}{f.remote_name || formatPhone(f.remote_number)}{#if f.remote_name}<span
			class="cell-sub">{formatPhone(f.remote_number)}</span
		>{/if}{#if f.subject}<span class="cell-sub">{f.subject}</span>{/if}{/snippet}
{#snippet boxCell(f: Fax)}{f.box_name}{/snippet}
{#snippet pagesCell(f: Fax)}{formatNumber(f.pages)}{/snippet}
{#snippet statusCell(f: Fax)}{@const s = faxState(f)}<Status
		tone={s.tone}
		label={t(s.key)}
		title={f.error ? t(errorKey(f.error)) : undefined}
	/>{#if f.direction === 'out' && f.status === 'queued' && f.next_attempt_at}<span class="cell-sub"
			>{t('fax.next_try', { done: formatNumber(f.attempts), max: formatNumber(f.max_attempts) })}
			<Time value={f.next_attempt_at} /></span
		>{:else if f.error}<span class="cell-sub">{t(errorKey(f.error))}</span>{:else if f.rate_bps}<span
			class="cell-sub"
			>{t(f.t38 ? 'fax.rate_t38' : 'fax.rate_audio', { rate: formatModemRate(f.rate_bps) })}</span
		>{/if}{/snippet}
{#snippet documentCell(f: Fax)}{#if f.has_document}<a
			class="fax-open"
			href={documentURL(f.id)}
			target="_blank"
			rel="noopener noreferrer"
			onclick={() => setTimeout(() => void loadFaxes(), 1500)}
			aria-label={t('fax.open_label', { id: f.id })}>{t('fax.open')}</a
		>{:else}<Empty word={t('fax.no_document')} />{/if}{/snippet}
{#snippet actionsCell(f: Fax)}
	<MenuButton kebab label={t('fax.actions_for', { id: f.id })}>
		{#if f.has_document}
			<MenuItem icon={ICONS.download} href={documentURL(f.id, true)} download={`fax-${f.id}.pdf`}
				>{t('fax.download')}</MenuItem
			>
		{/if}
		{#if f.direction === 'in' && f.status === 'received' && !f.read_at}
			<MenuItem class="act-read" icon={ICONS.view} onselect={() => void read(f)}
				>{t('fax.mark_read')}</MenuItem
			>
		{/if}
		{#if canRetry(f)}
			<MenuItem class="act-retry" icon={ICONS.retry} onselect={() => void retry(f)}>{t('fax.retry')}</MenuItem
			>
		{/if}
		{#if canCancel(f)}
			<MenuItem class="act-cancel" icon={ICONS.stop} danger onselect={() => void cancel(f)}
				>{t('fax.cancel_menu')}</MenuItem
			>
		{/if}
		{#if canDelete(f)}
			<MenuItem class="act-delete" icon={ICONS.delete} danger onselect={() => void remove(f)}
				>{t('fax.delete_menu')}</MenuItem
			>
		{/if}
	</MenuButton>
{/snippet}
{#snippet boxNameCell(b: FaxBox)}{b.name}{#if b.header}<span class="cell-sub">{b.header}</span>{/if}{/snippet}
{#snippet kindCell(b: FaxBox)}{t(KIND_KEY[b.kind])}{/snippet}
{#snippet numberCell(b: FaxBox)}{#if b.number}{b.number}{:else}<Empty
			word={t('common.none')}
		/>{/if}{/snippet}
{#snippet faxNumberCell(b: FaxBox)}{#if b.fax_number}{formatPhone(b.fax_number)}{:else}<Empty
			word={t('common.none')}
		/>{/if}{/snippet}
{#snippet unreadCell(b: FaxBox)}{#if b.unread}<a
			href={link(`${appPath(page.url.pathname)}?box=${b.id}&unread=1`)}>{formatNumber(b.unread)}</a
		>{:else}{formatNumber(0)}{/if}{/snippet}
{#snippet boxActionsCell(b: FaxBox)}
	<MenuButton kebab label={t('fax.box_actions_for', { name: b.name })}>
		<MenuItem class="act-edit" icon={ICONS.edit} onselect={() => (editing = b)}>{t('fax.edit_menu')}</MenuItem
		>
		<MenuItem class="act-delete" icon={ICONS.delete} danger onselect={() => void removeBox(b)}
			>{t('fax.delete_menu')}</MenuItem
		>
	</MenuButton>
{/snippet}
{#snippet didCell(d: DetectionRow)}
	{d.kind === 'line' ? t('fax.detection_line', { line: d.name }) : formatPhone(d.name)}
	{#if d.missed === 'unmatched'}
		<span class="detection-missed"
			>{t('fax.detection_missed_number', { count: String(d.count), unmatched: String(d.unmatched) })}</span
		>
	{:else if d.missed === 'matched'}
		<span class="detection-missed">{t('fax.detection_missed_line', { count: String(d.count) })}</span>
	{/if}
{/snippet}
{#snippet detectionBoxCell(d: DetectionRow)}{boxName.get(d.box_id) ?? d.box_name}{/snippet}
{#snippet detectionActionsCell(d: DetectionRow)}
	<MenuButton kebab label={t('fax.detection_actions_for', { number: detectionName(d) })}>
		<MenuItem class="act-delete" icon={ICONS.delete} danger onselect={() => void removeDetectionRow(d)}
			>{t('fax.detection_remove_menu')}</MenuItem
		>
	</MenuButton>
{/snippet}

<div class="page page-wide fax-page">
	<div class="page-head">
		<h1>{area && entry ? entryTitle(session.nav, area, entry, t(tabTitleKey)) : t(tabTitleKey)}</h1>
		{#if boxes.length}
			<div class="page-actions">
				<Button class="fax-send" variant="primary" icon={ICONS.send} onclick={() => (sending = true)}
					>{t('fax.send_menu')}</Button
				>
			</div>
		{/if}
	</div>
	{#if area && entry}<EntryTabs {area} {entry} />{/if}

	<Tabs {tabs} value={view.tab} label={t('fax.tabs_label')} onchange={setTab} />

	{#if view.tab !== 'boxes'}
		<section class="section" aria-labelledby="fax-list-title">
			<h2 id="fax-list-title" class="sr-only">
				{view.tab === 'sent' ? t('fax.tab_sent') : t('fax.tab_received')}
			</h2>
			<Toolbar>
				<Select
					class="fax-filter-box"
					small
					aria-label={t('fax.filter_box')}
					options={boxOptions}
					value={view.box}
					onchange={(e) => show({ box: e.currentTarget.value })}
				/>
				<Select
					class="fax-filter-status"
					small
					aria-label={t('fax.filter_status')}
					options={statusOptions}
					value={view.status}
					onchange={(e) => show({ status: e.currentTarget.value })}
				/>
				{#if view.tab === 'received'}
					<Checkbox
						class="fax-filter-unread"
						inline
						label={t('fax.unread_only')}
						checked={view.unread}
						onchange={(e) => show({ unread: e.currentTarget.checked })}
					/>
				{/if}
				{#snippet end()}
					{#if selection.size}
						<Button
							class="fax-delete-selected"
							variant="danger-quiet"
							icon={ICONS.delete}
							onclick={() => void removeSelected()}>{t('fax.delete_selected')}</Button
						>
					{/if}
				{/snippet}
			</Toolbar>
			{#if !loading && !loadError && (view.box || view.status || view.unread || total > PAGE_SIZE)}
				<div class="list-count" aria-live="polite">
					<CountLine
						text={t(pluralKey('fax.count_one', 'fax.count_other', total))}
						values={{ count: total }}
					/>
				</div>
			{/if}
			<div class="fax-table">
				<Table
					{rows}
					columns={view.tab === 'sent' ? sentColumns : receivedColumns}
					key={(f) => f.id}
					label={view.tab === 'sent' ? t('fax.tab_sent') : t('fax.tab_received')}
					selectable
					bind:selection
					selectLabel={(f) => t('fax.select_label', { id: f.id })}
					selectAllLabel={t('fax.select_all')}
					loading={loading && !rows.length}
					loadingText={t('fax.loading')}
					error={loadError}
					onretry={() => void loadFaxes()}
					{emptyText}
				/>
			</div>
			{#if total > PAGE_SIZE}
				<Pagination
					page={view.page}
					{total}
					pageSize={PAGE_SIZE}
					label={t('fax.pages_label')}
					onchange={(p) => show({ page: p })}
				/>
			{/if}
		</section>
	{:else}
		<section class="section" aria-labelledby="fax-boxes-title">
			<div class="section-head">
				<h2 id="fax-boxes-title">{t('fax.boxes_title')}</h2>
				{#if canEditBoxes}
					<Button class="fax-add-box" icon={ICONS.add} onclick={() => (editing = null)}
						>{t('fax.add_box')}</Button
					>
				{/if}
			</div>
			<p class="section-note">{t('fax.boxes_description')}</p>
			<Table
				rows={boxes}
				columns={boxColumns}
				key={(b) => b.id}
				label={t('fax.boxes_title')}
				loading={boxesLoading && !boxes.length}
				loadingText={t('fax.boxes_loading')}
				error={boxesError}
				onretry={() => void loadBoxes()}
				emptyText={t('fax.boxes_empty')}
			/>
		</section>
		{#if canSeeDetection}
			<section class="section" aria-labelledby="fax-detection-title">
				<div class="section-head">
					<h2 id="fax-detection-title">{t('fax.detection_title')}</h2>
					{#if canEditDetection && boxes.length}
						<Button class="fax-add-detection" icon={ICONS.add} onclick={() => (addingDetection = true)}
							>{t('fax.detection_add')}</Button
						>
					{/if}
				</div>
				<p class="section-note">{t('fax.detection_description')}</p>
				<Table
					rows={detection}
					columns={detectionColumns}
					key={(d) => d.key}
					label={t('fax.detection_title')}
					loading={detectionLoading && !detection.length}
					loadingText={t('fax.detection_loading')}
					error={detectionError}
					onretry={() => void loadDetection()}
					emptyText={t('fax.detection_empty')}
				/>
			</section>
		{/if}
	{/if}
</div>

{#if sending}
	<SendSheet
		{boxes}
		box={view.box}
		{limits}
		onclose={() => (sending = false)}
		onsent={(f) => {
			if (view.tab === 'sent' || f.status === 'sent') void loadFaxes();
			void loadBoxes();
		}}
	/>
{/if}
{#if editing !== undefined}
	<BoxSheet
		box={editing}
		{departments}
		{extensions}
		{people}
		onclose={() => (editing = undefined)}
		onsaved={() => void loadBoxes()}
	/>
{/if}
{#if addingDetection}
	<DetectionDialog
		dids={dids.filter((d) => !detection.some((x) => x.kind === 'number' && x.id === d.id))}
		lines={lines.filter((l) => !detection.some((x) => x.kind === 'line' && x.id === l.id))}
		{boxes}
		onclose={() => (addingDetection = false)}
		onsaved={() => void loadDetection()}
	/>
{/if}

<style>
	.detection-missed {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.list-count {
		margin: 0;
	}
	.section-head {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-3);
	}
	.section-head h2 {
		margin: 0;
	}
	.fax-page :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.fax-page :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
