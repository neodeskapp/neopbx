<!--
  The group map of a provider or the directory: one row per rule with the
  group as the provider or the directory names it, the role its people
  get, and for a department role the department. Add puts an empty rule
  at the end and moves the focus there; Remove takes a rule out. A rule
  that is not complete says why under its row (ruleProblems).

    <GroupMapEditor id="ldap-map" rows={v.group_map} roles={roleOptions}
        departments={deptOptions} systemRoles={['system_admin']}
        onchange={(rows) => draft.set('group_map', rows)} />
-->
<script lang="ts">
	import { tick } from 'svelte';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import IconButton from '#lib/ui/IconButton.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import { ICONS } from '#lib/util/display.ts';
	import { ruleProblems, type RuleRow } from './identity.ts';

	interface Option {
		value: string;
		label: string;
	}

	interface Props {
		id: string;
		rows: readonly RuleRow[];
		onchange: (rows: RuleRow[]) => void;
		roles: Option[];
		departments: Option[];
		/** The role keys that are system roles: they take no department */
		systemRoles: readonly string[];
		describedby?: string | undefined;
		disabled?: boolean;
	}

	let {
		id,
		rows,
		onchange,
		roles,
		departments,
		systemRoles,
		describedby,
		disabled = false
	}: Props = $props();

	const problems = $derived(ruleProblems(rows, systemRoles));

	function change(i: number, patch: Partial<RuleRow>) {
		onchange(rows.map((r, n) => (n === i ? { ...r, ...patch } : { ...r })));
	}

	async function add() {
		onchange([
			...rows.map((r) => ({ ...r })),
			{ group: '', role: roles[0]?.value ?? '', department_id: departments[0]?.value ?? '' }
		]);
		await tick();
		document.getElementById(`${id}-${rows.length - 1}-group`)?.focus();
	}

	async function remove(i: number) {
		onchange(rows.filter((_, n) => n !== i).map((r) => ({ ...r })));
		await tick();
		const next =
			document.getElementById(`${id}-${Math.min(i, rows.length - 1)}-group`) ??
			document.getElementById(`${id}-add`);
		next?.focus();
	}
</script>

<div class="group-map" {id} role="group" aria-describedby={describedby}>
	{#if rows.length}
		<ol class="map-rows">
			{#each rows as row, i (i)}
				{@const n = formatNumber(i + 1)}
				{@const problem = problems[i] ? t(problems[i]) : ''}
				<li class="map-row">
					<div class="map-fields">
						<Input
							id={`${id}-${i}-group`}
							value={row.group}
							{disabled}
							aria-label={t('identity.rule_group_n', { n })}
							invalid={!!problems[i] && !row.group.trim()}
							describedby={problem ? `${id}-${i}-error` : undefined}
							spellcheck={false}
							autocomplete="off"
							oninput={(e) => change(i, { group: (e.currentTarget as HTMLInputElement).value })}
						/>
						<Select
							id={`${id}-${i}-role`}
							options={roles}
							value={row.role}
							{disabled}
							aria-label={t('identity.rule_role_n', { n })}
							onchange={(e) => change(i, { role: (e.currentTarget as HTMLSelectElement).value })}
						/>
						{#if !systemRoles.includes(row.role)}
							<Select
								id={`${id}-${i}-department`}
								options={departments}
								value={row.department_id}
								{disabled}
								aria-label={t('identity.rule_department_n', { n })}
								onchange={(e) => change(i, { department_id: (e.currentTarget as HTMLSelectElement).value })}
							/>
						{:else}
							<p class="map-everywhere">{t('identity.rule_everywhere')}</p>
						{/if}
					</div>
					<IconButton
						icon={ICONS.delete}
						label={t('identity.rule_remove_n', { n })}
						{disabled}
						onclick={() => void remove(i)}
					/>
					{#if problem}<p class="map-error" id={`${id}-${i}-error`}>{problem}</p>{/if}
				</li>
			{/each}
		</ol>
	{:else}
		<p class="map-empty">{t('identity.rules_empty')}</p>
	{/if}
	<div class="map-add">
		<Button id={`${id}-add`} icon={ICONS.add} size="sm" {disabled} onclick={() => void add()}
			>{t('identity.rule_add')}</Button
		>
	</div>
</div>

<style>
	.group-map {
		container-type: inline-size;
		display: flex;
		flex-direction: column;
		gap: var(--space-2);
	}
	.map-rows {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
		margin: 0;
		padding: 0;
		list-style: none;
	}
	.map-row {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto;
		gap: var(--space-1) var(--space-2);
		align-items: start;
	}
	.map-fields {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: var(--space-2);
	}
	@container (min-width: 560px) {
		.map-fields {
			grid-template-columns: minmax(0, 1.4fr) minmax(0, 1fr) minmax(0, 1fr);
		}
	}
	.map-everywhere {
		margin: 0;
		align-self: center;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.map-error {
		grid-column: 1 / -1;
		margin: 0;
		color: var(--danger);
		font-size: var(--text-sm);
	}
	.map-empty {
		margin: 0;
		color: var(--text-muted);
	}
	.map-add {
		display: flex;
	}
	@media (pointer: coarse) {
		.map-row :global(.icon-btn),
		.map-add :global(.btn) {
			min-width: 44px;
			min-height: 44px;
		}
	}
</style>
