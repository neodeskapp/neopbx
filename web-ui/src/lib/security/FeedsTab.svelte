<!--
  Security › Feeds (server.config): lists of addresses to block that the
  server fetches from an address the admin names (GET /api/security/feeds).
  Add feed opens the sheet (FeedSheet); a row's menu fetches the list now,
  changes the feed or removes it (asks first). After a fetch the page says
  how many networks the list gave, or why it failed.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		deleteSecurityFeed,
		fetchSecurityFeed,
		listSecurityFeeds,
		type SecurityFeed,
		type SecurityFeedAnswer
	} from '#lib/api/security.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import FeedSheet from './FeedSheet.svelte';

	const writable = canWrite('server.config');

	let rows = $state.raw<SecurityFeed[]>([]);
	let loading = $state(true);
	let loadError = $state<string | null>(null);

	async function load() {
		loading = true;
		try {
			rows = (await listSecurityFeeds()).items;
			loadError = null;
		} catch (err) {
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('security.feeds_failed');
		} finally {
			loading = false;
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	let editing = $state<SecurityFeed | null>(null);
	let sheetOpen = $state(false);

	function report(a: SecurityFeedAnswer) {
		if (a.fetch_error) toast.error(t('security.feed_fetch_failed', { error: a.fetch_error }));
		else if (a.fetch) toast.success(t('security.feed_fetched', { count: formatNumber(a.fetch.entries) }));
	}

	function saved(a: SecurityFeedAnswer) {
		sheetOpen = false;
		editing = null;
		toast.success(t('security.feed_saved'));
		report(a);
		void load();
	}

	async function fetchNow(f: SecurityFeed) {
		try {
			report(await fetchSecurityFeed(f.id));
			void load();
		} catch (err) {
			toast.error(failureText(err, t('security.feed_fetch_error')) ?? t('security.feed_fetch_error'));
		}
	}

	async function remove(f: SecurityFeed) {
		const ok = await confirm({
			title: t('security.feed_remove_title'),
			message: t('security.feed_remove_confirm', { name: f.name }),
			confirmLabel: t('security.remove_go'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await withStepUp(() => deleteSecurityFeed(f.id));
			toast.success(t('security.feed_removed'));
			void load();
		} catch (err) {
			const message = failureText(err, t('security.feed_remove_failed'));
			if (message) toast.error(message);
		}
	}

	const columns = $derived<Column<SecurityFeed>[]>([
		{ id: 'name', label: t('security.col_name'), cell: nameCell, primary: true, minWidth: '14rem' },
		{ id: 'state', label: t('security.col_status'), cell: stateCell, class: 'col-nowrap' },
		{ id: 'entries', label: t('security.col_entries'), cell: entriesCell, align: 'num' as const },
		{ id: 'fetched', label: t('security.col_fetched'), cell: fetchedCell, class: 'col-nowrap' },
		{
			id: 'actions',
			label: t('security.col_actions'),
			labelHidden: true,
			cell: actionsCell,
			align: 'actions' as const
		}
	]);
</script>

{#snippet nameCell(f: SecurityFeed)}{f.name}<span class="cell-sub url">{f.url}</span>{/snippet}
{#snippet stateCell(f: SecurityFeed)}
	{#if !f.enabled}
		<Status tone="neutral" label={t('security.feed_off')} />
	{:else if f.last_error}
		<Status tone="danger" label={t('security.feed_failing')} title={f.last_error} />
	{:else}
		<Status tone="good" label={t('security.feed_on')} />
	{/if}
{/snippet}
{#snippet entriesCell(f: SecurityFeed)}{formatNumber(f.entry_count)}{/snippet}
{#snippet fetchedCell(f: SecurityFeed)}
	{#if f.fetched_at}<Time value={f.fetched_at} kind="dateTime" />{:else}{t(
			'security.feed_never_fetched'
		)}{/if}
{/snippet}
{#snippet actionsCell(f: SecurityFeed)}
	{#if writable}
		<MenuButton kebab label={t('security.feed_actions_for', { name: f.name })}>
			<MenuItem icon={ICONS.refresh} onselect={() => void fetchNow(f)}>{t('security.feed_fetch')}</MenuItem>
			<MenuItem
				icon={ICONS.edit}
				haspopup="dialog"
				onselect={() => {
					editing = f;
					sheetOpen = true;
				}}>{t('security.feed_edit')}</MenuItem
			>
			<MenuItem class="act-delete" icon={ICONS.delete} danger onselect={() => void remove(f)}
				>{t('security.remove')}</MenuItem
			>
		</MenuButton>
	{/if}
{/snippet}

<SettingsBody saveModel="none">
	<SettingsGroup id="feeds-list" title={t('security.feeds_title')} description={t('security.feeds_desc')}>
		{#snippet actions()}
			{#if writable}
				<Button
					class="add-feed"
					variant="primary"
					icon={ICONS.add}
					onclick={() => {
						editing = null;
						sheetOpen = true;
					}}>{t('security.feed_add')}</Button
				>
			{/if}
		{/snippet}
		<div class="group-body feeds-table">
			<Table
				{rows}
				{columns}
				key={(f) => f.id}
				label={t('security.feeds_title')}
				loading={loading && !rows.length}
				loadingText={t('security.feeds_loading')}
				error={loadError}
				onretry={() => void load()}
				emptyText={t('security.feeds_empty')}
			/>
		</div>
	</SettingsGroup>
</SettingsBody>

{#if sheetOpen}
	<FeedSheet
		feed={editing}
		onclose={() => {
			sheetOpen = false;
			editing = null;
		}}
		onsaved={saved}
	/>
{/if}
<StepUpHost />

<style>
	.group-body {
		padding-inline: var(--row-pad-x);
	}
	.feeds-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.url {
		overflow-wrap: anywhere;
	}
	.feeds-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
