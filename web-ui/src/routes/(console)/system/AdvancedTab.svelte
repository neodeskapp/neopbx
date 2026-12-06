<!--
  System › Advanced (docs/system.md): every documented setting of the
  server with its value, where the value comes from (saved in the console,
  the environment, the default) and whether a change needs a restart.
  Read only: environment settings are changed in the env file, saved ones
  on their pages. Secrets show only whether they are set. The search and
  the source filter go to the server; the descriptions are the settings
  table's English lines.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { SOURCES, listParameters, type Parameter } from '#lib/api/system.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText } from '#lib/people/step-up.svelte.ts';
	import Pagination from '#lib/ui/Pagination.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import SegmentedFilter from '#lib/ui/SegmentedFilter.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Tag from '#lib/ui/Tag.svelte';
	import type { Column } from '#lib/ui/table.ts';

	const PAGE_SIZE = 50;
	const SOURCE_KEY: Record<(typeof SOURCES)[number], string> = {
		saved: 'system.advanced.source_saved',
		environment: 'system.advanced.source_environment',
		default: 'system.advanced.source_default'
	};

	let q = $state('');
	let source = $state<'' | (typeof SOURCES)[number]>('');
	let pageNo = $state(1);
	let rows = $state.raw<Parameter[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let error = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const mine = ++generation;
		loading = true;
		try {
			const page = await listParameters({
				q: q.trim() || undefined,
				source: source || undefined,
				limit: PAGE_SIZE,
				offset: (pageNo - 1) * PAGE_SIZE
			});
			if (mine !== generation) return;
			rows = page.items;
			total = page.total;
			error = null;
		} catch (err) {
			if (mine !== generation) return;
			error = failureText(err, t('system.load_failed'));
		} finally {
			if (mine === generation) loading = false;
		}
	}
	$effect(() => {
		untrack(() => void load());
	});

	let timer: ReturnType<typeof setTimeout> | undefined;
	function search(value: string) {
		q = value;
		pageNo = 1;
		clearTimeout(timer);
		timer = setTimeout(() => void load(), 250);
	}
	$effect(() => () => clearTimeout(timer));

	const filters = $derived([
		{ value: '' as const, label: t('system.advanced.source_any') },
		...SOURCES.map((s) => ({ value: s, label: t(SOURCE_KEY[s]) }))
	]);

	const columns = $derived<Column<Parameter>[]>([
		{ id: 'name', label: t('system.advanced.col_name'), cell: nameCell, primary: true, minWidth: '17rem' },
		{ id: 'value', label: t('system.advanced.col_value'), cell: valueCell, minWidth: '10rem' },
		{ id: 'source', label: t('system.advanced.col_source'), cell: sourceCell },
		{ id: 'applies', label: t('system.advanced.col_applies'), cell: appliesCell, minWidth: '9rem' },
		{ id: 'about', label: t('system.advanced.col_about'), cell: aboutCell, minWidth: '16rem' }
	]);
</script>

{#snippet nameCell(p: Parameter)}<span class="mono name" dir="ltr">{p.name}</span>{/snippet}
{#snippet valueCell(p: Parameter)}
	{#if p.secret}
		{p.set ? t('system.advanced.secret_set') : t('system.advanced.secret_unset')}
	{:else if p.value}
		<span class="mono" dir="ltr">{p.value}</span>
	{:else}
		<span class="muted">{t('system.advanced.empty')}</span>
	{/if}
{/snippet}
{#snippet sourceCell(p: Parameter)}<Tag label={t(SOURCE_KEY[p.source])} />{/snippet}
{#snippet appliesCell(p: Parameter)}{p.restart
		? t('system.advanced.restart')
		: t('system.advanced.on_its_page')}{/snippet}
{#snippet aboutCell(p: Parameter)}<span lang="en" dir="ltr">{p.about}</span>{/snippet}

<section class="section" aria-labelledby="advanced-title">
	<h2 id="advanced-title">{t('system.advanced.title')}</h2>
	<p class="note">{t('system.advanced.desc')}</p>
	<div class="filters">
		<SearchField
			label={t('system.advanced.search')}
			value={q}
			oninput={(e) => search(e.currentTarget.value)}
		/>
		<SegmentedFilter
			label={t('system.advanced.source_filter')}
			options={filters}
			value={source}
			onchange={(v) => {
				source = v;
				pageNo = 1;
				void load();
			}}
		/>
	</div>
	<Table
		{rows}
		{columns}
		key={(p) => p.name}
		label={t('system.advanced.title')}
		loading={loading && !rows.length}
		loadingText={t('common.loading')}
		{error}
		onretry={() => void load()}
		emptyText={q || source ? t('system.advanced.none_match') : t('system.advanced.empty_list')}
	/>
	{#if total > PAGE_SIZE}
		<Pagination
			page={pageNo}
			{total}
			pageSize={PAGE_SIZE}
			label={t('system.advanced.pages')}
			onchange={(p) => {
				pageNo = p;
				void load();
			}}
		/>
	{/if}
</section>

<style>
	.section {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.note {
		margin: 0;
		color: var(--text-muted);
		max-width: var(--measure);
	}
	.filters {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-3);
		align-items: center;
	}
	.mono {
		font-family: var(--mono);
		overflow-wrap: anywhere;
	}
	.name {
		overflow-wrap: normal;
		white-space: nowrap;
	}
	.muted {
		color: var(--text-muted);
	}
</style>
