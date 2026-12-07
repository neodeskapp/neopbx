<!--
  Trunks (/trunks, trunk.view): the server's lines to providers, each with
  its live state (GET /api/trunks/{id}/status every 15 seconds: whether
  the registration holds, calls up, why it last failed). Trunks belong to
  the server, so only a system role adds, changes and removes them
  (trunk.edit); a department role sees the trunks its departments may
  use. Add trunk opens the guided sheet (TrunkCreateSheet). A click on a
  row opens the trunk's page; the row menu turns it on or off, sends its
  registration again and deletes it.
-->
<script lang="ts">
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import { untrack } from 'svelte';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import {
		deleteTrunk,
		getTrunkStatus,
		listProviders,
		listTrunks,
		registerTrunk,
		updateTrunk,
		type Provider,
		type Trunk,
		type TrunkStatus
	} from '#lib/api/trunks.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { poll } from '#lib/state/live.ts';
	import { can, canWrite, session } from '#lib/state/session.svelte.ts';
	import { directionKey, templateName, trunkState } from '#lib/trunks/trunks.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuDivider from '#lib/ui/MenuDivider.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import TrunkCreateSheet from './TrunkCreateSheet.svelte';

	const allowed = can('trunk.view');
	const canEdit = canWrite('trunk.edit');

	let rows = $state.raw<Trunk[]>([]);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let providers = $state.raw<Provider[]>([]);
	let statuses = $state.raw<Record<string, TrunkStatus>>({});
	let generation = 0;

	async function load() {
		const gen = ++generation;
		loading = true;
		try {
			const page = await listTrunks();
			if (gen !== generation) return;
			rows = page.items;
			loadError = null;
			void loadStatuses();
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('trunks.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	async function loadStatuses() {
		const list = rows;
		const got = await Promise.all(list.map((r) => getTrunkStatus(r.id).catch(() => null)));
		const next: Record<string, TrunkStatus> = {};
		list.forEach((r, i) => {
			const s = got[i];
			if (s) next[r.id] = s;
		});
		statuses = next;
	}

	$effect(() => {
		if (!allowed) return;
		untrack(() => void load());
		const ctrl = new AbortController();
		listProviders(ctrl.signal).then(
			(p) => (providers = p.items),
			() => (providers = [])
		);
		// The state of each trunk, while the page is open
		const stop = poll(() => (rows.length ? loadStatuses() : Promise.resolve()), {
			every: 15_000,
			immediate: false
		});
		return () => {
			ctrl.abort();
			stop();
		};
	});

	let adding = $state(false);

	function openRow(tr: Trunk) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(`/admin/lines/providers/${encodeURIComponent(tr.id)}`));
	}

	const failed = (err: unknown, fallback: string) =>
		toast.error(err instanceof Error && err.message ? err.message : fallback);

	async function setEnabled(tr: Trunk, enabled: boolean) {
		if (!enabled) {
			const ok = await confirm({
				title: t('trunks.disable_title'),
				message: t('trunks.disable_confirm', { name: tr.name }),
				confirmLabel: t('trunks.disable'),
				confirmIcon: ICONS.disable,
				danger: true
			});
			if (!ok) return;
		}
		try {
			await updateTrunk(tr.id, { enabled });
			toast.success(t(enabled ? 'trunks.enabled_done' : 'trunks.disabled_done', { name: tr.name }));
			void load();
		} catch (err) {
			failed(err, t('trunks.action_failed'));
		}
	}

	async function register(tr: Trunk) {
		try {
			await registerTrunk(tr.id);
			toast.success(t('trunks.register_sent', { name: tr.name }));
			setTimeout(() => void loadStatuses(), 3000);
		} catch (err) {
			failed(err, t('trunks.action_failed'));
		}
	}

	async function remove(tr: Trunk) {
		const ok = await confirm({
			title: t('trunks.delete_title'),
			message: t('trunks.delete_confirm', { name: tr.name }),
			confirmLabel: t('trunks.delete'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await deleteTrunk(tr.id);
			toast.success(t('trunks.deleted_done', { name: tr.name }));
			void load();
		} catch (err) {
			failed(err, t('trunks.action_failed'));
		}
	}

	const columns = $derived<Column<Trunk>[]>([
		{ id: 'name', label: t('trunks.col_name'), cell: nameCell, primary: true, minWidth: '14rem' },
		{ id: 'state', label: t('trunks.col_state'), cell: stateCell, class: 'col-nowrap' },
		{ id: 'calls', label: t('trunks.col_calls'), cell: callsCell, align: 'num' },
		{ id: 'error', label: t('trunks.col_last_error'), cell: errorCell, minWidth: '12rem' },
		{ id: 'direction', label: t('trunks.col_direction'), cell: directionCell, class: 'col-nowrap' },
		{ id: 'actions', label: t('trunks.actions'), labelHidden: true, cell: actionsCell, align: 'actions' }
	]);
</script>

{#snippet nameCell(tr: Trunk)}
	<span class="trunk-name">{tr.name}</span>
	<span class="cell-sub">{templateName(tr, providers) || t('trunks.generic')}</span>
{/snippet}

{#snippet stateCell(tr: Trunk)}{@const s = trunkState(tr, statuses[tr.id] ?? null)}<Status
		tone={s.tone}
		label={t(s.key)}
	/>{/snippet}

{#snippet callsCell(tr: Trunk)}{@const s = statuses[tr.id]}{#if s}{tr.call_limit
			? t('trunks.calls_of', { calls: formatNumber(s.calls_up), limit: formatNumber(tr.call_limit) })
			: formatNumber(s.calls_up)}{:else}<Empty />{/if}{/snippet}

{#snippet errorCell(tr: Trunk)}{@const s = statuses[tr.id]}{#if s?.last_error}<span class="mono"
			>{s.last_error}</span
		>
		<span class="cell-sub"><Time value={s.last_error_at} /></span>{:else}<Empty
			word={t('trunks.no_error')}
		/>{/if}{/snippet}

{#snippet directionCell(tr: Trunk)}{t(directionKey(tr))}{/snippet}

{#snippet actionsCell(tr: Trunk)}
	<MenuButton kebab label={t('trunks.actions_for', { name: tr.name })}>
		<MenuItem icon={ICONS.open} onselect={() => openRow(tr)}>{t('trunks.open')}</MenuItem>
		{#if canEdit}
			{#if tr.enabled}
				<MenuItem icon={ICONS.refresh} onselect={() => void register(tr)}>{t('trunks.register')}</MenuItem>
				<MenuItem icon={ICONS.disable} onselect={() => void setEnabled(tr, false)}
					>{t('trunks.disable_menu')}</MenuItem
				>
			{:else}
				<MenuItem icon={ICONS.enable} onselect={() => void setEnabled(tr, true)}
					>{t('trunks.enable')}</MenuItem
				>
			{/if}
			<MenuDivider />
			<MenuItem icon={ICONS.delete} danger onselect={() => void remove(tr)}
				>{t('trunks.delete_menu')}</MenuItem
			>
		{/if}
	</MenuButton>
{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide trunks-page">
		<div class="page-head">
			<h1>{entryTitle(session.nav, 'admin', 'lines', t('server.nav.providers'))}</h1>
			{#if canEdit}
				<div class="page-actions">
					<Button class="add-trunk" variant="primary" icon={ICONS.add} onclick={() => (adding = true)}
						>{t('trunks.add')}</Button
					>
				</div>
			{/if}
		</div>
		<EntryTabs area="admin" entry="lines" />
		<ReadOnlyHint writes={['trunk.edit']} />

		<section class="section" aria-labelledby="trunks-title">
			<h2 id="trunks-title" class="sr-only">{t('server.nav.providers')}</h2>
			{#if !loading && !loadError}
				<div class="list-count" aria-live="polite">
					<CountLine
						text={t(pluralKey('trunks.count_one', 'trunks.count_other', rows.length))}
						values={{ count: rows.length }}
					/>
				</div>
			{/if}
			<div class="trunks-table">
				<Table
					{rows}
					{columns}
					key={(tr) => tr.id}
					label={t('server.nav.providers')}
					onrowclick={openRow}
					loading={loading && !rows.length}
					loadingText={t('trunks.loading')}
					error={loadError}
					onretry={() => void load()}
					emptyText={canEdit ? t('trunks.empty') : t('trunks.empty_read')}
				/>
			</div>
		</section>
	</div>

	{#if adding}
		<TrunkCreateSheet
			{providers}
			onclose={() => (adding = false)}
			onsaved={(tr) => {
				void load();
				openRow(tr);
			}}
		/>
	{/if}
{/if}

<style>
	.list-count {
		margin: 0;
	}
	.trunks-table :global(.trunk-name) {
		font-weight: 600;
	}
	.trunks-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
		font-weight: 400;
	}
	.trunks-table :global(.mono) {
		font-family: var(--mono);
		font-size: var(--text-sm);
	}
	.trunks-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
	@media (pointer: coarse) {
		.trunks-table :global(.row-open) {
			display: inline-flex;
			flex-direction: column;
			justify-content: center;
			min-height: 44px;
		}
	}
</style>
