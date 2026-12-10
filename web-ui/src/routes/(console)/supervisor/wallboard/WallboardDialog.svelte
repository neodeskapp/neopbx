<!--
  Add a wallboard or change one (queue.edit): its name, the department and
  the queues it shows (at most 20, all of that department). The server
  checks the queues again.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { Department } from '#lib/api/departments.ts';
	import type { QueueListItem } from '#lib/api/queues.ts';
	import { createWallboard, updateWallboard, type Wallboard } from '#lib/api/supervisor.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { boardDepartments, queuesOf } from '#lib/supervisor/forms.ts';
	import Button from '#lib/ui/Button.svelte';
	import ChoiceList from '#lib/ui/ChoiceList.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		/** null adds one */
		board: Wallboard | null;
		queues: readonly QueueListItem[];
		departments: readonly Department[];
		onclose: () => void;
		onsaved: (b: Wallboard) => void;
	}

	let { board, queues, departments, onclose, onsaved }: Props = $props();

	const adding = untrack(() => board === null);
	const deptChoices = $derived(boardDepartments(queues, departments));

	const form = createForm({
		initial: untrack(() => ({
			name: board?.name ?? '',
			department_id: board?.department_id ?? deptChoices[0]?.value ?? '',
			queue_ids: [...(board?.queue_ids ?? [])]
		})),
		validate: (v) => ({
			name: v.name.trim() ? undefined : t('wallboard.name_required'),
			queue_ids:
				v.queue_ids.length === 0
					? t('wallboard.queues_required')
					: v.queue_ids.length > 20
						? t('wallboard.queues_too_many')
						: undefined
		}),
		submit: async (v) => {
			const saved = board
				? await updateWallboard(board.id, { name: v.name.trim(), queue_ids: v.queue_ids })
				: await createWallboard({
						name: v.name.trim(),
						department_id: v.department_id,
						queue_ids: v.queue_ids
					});
			toast.success(t(adding ? 'wallboard.added_done' : 'wallboard.saved_done', { name: saved.name }));
			onsaved(saved);
			onclose();
		}
	});

	const choices = $derived(
		queuesOf(queues, form.values.department_id).map((q) => ({
			value: q.id,
			title: q.name,
			description: t('wallboard.queue_number', { number: q.number })
		}))
	);

	function changeDepartment() {
		// A board shows the queues of one department
		form.values.queue_ids = form.values.queue_ids.filter((id) => choices.some((c) => c.value === id));
	}
</script>

<Dialog
	class="wallboard-dialog"
	title={adding ? t('wallboard.add_title') : t('wallboard.edit_title', { name: board?.name ?? '' })}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} class="dialog-form" onsubmit={form.onsubmit} novalidate>
		<Field label={t('wallboard.field_name')} error={form.errors.name} required>
			{#snippet children(f)}<Input
					{...f}
					class="wb-name"
					data-autofocus
					maxlength={80}
					bind:value={form.values.name}
				/>{/snippet}
		</Field>
		{#if adding && deptChoices.length > 1}
			<Field label={t('wallboard.field_department')}>
				{#snippet children(f)}<Select
						{...f}
						class="wb-department"
						options={deptChoices}
						bind:value={form.values.department_id}
						onchange={changeDepartment}
					/>{/snippet}
			</Field>
		{/if}
		<div class="wb-queues-field">
			<p class="field-label" id="wb-queues-label">{t('wallboard.field_queues')}</p>
			{#if choices.length}
				<ChoiceList
					class="wb-queues"
					type="checkbox"
					labelledby="wb-queues-label"
					{choices}
					bind:selected={form.values.queue_ids}
				/>
			{:else}
				<p class="wb-none">{t('wallboard.no_queues')}</p>
			{/if}
			{#if form.errors.queue_ids}
				<p class="field-error" role="alert">{form.errors.queue_ids}</p>
			{/if}
		</div>
		<FormStatus status={form.status} />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}
			>{adding ? t('wallboard.add') : t('wallboard.save')}</Button
		>
	{/snippet}
</Dialog>

<style>
	.dialog-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
	.field-label {
		margin: 0 0 var(--space-2);
		font-weight: var(--strong);
	}
	.field-error {
		margin: var(--space-2) 0 0;
		color: var(--danger);
		font-size: var(--text-sm);
	}
	.wb-none {
		margin: 0;
		color: var(--text-muted);
	}
</style>
