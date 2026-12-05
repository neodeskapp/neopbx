<!--
  Panel access of a role or one account: per console section, no cap or a
  level (no access, read, read and change). Panel access only lowers what
  the permissions allow (docs/accounts.md); an account's row wins over its
  roles' rows. With `save` the levels are Selects and one Save sends all
  rows (the server replaces them); without it they are words.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { Level, PanelAccessRows } from '#lib/api/users.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import SaveBar from '#lib/ui/SaveBar.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Table from '#lib/ui/Table.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import States from '#lib/ui/States.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { LEVEL_KEY, SECTION_KEY } from './labels.ts';

	interface Props {
		load: () => Promise<PanelAccessRows>;
		/** Saves all rows; left out: read only */
		save?: (sections: Record<string, Level>) => Promise<PanelAccessRows>;
		/** The form's id prefix, unique on the page */
		id: string;
	}

	let { load, save, id }: Props = $props();

	const SECTIONS = Object.keys(SECTION_KEY);

	let loaded = $state(false);
	let error = $state<string | null>(null);

	const empty = (): Record<string, '' | Level> => Object.fromEntries(SECTIONS.map((s) => [s, '']));
	const rowsOf = (r: PanelAccessRows): Record<string, '' | Level> => ({ ...empty(), ...r.sections });

	const form = createForm({
		id: `${untrack(() => id)}-form`,
		initial: empty(),
		submit: async (v) => {
			if (!save) return;
			const sections: Record<string, Level> = {};
			for (const [k, level] of Object.entries(v)) if (level) sections[k] = level;
			return rowsOf(await save(sections));
		},
		savedMessage: t('access.saved')
	});

	async function refresh() {
		try {
			form.reset(rowsOf(await load()));
			error = null;
			loaded = true;
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('access.load_failed');
		}
	}

	$effect(() => {
		untrack(() => void refresh());
	});

	const options = $derived([
		{ value: '', label: t('access.no_cap') },
		{ value: 'none', label: t(LEVEL_KEY.none ?? '') },
		{ value: 'read', label: t(LEVEL_KEY.read ?? '') },
		{ value: 'write', label: t(LEVEL_KEY.write ?? '') }
	]);
	const columns = $derived<Column<string>[]>([
		{ id: 'section', label: t('access.col_section'), cell: sectionCell, primary: true },
		{ id: 'level', label: t('access.col_level'), cell: levelCell }
	]);
	const capped = $derived(SECTIONS.filter((s) => form.values[s]).length);
</script>

{#snippet sectionCell(section: string)}{t(SECTION_KEY[section] ?? section)}{/snippet}

{#snippet levelCell(section: string)}
	{@const name = t(SECTION_KEY[section] ?? section)}
	{#if save}
		<Select
			small
			aria-label={t('access.level_for', { section: name })}
			{options}
			bind:value={form.values[section]}
		/>
	{:else}
		{@const level = form.values[section]}
		<span class={[!level && 'text-muted']}>{level ? t(LEVEL_KEY[level] ?? '') : t('access.no_cap')}</span>
	{/if}
{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void refresh()} />
{:else if !loaded}
	<States kind="loading" lines={4} />
{:else}
	<form id={form.id} class="panel-access" onsubmit={form.onsubmit} novalidate>
		{#if !save}
			<p class="note">
				{capped ? tn('access.capped_one', 'access.capped_other', capped) : t('access.none_capped')}
			</p>
		{/if}
		<Table rows={SECTIONS} {columns} key={(s) => s} label={t('access.title')} />
		{#if save}
			<p class="note">{t('access.effect')}</p>
			<SaveBar {form} label={t('access.save')} />
		{/if}
	</form>
{/if}

<style>
	.panel-access {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
		max-width: 40rem;
	}
	.note {
		margin: 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
