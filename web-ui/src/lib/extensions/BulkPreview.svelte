<!--
  The preview of a bulk change (Add several, Import CSV): one row per
  extension with whether it will be made and why not, and a count line.
  rows come from lib/extensions/bulk.ts previewRows. withLine shows the
  file's line, withMore the person, department and DIDs of an import.
-->
<script lang="ts">
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import type { PreviewRow } from './bulk.ts';

	interface Props {
		rows: PreviewRow[];
		withLine?: boolean;
		withMore?: boolean;
	}

	let { rows, withLine = false, withMore = false }: Props = $props();

	const made = $derived(rows.filter((r) => r.ok).length);
	const left = $derived(rows.length - made);

	const columns = $derived<Column<PreviewRow>[]>([
		...(withLine
			? [{ id: 'line', label: t('extensions.col_line'), cell: lineCell, align: 'num' as const }]
			: []),
		{ id: 'number', label: t('extensions.col_number'), cell: numberCell, class: 'col-nowrap' },
		{ id: 'name', label: t('extensions.col_name'), cell: nameCell, minWidth: '10rem' },
		...(withMore
			? [
					{ id: 'department', label: t('extensions.col_department'), cell: departmentCell },
					{ id: 'dids', label: t('extensions.col_dids'), cell: didsCell }
				]
			: []),
		{ id: 'result', label: t('extensions.col_result'), cell: resultCell, minWidth: '12rem' }
	]);
</script>

{#snippet lineCell(r: PreviewRow)}{r.line}{/snippet}
{#snippet numberCell(r: PreviewRow)}{#if r.number}{r.number}{:else}<Empty />{/if}{/snippet}
{#snippet nameCell(r: PreviewRow)}
	<span class="cell-line"
		>{#if r.name}{r.name}{:else}<Empty />{/if}</span
	>
	{#if withMore}<span class="cell-sub">{r.person || t('extensions.no_person')}</span>{/if}
{/snippet}
{#snippet departmentCell(r: PreviewRow)}{r.department}{/snippet}
{#snippet didsCell(r: PreviewRow)}{#if r.dids.length}<bdi dir="ltr">{r.dids.join(', ')}</bdi>{:else}<Empty
		/>{/if}{/snippet}
{#snippet resultCell(r: PreviewRow)}
	<Status
		tone={r.ok ? 'good' : 'danger'}
		label={r.ok ? t('extensions.result_made') : t('extensions.result_left_out')}
	/>
	{#if r.note}<span class="cell-sub">{r.note}</span>{/if}
{/snippet}

<div class="bulk-preview">
	<div aria-live="polite">
		<CountLine
			text={t(
				left
					? pluralKey('extensions.preview_left_one', 'extensions.preview_left_other', left)
					: pluralKey('extensions.preview_all_one', 'extensions.preview_all_other', made)
			)}
			values={{ count: made, left }}
		/>
	</div>
	<Table
		{rows}
		{columns}
		key={(r) => r.key}
		label={t('extensions.preview')}
		emptyText={t('extensions.preview_empty')}
	/>
</div>

<style>
	.bulk-preview {
		display: grid;
		gap: var(--space-2);
	}
	.bulk-preview :global(.cell-line) {
		display: block;
	}
	.bulk-preview :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.bulk-preview :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
