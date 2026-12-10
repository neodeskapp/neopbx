<!--
  Which departments may use a trunk, each with its own number of calls at
  once (trunk.edit, PUT /api/trunks/{id}/departments). Without any, in
  single-company mode every department may use it; in multi-company mode
  none may (docs/calling.md).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { Department } from '#lib/api/departments.ts';
	import { setTrunkDepartments, type Trunk } from '#lib/api/trunks.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		trunk: Trunk;
		departments: Department[];
		onclose: () => void;
		onsaved: (t: Trunk) => void;
	}

	let { trunk, departments, onclose, onsaved }: Props = $props();

	type Row = { on: boolean; limit: string };

	const form = createForm<{ rows: Record<string, Row> }>({
		initial: untrack(() => {
			const rows: Record<string, Row> = {};
			for (const d of departments) {
				const a = trunk.departments.find((x) => x.department_id === d.id);
				rows[d.id] = { on: !!a, limit: a?.call_limit ? String(a.call_limit) : '' };
			}
			// An assignment to a department the person cannot see stays
			for (const a of trunk.departments)
				if (!rows[a.department_id])
					rows[a.department_id] = { on: true, limit: a.call_limit ? String(a.call_limit) : '' };
			return { rows };
		}),
		validate: (v) => {
			const bad = Object.values(v.rows).some((r) => {
				const n = Number(r.limit || 0);
				return r.on && !(Number.isInteger(n) && n >= 0 && n <= 10000);
			});
			return { rows: bad ? t('trunks.limit_invalid') : undefined };
		},
		submit: async (v) => {
			const list = Object.entries(v.rows)
				.filter(([, r]) => r.on)
				.map(([id, r]) => ({ department_id: id, call_limit: Number(r.limit || 0) }));
			const saved = await setTrunkDepartments(trunk.id, list);
			toast.success(t('trunks.departments_saved', { name: saved.name }));
			onsaved(saved);
			onclose();
		}
	});

	const nameOf = (id: string) => departments.find((d) => d.id === id)?.name ?? id;
</script>

<Sheet
	class="trunk-departments-sheet"
	title={t('trunks.departments_title')}
	subtitle={trunk.name}
	status={form.errors.rows ?? form.status.message}
	statusTone={form.errors.rows || form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<p class="note">{t('trunks.departments_note')}</p>
		<table class="assign">
			<thead>
				<tr>
					<th scope="col">{t('trunks.col_department')}</th>
					<th scope="col">{t('trunks.fact_call_limit')}</th>
				</tr>
			</thead>
			<tbody>
				{#each Object.entries(form.values.rows) as [id, row] (id)}
					<tr>
						<td><Checkbox label={nameOf(id)} bind:checked={row.on} /></td>
						<td>
							<Input
								width="short"
								inputmode="numeric"
								aria-label={t('trunks.limit_for', { name: nameOf(id) })}
								placeholder={t('trunks.no_limit')}
								disabled={!row.on}
								bind:value={row.limit}
							/>
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('trunks.save')}</Button>
	{/snippet}
</Sheet>

<style>
	.note {
		margin: 0 0 var(--space-3);
		color: var(--text-muted);
		font-size: var(--text-sm);
		max-width: var(--measure);
	}
	.assign {
		width: 100%;
		border-collapse: collapse;
	}
	.assign th {
		padding: var(--space-2) 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
		font-weight: var(--strong);
		text-align: start;
	}
	.assign td {
		padding: var(--space-1) 0;
		border-block-start: 1px solid var(--rule);
		vertical-align: middle;
	}
</style>
