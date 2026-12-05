<!--
  Add a ring group or change one (ringgroup.edit): name, number,
  department, strategy, ring time, where unanswered calls go, and the
  members in the order they ring. The server checks the number against the
  number space and refuses members the account cannot see.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { Department } from '#lib/api/departments.ts';
	import {
		STRATEGIES,
		createRingGroup,
		updateRingGroup,
		type ExtensionChoice,
		type RingGroup,
		type RingGroupFields,
		type Strategy
	} from '#lib/api/ringgroups.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import DestinationPicker from '#lib/ringgroups/DestinationPicker.svelte';
	import MemberList from '#lib/ringgroups/MemberList.svelte';
	import {
		STRATEGY_HINT_KEY,
		STRATEGY_KEY,
		destinationComplete,
		fromDestination,
		fromGroupMembers,
		ringSecondsHintKey,
		sameDestination,
		sameIds,
		seconds,
		toDestination
	} from '#lib/ringgroups/groups.ts';
	import Button from '#lib/ui/Button.svelte';
	import ChoiceList from '#lib/ui/ChoiceList.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormSection from '#lib/ui/FormSection.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		/** null adds one */
		group: RingGroup | null;
		extensions: readonly ExtensionChoice[];
		ringGroups: readonly RingGroup[];
		/** The departments the account may put a group in; one or none hides the choice */
		departments: readonly Department[];
		onclose: () => void;
		onsaved: (g: RingGroup) => void;
	}

	let { group, extensions, ringGroups, departments, onclose, onsaved }: Props = $props();

	const adding = untrack(() => group === null);

	const strategyChoices = $derived(
		STRATEGIES.map((s) => ({ value: s, title: t(STRATEGY_KEY[s]), description: t(STRATEGY_HINT_KEY[s]) }))
	);
	const departmentOptions = $derived(departments.map((d) => ({ value: d.id, label: d.name })));

	const form = createForm({
		initial: untrack(() => ({
			name: group?.name ?? '',
			number: group?.number ?? '',
			department_id: group?.department_id ?? departments[0]?.id ?? '',
			strategy: (group?.strategy ?? 'ring_all') as Strategy,
			ring_seconds: String(group?.ring_seconds ?? 20),
			destination: fromDestination(group?.no_answer_destination ?? null),
			members: fromGroupMembers(group?.members ?? [])
		})),
		validate: (v) => ({
			name: v.name.trim() ? undefined : t('ring_groups.name_required'),
			number: /^[1-9]\d{1,7}$/.test(v.number.trim()) ? undefined : t('api_errors.number_invalid'),
			ring_seconds:
				seconds(v.ring_seconds, 5, 600) === null ? t('api_errors.ring_seconds_invalid') : undefined,
			destination: destinationComplete(v.destination) ? undefined : t('destinations.pick')
		}),
		submit: async (v) => {
			const body: RingGroupFields = {
				name: v.name.trim(),
				number: v.number.trim(),
				strategy: v.strategy,
				ring_seconds: seconds(v.ring_seconds, 5, 600) ?? 20,
				no_answer_destination: toDestination(v.destination),
				member_ids: v.members.map((m) => m.id)
			};
			if (departments.length > 1 && v.department_id) body.department_id = v.department_id;
			let saved: RingGroup;
			if (group) {
				const changes: RingGroupFields = {};
				if (body.name !== group.name) changes.name = body.name;
				if (body.number !== group.number) changes.number = body.number;
				if (body.department_id && body.department_id !== group.department_id)
					changes.department_id = body.department_id;
				if (body.strategy !== group.strategy) changes.strategy = body.strategy;
				if (body.ring_seconds !== group.ring_seconds) changes.ring_seconds = body.ring_seconds;
				if (!sameDestination(body.no_answer_destination ?? null, group.no_answer_destination))
					changes.no_answer_destination = body.no_answer_destination ?? null;
				if (
					!sameIds(
						body.member_ids ?? [],
						group.members.map((m) => m.extension_id)
					)
				)
					changes.member_ids = body.member_ids ?? [];
				saved = await updateRingGroup(group.id, changes);
			} else {
				saved = await createRingGroup({ ...body, name: body.name ?? '', number: body.number ?? '' });
			}
			toast.success(t(adding ? 'ring_groups.added_done' : 'ring_groups.saved_done', { name: saved.name }));
			onsaved(saved);
			onclose();
		}
	});
</script>

<Sheet
	class="ring-group-sheet"
	title={adding ? t('ring_groups.add_title') : t('ring_groups.edit_title', { name: group?.name ?? '' })}
	status={form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field label={t('ring_groups.field_name')} error={form.errors.name} required>
			{#snippet children(f)}<Input
					{...f}
					class="rg-name"
					data-autofocus
					bind:value={form.values.name}
				/>{/snippet}
		</Field>
		<Field
			label={t('ring_groups.field_number')}
			hint={t('ring_groups.field_number_hint')}
			error={form.errors.number}
			width="short"
			required
		>
			{#snippet children(f)}<Input
					{...f}
					class="rg-number"
					inputmode="numeric"
					bind:value={form.values.number}
				/>{/snippet}
		</Field>
		{#if departments.length > 1}
			<Field label={t('ring_groups.field_department')} width="medium">
				{#snippet children(f)}<Select
						{...f}
						class="rg-department"
						options={departmentOptions}
						bind:value={form.values.department_id}
					/>{/snippet}
			</Field>
		{/if}
		<FormSection title={t('ring_groups.field_strategy')}>
			<ChoiceList
				class="rg-strategy"
				label={t('ring_groups.field_strategy')}
				name="strategy"
				choices={strategyChoices}
				bind:value={form.values.strategy}
			/>
			<Field
				label={t('ring_groups.field_ring_seconds')}
				hint={t(ringSecondsHintKey(form.values.strategy))}
				error={form.errors.ring_seconds}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						class="rg-ring-seconds"
						inputmode="numeric"
						bind:value={form.values.ring_seconds}
					/>{/snippet}
			</Field>
		</FormSection>
		<FormSection title={t('ring_groups.members_title')}>
			<MemberList
				class="rg-members"
				bind:items={form.values.members}
				{extensions}
				label={t('ring_groups.members_title')}
				emptyText={t('ring_groups.members_empty')}
				pickLabel={t('ring_groups.member_pick')}
			/>
		</FormSection>
		<DestinationPicker
			bind:value={form.values.destination}
			{extensions}
			{ringGroups}
			exclude={group?.id ?? ''}
			label={t('ring_groups.field_no_answer')}
			hint={t('ring_groups.no_answer_hint')}
			error={form.errors.destination}
		/>
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}
			>{adding ? t('ring_groups.add') : t('ring_groups.save')}</Button
		>
	{/snippet}
</Sheet>
