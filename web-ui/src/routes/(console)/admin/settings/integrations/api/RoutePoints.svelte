<!--
  Route points on the API page (route.view): numbers whose calls an
  application decides through the call control API. A row gives the
  number and name, how long a call waits for the application, and where
  it goes when none decides. route.edit adds, changes and deletes them.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import { deleteRoutePoint, listRoutePoints, type RoutePoint } from '#lib/api/routepoints.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Table from '#lib/ui/Table.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import RoutePointSheet from './RoutePointSheet.svelte';

	const canEdit = canWrite('route.edit');

	let rows = $state.raw<RoutePoint[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);

	async function load() {
		loading = true;
		try {
			const page = await listRoutePoints({ limit: 500, offset: 0 });
			rows = page.items;
			total = page.total;
			loadError = null;
		} catch (err) {
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('route_points.list_failed');
		} finally {
			loading = false;
		}
	}

	$effect(() => void load());

	let editing = $state<RoutePoint | 'new' | null>(null);

	async function remove(p: RoutePoint) {
		const ok = await confirm({
			title: t('route_points.delete_title'),
			message: t('route_points.delete_confirm', { name: p.name, number: p.number }),
			confirmLabel: t('route_points.delete'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await deleteRoutePoint(p.id);
			toast.success(t('route_points.deleted_done', { name: p.name }));
			void load();
		} catch (err) {
			toast.error(err instanceof Error && err.message ? err.message : t('webhooks.action_failed'));
		}
	}

	const columns = $derived<Column<RoutePoint>[]>([
		{ id: 'number', label: t('route_points.number'), cell: numberCell, primary: true },
		{ id: 'name', label: t('route_points.name'), cell: nameCell },
		{ id: 'timeout', label: t('route_points.timeout'), cell: timeoutCell, class: 'col-nowrap' },
		{ id: 'fallback', label: t('route_points.fallback'), cell: fallbackCell },
		...(canEdit
			? [
					{
						id: 'actions',
						label: t('webhooks.actions'),
						labelHidden: true,
						cell: actionsCell,
						align: 'actions' as const
					}
				]
			: [])
	]);
</script>

{#snippet numberCell(p: RoutePoint)}<span class="mono">{p.number}</span>{/snippet}
{#snippet nameCell(p: RoutePoint)}{p.name}{/snippet}
{#snippet timeoutCell(p: RoutePoint)}{t('route_points.seconds', {
		count: formatNumber(p.timeout_seconds)
	})}{/snippet}
{#snippet fallbackCell(p: RoutePoint)}{#if p.fallback}<span class="mono"
			>{p.fallback.kind}:{p.fallback.id}</span
		>{:else}<Empty word={t('route_points.no_fallback')} />{/if}{/snippet}
{#snippet actionsCell(p: RoutePoint)}
	<MenuButton kebab label={t('route_points.actions_for', { name: p.name })}>
		<MenuItem class="act-edit" icon={ICONS.edit} onselect={() => (editing = p)}
			>{t('route_points.edit_menu')}</MenuItem
		>
		<MenuItem class="act-delete" icon={ICONS.delete} danger onselect={() => void remove(p)}
			>{t('route_points.delete_menu')}</MenuItem
		>
	</MenuButton>
{/snippet}

<section class="section route-points" aria-labelledby="route-points-title">
	<div class="section-head">
		<h4 id="route-points-title">{t('route_points.title')}</h4>
		{#if canEdit}
			<Button class="add-route-point" icon={ICONS.add} onclick={() => (editing = 'new')}
				>{t('route_points.add')}</Button
			>
		{/if}
	</div>
	<p class="section-note">{t('route_points.description')}</p>
	{#if !loading && !loadError}
		<CountLine
			text={t(pluralKey('route_points.count_one', 'route_points.count_other', total))}
			values={{ count: total }}
		/>
	{/if}
	<Table
		{rows}
		{columns}
		key={(p) => p.id}
		label={t('route_points.title')}
		loading={loading && !rows.length}
		loadingText={t('route_points.loading')}
		error={loadError}
		onretry={() => void load()}
		emptyText={t('route_points.empty')}
	/>
</section>

{#if editing}
	<RoutePointSheet
		point={editing === 'new' ? null : editing}
		onclose={() => (editing = null)}
		onsaved={(p) => {
			editing = null;
			toast.success(t('route_points.saved_done', { name: p.name }));
			void load();
		}}
	/>
{/if}

<style>
	.section-head {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-3);
	}
	.route-points :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
