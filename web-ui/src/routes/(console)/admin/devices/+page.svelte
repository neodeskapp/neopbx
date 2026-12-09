<!--
  Desk phones (/phones, device.view): four tabs in the address (?tab=).
  Phones lists the phones the permission reaches with model, MAC, device
  and extension, the last fetch and the state; the search finds a MAC in
  any form and the vendor filter narrows the list (GET /api/phones). A
  click opens the phone's page. Add phone (device.edit) opens the sheet.
  Supported phones is the catalogue with each model's capabilities and
  what each vendor leaves unconfirmed. Fetch log is every request of a
  phone. Provisioning settings (server.config) is the form of the
  server's provisioning settings.
-->
<script lang="ts">
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import {
		listModels,
		listPhones,
		listVendors,
		type Phone,
		type PhoneModel,
		type PhoneVendor
	} from '#lib/api/phones.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import FetchLog from '#lib/phones/FetchLog.svelte';
	import ModelCatalogue from '#lib/phones/ModelCatalogue.svelte';
	import PhoneSheet from '#lib/phones/PhoneSheet.svelte';
	import ProvisioningSettingsForm from '#lib/phones/ProvisioningSettingsForm.svelte';
	import {
		modelName,
		phoneState,
		phonesViewFromParams,
		phonesViewSearch,
		type PhonesTab,
		type PhonesView
	} from '#lib/phones/phones.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can, canWrite, session } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import Pagination from '#lib/ui/Pagination.svelte';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Tabs from '#lib/ui/Tabs.svelte';
	import Time from '#lib/ui/Time.svelte';
	import Toolbar from '#lib/ui/Toolbar.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import { ICONS } from '#lib/util/display.ts';

	const PAGE_SIZE = 50;

	const allowed = can('device.view');
	const canEdit = canWrite('device.edit');
	const canSettings = can('server.config');

	const view = $derived(phonesViewFromParams(page.url.searchParams));
	let searchInput = $state(untrack(() => view.search));

	function show(next: PhonesView, push = true) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/admin/devices${phonesViewSearch(next)}`), { replace: !push, reset: false });
	}

	$effect(() => {
		const q = searchInput.trim();
		if (q === untrack(() => view.search)) return;
		const timer = setTimeout(() => show({ ...untrack(() => view), search: q, page: 1 }, false), 250);
		return () => clearTimeout(timer);
	});
	$effect(() => {
		const q = view.search;
		untrack(() => {
			if (q !== searchInput.trim()) searchInput = q;
		});
	});

	const tabs = $derived([
		{ id: 'phones', label: t('phones.tab_phones') },
		{ id: 'models', label: t('phones.tab_models') },
		{ id: 'log', label: t('phones.tab_log') },
		...(canSettings ? [{ id: 'settings', label: t('phones.tab_settings') }] : [])
	]);

	/* ── The catalogue, for model names and the sheet ── */

	let models = $state.raw<PhoneModel[]>([]);
	let vendors = $state.raw<PhoneVendor[]>([]);
	$effect(() => {
		if (!allowed) return;
		const ctrl = new AbortController();
		listModels(ctrl.signal).then(
			(m) => (models = m),
			() => (models = [])
		);
		listVendors(ctrl.signal).then(
			(v) => (vendors = v),
			() => (vendors = [])
		);
		return () => ctrl.abort();
	});

	/* ── The phones ── */

	let rows = $state.raw<Phone[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		const v = view;
		loading = true;
		try {
			const result = await listPhones({
				search: v.search || undefined,
				vendor: v.vendor || undefined,
				limit: PAGE_SIZE,
				offset: (v.page - 1) * PAGE_SIZE
			});
			if (gen !== generation) return;
			rows = result.items;
			total = result.total;
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('phones.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		if (!allowed || view.tab !== 'phones') return;
		void view.search;
		void view.vendor;
		void view.page;
		untrack(() => void load());
	});

	const filtered = $derived(!!(view.search || view.vendor));
	const vendorOptions = $derived([
		{ value: '', label: t('phones.filter_vendor_any') },
		...vendors.map((v) => ({ value: v.id, label: v.name }))
	]);

	let adding = $state(false);

	function openRow(p: Phone) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/admin/devices/phones/${encodeURIComponent(p.id)}`));
	}

	const now = Date.now();
	const columns = $derived<Column<Phone>[]>([
		{ id: 'model', label: t('phones.col_model'), cell: modelCell, primary: true, minWidth: '12rem' },
		{ id: 'mac', label: t('phones.col_mac'), cell: macCell, class: 'col-nowrap' },
		{ id: 'device', label: t('phones.col_device'), cell: deviceCell },
		{ id: 'last', label: t('phones.col_last_fetch'), cell: lastCell, class: 'col-nowrap' },
		{ id: 'state', label: t('phones.col_state'), cell: stateCell, class: 'col-nowrap' }
	]);
</script>

{#snippet modelCell(p: Phone)}<span class="phone-model">{modelName(p.model, models)}</span>{/snippet}
{#snippet macCell(p: Phone)}<span class="mono" dir="ltr">{p.mac}</span>{/snippet}
{#snippet deviceCell(p: Phone)}
	{#if p.device_id}
		<span class="cell-line"
			>{t('phones.extension_line', { number: p.extension_number, name: p.extension_name })}</span
		>
		<span class="cell-sub">{p.device_name}</span>
	{:else}<Empty word={t('phones.no_device')} />{/if}
{/snippet}
{#snippet lastCell(p: Phone)}<Time value={p.last_fetch?.at ?? null} empty={t('phones.never')} />{/snippet}
{#snippet stateCell(p: Phone)}{@const s = phoneState(p, now)}<Status
		tone={s.tone}
		label={t(s.key)}
	/>{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide phones-page">
		<div class="page-head">
			<h1>{entryTitle(session.nav, 'admin', 'devices', t('server.nav.desk_phones'))}</h1>
			{#if canEdit && view.tab === 'phones'}
				<div class="page-actions">
					<Button class="add-phone" variant="primary" icon={ICONS.add} onclick={() => (adding = true)}
						>{t('phones.add')}</Button
					>
				</div>
			{/if}
		</div>
		<EntryTabs area="admin" entry="devices" />
		<ReadOnlyHint writes={['device.edit']} />

		<Tabs
			class="phones-tabs"
			{tabs}
			value={view.tab}
			label={t('phones.tabs')}
			onchange={(id) => show({ ...view, tab: id as PhonesTab, page: 1 })}
		/>

		{#if view.tab === 'phones'}
			<section class="section" aria-labelledby="phones-list-title">
				<h2 id="phones-list-title" class="sr-only">{t('phones.tab_phones')}</h2>
				<Toolbar class="phones-filters">
					{#snippet search()}<SearchField label={t('phones.search')} bind:value={searchInput} />{/snippet}
					<Select
						class="vendor-filter"
						aria-label={t('phones.filter_vendor')}
						options={vendorOptions}
						value={view.vendor}
						onchange={(e) => show({ ...view, vendor: e.currentTarget.value, page: 1 })}
					/>
					{#if filtered}
						<Button
							class="clear-filters"
							size="sm"
							variant="ghost"
							onclick={() => {
								searchInput = '';
								show({ ...view, search: '', vendor: '', page: 1 });
							}}>{t('phones.filters_clear')}</Button
						>
					{/if}
				</Toolbar>
				{#if !loading && !loadError && (view.search || view.vendor || total > PAGE_SIZE)}
					<div class="list-count" aria-live="polite">
						<CountLine
							text={t(pluralKey('phones.count_one', 'phones.count_other', total))}
							values={{ count: total }}
						/>
					</div>
				{/if}
				<div class="phones-table">
					<Table
						rows={loading && !rows.length ? [] : rows}
						{columns}
						key={(p) => p.id}
						label={t('phones.tab_phones')}
						onrowclick={openRow}
						loading={loading && !rows.length}
						loadingText={t('phones.loading')}
						error={loadError}
						onretry={() => void load()}
						emptyText={filtered ? t('phones.none_match') : t('phones.empty')}
					/>
				</div>
				{#if total > PAGE_SIZE}
					<Pagination
						page={view.page}
						{total}
						pageSize={PAGE_SIZE}
						label={t('phones.pages')}
						onchange={(p) => show({ ...view, page: p })}
					/>
				{/if}
			</section>
		{:else if view.tab === 'models'}
			<ModelCatalogue {vendors} {models} />
		{:else if view.tab === 'log'}
			<FetchLog />
		{:else if view.tab === 'settings' && canSettings}
			<ProvisioningSettingsForm />
		{/if}
	</div>

	{#if adding}
		<PhoneSheet
			phone={null}
			{models}
			{vendors}
			onclose={() => (adding = false)}
			onsaved={(p) => openRow(p)}
		/>
	{/if}
	<StepUpHost />
{/if}

<style>
	.list-count {
		margin: 0;
	}
	.phones-table :global(.phone-model) {
		font-weight: 600;
	}
	.phones-table :global(.cell-line) {
		display: block;
	}
	.phones-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.phones-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
	@media (max-width: 640px) {
		.phones-page :global(.phones-filters > .form-select) {
			flex: 1 1 100%;
			width: 100%;
		}
	}
</style>
