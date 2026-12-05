<!--
  Security › Addresses (server.config): the state of the protection
  (GET /api/security/status) and the list of blocked and allowed
  addresses (GET /api/security/addresses), filtered by what an entry does
  and a search. Add address opens the sheet (AddressSheet); a row's menu
  changes when the entry ends or removes it (asks first). The check below
  says what the list does with one address. Changes need the password
  again (StepUpHost); the server refuses any change that would block this
  browser's own address.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		checkSecurityAddress,
		deleteSecurityAddress,
		getSecurityStatus,
		listSecurityAddresses,
		updateSecurityAddress,
		type SecurityCheck,
		type SecurityEntry,
		type SecurityStatus
	} from '#lib/api/security.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import Pagination from '#lib/ui/Pagination.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import SegmentedFilter from '#lib/ui/SegmentedFilter.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import AddressSheet from './AddressSheet.svelte';
	import {
		EXPIRY_CHOICES,
		EXPIRY_KEY,
		SOURCE_KEY,
		automatic,
		entryStatus,
		expiresAt,
		type ExpiryChoice
	} from './security.ts';

	const writable = canWrite('server.config');
	const PAGE_SIZE = 50;

	let status = $state.raw<SecurityStatus | null>(null);
	let rows = $state.raw<SecurityEntry[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let filter = $state<'' | 'block' | 'allow'>('');
	let search = $state('');
	let page = $state(1);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		loading = true;
		try {
			const [list, st] = await Promise.all([
				listSecurityAddresses({
					limit: PAGE_SIZE,
					offset: (page - 1) * PAGE_SIZE,
					action: filter,
					q: search.trim()
				}),
				getSecurityStatus()
			]);
			if (gen !== generation) return;
			rows = list.items;
			total = list.total;
			status = st;
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('security.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		void filter;
		void search;
		void page;
		untrack(() => void load());
	});

	let adding = $state(false);
	let changing = $state<SecurityEntry | null>(null);
	let changeExpiry = $state<ExpiryChoice>('never');
	let changeBusy = $state(false);
	let changeMessage = $state('');

	function added() {
		adding = false;
		toast.success(t('security.added'));
		void load();
	}

	async function saveExpiry() {
		if (!changing) return;
		changeBusy = true;
		changeMessage = '';
		try {
			const id = changing.id;
			await withStepUp(() => updateSecurityAddress(id, { expires_at: expiresAt(changeExpiry) }));
			changing = null;
			toast.success(t('security.expiry_saved'));
			void load();
		} catch (err) {
			changeMessage = failureText(err, t('security.expiry_failed')) ?? '';
		} finally {
			changeBusy = false;
		}
	}

	async function remove(e: SecurityEntry) {
		const ok = await confirm({
			title: t('security.remove_title'),
			message: t(e.action === 'block' ? 'security.remove_confirm_block' : 'security.remove_confirm_allow', {
				address: e.address
			}),
			confirmLabel: t('security.remove_go'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await withStepUp(() => deleteSecurityAddress(e.id));
			toast.success(t('security.removed'));
			void load();
		} catch (err) {
			const message = failureText(err, t('security.remove_failed'));
			if (message) toast.error(message);
		}
	}

	let checkAddress = $state('');
	let checking = $state(false);
	let checkResult = $state<SecurityCheck | null>(null);
	let checkMessage = $state('');

	async function check() {
		checkResult = null;
		checkMessage = '';
		if (!checkAddress.trim()) return;
		checking = true;
		try {
			checkResult = await checkSecurityAddress(checkAddress.trim());
		} catch (err) {
			checkMessage = err instanceof ApiError && err.message ? err.message : t('security.check_failed');
		} finally {
			checking = false;
		}
	}

	const checkLine = $derived.by(() => {
		if (!checkResult) return '';
		const key =
			checkResult.action === 'block'
				? 'security.check_blocked'
				: checkResult.action === 'allow'
					? 'security.check_allowed'
					: 'security.check_none';
		return t(key, { address: checkResult.address });
	});

	const filters = $derived([
		{ value: '' as const, label: t('security.filter_all') },
		{ value: 'block' as const, label: t('security.filter_blocked') },
		{ value: 'allow' as const, label: t('security.filter_allowed') }
	]);
	const expiryOptions = $derived(EXPIRY_CHOICES.map((c) => ({ value: c, label: t(EXPIRY_KEY[c]) })));

	const columns = $derived<Column<SecurityEntry>[]>([
		{ id: 'address', label: t('security.col_address'), cell: addressCell, primary: true, minWidth: '12rem' },
		{ id: 'status', label: t('security.col_status'), cell: statusCell, class: 'col-nowrap' },
		{ id: 'reason', label: t('security.col_reason'), cell: reasonCell, minWidth: '12rem' },
		{ id: 'expires', label: t('security.col_expires'), cell: expiresCell, class: 'col-nowrap' },
		{
			id: 'actions',
			label: t('security.col_actions'),
			labelHidden: true,
			cell: actionsCell,
			align: 'actions' as const
		}
	]);
</script>

{#snippet addressCell(e: SecurityEntry)}<span class="mono">{e.address}</span>{/snippet}
{#snippet statusCell(e: SecurityEntry)}
	{@const s = entryStatus(e)}
	<Status tone={s.tone} label={t(s.key)} />
{/snippet}
{#snippet reasonCell(e: SecurityEntry)}
	{#if e.reason}{e.reason}{:else}{t(SOURCE_KEY[e.source])}{/if}
	<span class="cell-sub">
		{#if automatic(e.source)}{t('security.added_automatically')}{:else if e.created_by_name}{t(
				'security.added_by',
				{
					name: e.created_by_name
				}
			)}{/if}
		<Time value={e.created_at} kind="dateTime" relative={false} />
	</span>
{/snippet}
{#snippet expiresCell(e: SecurityEntry)}<Time
		value={e.expires_at}
		kind="dateTime"
		relative={false}
		empty={t('security.never')}
	/>{/snippet}
{#snippet actionsCell(e: SecurityEntry)}
	{#if writable}
		<MenuButton kebab label={t('security.actions_for', { address: e.address })}>
			<MenuItem
				icon={ICONS.edit}
				haspopup="dialog"
				onselect={() => {
					changing = e;
					changeExpiry = 'never';
					changeMessage = '';
				}}>{t('security.change_expiry')}</MenuItem
			>
			<MenuItem class="act-delete" icon={ICONS.delete} danger onselect={() => void remove(e)}
				>{t('security.remove')}</MenuItem
			>
		</MenuButton>
	{/if}
{/snippet}

<SettingsBody saveModel="none">
	{#if status}
		{#if status.sip_events === 'disconnected'}
			<Notice tone="warning" message={t('security.sip_events_disconnected')} />
		{:else if status.sip_events === 'off'}
			<Notice tone="info" message={t('security.sip_events_off')} />
		{/if}
		{#if status.acl_left_out > 0}
			<Notice
				tone="warning"
				message={t(
					pluralKey('security.acl_left_out_one', 'security.acl_left_out_other', status.acl_left_out),
					{
						count: formatNumber(status.acl_left_out)
					}
				)}
			/>
		{/if}
	{/if}

	<SettingsGroup
		id="addresses-list"
		title={t('security.addresses_title')}
		description={t('security.addresses_desc')}
	>
		{#snippet actions()}
			{#if writable}
				<Button class="add-address" variant="primary" icon={ICONS.add} onclick={() => (adding = true)}
					>{t('security.add')}</Button
				>
			{/if}
		{/snippet}
		<div class="group-body">
			{#if status}
				<p class="note your-address">
					{t('security.your_address', { address: status.your_address })}
					{#if status.your_address_known}{t('security.your_address_known')}{/if}
				</p>
			{/if}
			<div class="toolbar">
				<SegmentedFilter
					label={t('security.filter_label')}
					options={filters}
					value={filter}
					onchange={(v) => {
						filter = v;
						page = 1;
					}}
				/>
				<SearchField label={t('security.search')} bind:value={search} small />
			</div>
			{#if !loading && !loadError && total > 0}
				<div class="list-count" aria-live="polite">
					<CountLine
						text={t(pluralKey('security.count_one', 'security.count_other', total))}
						values={{ count: total }}
					/>
				</div>
			{/if}
			<div class="addresses-table">
				<Table
					{rows}
					{columns}
					key={(e) => e.id}
					label={t('security.addresses_title')}
					loading={loading && !rows.length}
					loadingText={t('security.loading')}
					error={loadError}
					onretry={() => void load()}
					emptyText={filter || search.trim() ? t('security.empty_filtered') : t('security.empty')}
				/>
			</div>
			{#if total > PAGE_SIZE}
				<Pagination
					{page}
					pageCount={Math.ceil(total / PAGE_SIZE)}
					{total}
					pageSize={PAGE_SIZE}
					onchange={(p) => (page = p)}
				/>
			{/if}
		</div>
	</SettingsGroup>

	<SettingsGroup id="address-check" title={t('security.check_title')} description={t('security.check_desc')}>
		<form
			class="group-body check-form"
			onsubmit={(e) => {
				e.preventDefault();
				void check();
			}}
		>
			<Field label={t('security.check_field')}>
				{#snippet children(f)}
					<Input
						id={f.id}
						describedby={f.describedby}
						bind:value={checkAddress}
						width="host"
						autocomplete="off"
					/>
				{/snippet}
			</Field>
			<div>
				<Button type="submit" icon={ICONS.search} busy={checking}>{t('security.check_go')}</Button>
			</div>
			{#if checkResult}
				<p class="check-result" aria-live="polite">
					<Status
						tone={checkResult.action === 'block'
							? 'danger'
							: checkResult.action === 'allow'
								? 'good'
								: 'neutral'}
						label={checkLine}
					/>
					{#if checkResult.known}<span class="cell-sub">{t('security.check_known')}</span>{/if}
				</p>
			{/if}
			<FormStatus message={checkMessage} tone="error" />
		</form>
	</SettingsGroup>
	<p class="note escape">{t('security.escape_hint')}</p>
</SettingsBody>

{#if adding}
	<AddressSheet yourAddress={status?.your_address ?? ''} onclose={() => (adding = false)} onadded={added} />
{/if}
<Dialog
	open={!!changing}
	title={t('security.expiry_title')}
	onclose={() => (changing = null)}
	beforeclose={() => !changeBusy}
>
	{#if changing}
		<p class="note">{changing.address}</p>
		<Field label={t('security.field_expiry')}>
			{#snippet children(f)}
				<Select
					id={f.id}
					describedby={f.describedby}
					options={expiryOptions}
					bind:value={changeExpiry}
					width="medium"
				/>
			{/snippet}
		</Field>
		<FormStatus message={changeMessage} tone="error" />
	{/if}
	{#snippet footer()}
		<Button onclick={() => (changing = null)} disabled={changeBusy}>{t('common.cancel')}</Button>
		<Button variant="primary" busy={changeBusy} onclick={() => void saveExpiry()}>{t('security.save')}</Button
		>
	{/snippet}
</Dialog>
<StepUpHost />

<style>
	.group-body {
		padding-inline: var(--row-pad-x);
	}
	.toolbar {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2) var(--space-3);
		align-items: center;
		margin-block-end: var(--space-3);
	}
	.note {
		margin: 0 0 var(--space-3);
		max-width: var(--measure);
		color: var(--text-muted);
		overflow-wrap: anywhere;
	}
	.escape {
		margin-block-start: var(--space-4);
		font-size: var(--text-sm);
	}
	.mono {
		font-family: var(--font-mono);
		overflow-wrap: anywhere;
	}
	.addresses-table :global(.cell-sub),
	.check-result .cell-sub {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.addresses-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
	.check-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.check-result {
		margin: 0;
	}
</style>
