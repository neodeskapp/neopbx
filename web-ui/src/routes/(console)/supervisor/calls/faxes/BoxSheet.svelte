<!--
  Add a fax box or change one (fax.edit): its name, department and who
  reads it (a person through their extension, the whole department, or
  chosen people), its internal number, the fax number senders use, the
  station ID and page header of faxes sent from it, and where received
  faxes go by mail. The server checks the numbers and refuses what the
  account may not reach.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { Department } from '#lib/api/departments.ts';
	import { createBox, updateBox, type BoxFields, type FaxBox } from '#lib/api/fax.ts';
	import type { ExtensionChoice } from '#lib/api/ringgroups.ts';
	import type { User } from '#lib/api/users.ts';
	import { KIND_HINT_KEY, KIND_KEY, mailList } from '#lib/fax/fax.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import ChoiceList from '#lib/ui/ChoiceList.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormSection from '#lib/ui/FormSection.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import ShowWhen from '#lib/ui/ShowWhen.svelte';
	import Switch from '#lib/ui/Switch.svelte';
	import Textarea from '#lib/ui/Textarea.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		/** null adds one */
		box: FaxBox | null;
		departments: readonly Department[];
		extensions: readonly ExtensionChoice[];
		people: readonly User[];
		onclose: () => void;
		onsaved: (b: FaxBox) => void;
	}

	let { box, departments, extensions, people, onclose, onsaved }: Props = $props();

	const adding = untrack(() => box === null);

	const kindChoices = $derived(
		(['department', 'user', 'shared'] as const).map((k) => ({
			value: k,
			title: t(KIND_KEY[k]),
			description: t(KIND_HINT_KEY[k]),
			...(k === 'user'
				? { controls: 'fax-box-extension' }
				: k === 'shared'
					? { controls: 'fax-box-members' }
					: {})
		}))
	);

	const form = createForm({
		initial: untrack(() => ({
			name: box?.name ?? '',
			department_id: box?.department_id ?? departments[0]?.id ?? '',
			kind: (box?.kind ?? 'department') as FaxBox['kind'],
			extension_id: box?.extension_id ?? '',
			members: [...(box?.member_ids ?? [])],
			number: box?.number ?? '',
			fax_number: box?.fax_number ?? '',
			station_id: box?.station_id ?? '',
			header: box?.header ?? '',
			mail_to: (box?.mail_to ?? []).join('\n'),
			mail_members: box?.mail_members ?? true
		})),
		validate: (v) => ({
			name: v.name.trim() ? undefined : t('fax.box_name_required'),
			extension_id: v.kind === 'user' && !v.extension_id ? t('fax.box_extension_required') : undefined,
			number:
				v.number.trim() === '' || /^[1-9]\d{1,7}$/.test(v.number.trim())
					? undefined
					: t('api_errors.number_invalid'),
			fax_number:
				v.fax_number.trim() === '' || /^\+[1-9]\d{6,14}$/.test(v.fax_number.trim())
					? undefined
					: t('api_errors.fax_number_invalid'),
			station_id: /^[0-9+ ]{0,20}$/.test(v.station_id) ? undefined : t('api_errors.fax_station_id_invalid')
		}),
		submit: async (v) => {
			const body: BoxFields = {
				name: v.name.trim(),
				kind: v.kind,
				department_id: v.department_id,
				extension_id: v.kind === 'user' ? v.extension_id : '',
				number: v.number.trim(),
				fax_number: v.fax_number.trim(),
				station_id: v.station_id.trim(),
				header: v.header.trim(),
				mail_to: mailList(v.mail_to),
				mail_members: v.mail_members,
				member_ids: v.kind === 'shared' ? v.members : []
			};
			const saved = box ? await updateBox(box.id, body) : await createBox(body);
			toast.success(t(adding ? 'fax.box_added' : 'fax.box_saved', { name: saved.name }));
			onsaved(saved);
			onclose();
		}
	});

	const departmentOptions = $derived(departments.map((d) => ({ value: d.id, label: d.name })));
	const extensionOptions = $derived([
		{ value: '', label: t('fax.box_extension_pick') },
		...extensions
			.filter((x) => x.department_id === form.values.department_id)
			.map((x) => ({ value: x.id, label: `${x.number} ${x.name}` }))
	]);
	const memberChoices = $derived(
		people.map((p) => ({
			value: p.id,
			title: [p.first_name, p.last_name].filter(Boolean).join(' ') || p.username
		}))
	);

	function toggleMember(id: string, on: boolean) {
		const rest = form.values.members.filter((m) => m !== id);
		form.values.members = on ? [...rest, id] : rest;
	}
</script>

<Sheet
	class="fax-box-sheet"
	title={adding ? t('fax.box_title_new') : t('fax.box_title_edit', { name: box?.name ?? '' })}
	status={form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field label={t('fax.box_name')} error={form.errors.name} required>
			{#snippet children(f)}<Input
					{...f}
					class="fax-box-name"
					maxlength={80}
					data-autofocus
					bind:value={form.values.name}
				/>{/snippet}
		</Field>
		{#if departments.length > 1}
			<Field label={t('fax.box_department')} width="medium">
				{#snippet children(f)}<Select
						{...f}
						class="fax-box-department"
						options={departmentOptions}
						bind:value={form.values.department_id}
					/>{/snippet}
			</Field>
		{/if}
		<FormSection title={t('fax.box_kind')}>
			<ChoiceList
				class="fax-box-kind"
				label={t('fax.box_kind')}
				name="fax-box-kind"
				choices={kindChoices}
				bind:value={form.values.kind}
			/>
			<ShowWhen id="fax-box-extension" when={form.values.kind === 'user'}>
				<Field label={t('fax.box_extension')} error={form.errors.extension_id} width="medium">
					{#snippet children(f)}<Select
							{...f}
							class="fax-box-ext"
							options={extensionOptions}
							bind:value={form.values.extension_id}
						/>{/snippet}
				</Field>
			</ShowWhen>
			<ShowWhen id="fax-box-members" when={form.values.kind === 'shared'}>
				{#if memberChoices.length}
					<ChoiceList
						class="fax-box-member-list"
						type="checkbox"
						label={t('fax.box_members')}
						choices={memberChoices}
						selected={form.values.members}
						onchange={(id, on) => toggleMember(id, on)}
					/>
				{:else}
					<p class="note">{t('fax.box_members_none')}</p>
				{/if}
			</ShowWhen>
		</FormSection>
		<FormSection title={t('fax.box_numbers')}>
			<Field
				label={t('fax.box_number')}
				hint={t('fax.box_number_hint')}
				error={form.errors.number}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						class="fax-box-number"
						inputmode="numeric"
						bind:value={form.values.number}
					/>{/snippet}
			</Field>
			<Field
				label={t('fax.box_fax_number')}
				hint={t('fax.box_fax_number_hint')}
				error={form.errors.fax_number}
				width="medium"
			>
				{#snippet children(f)}<Input
						{...f}
						class="fax-box-fax-number"
						type="tel"
						placeholder="+493023125000"
						bind:value={form.values.fax_number}
					/>{/snippet}
			</Field>
			<Field
				label={t('fax.box_station_id')}
				hint={t('fax.box_station_id_hint')}
				error={form.errors.station_id}
				width="medium"
			>
				{#snippet children(f)}<Input
						{...f}
						class="fax-box-station"
						maxlength={20}
						bind:value={form.values.station_id}
					/>{/snippet}
			</Field>
			<Field label={t('fax.box_header')} hint={t('fax.box_header_hint')}>
				{#snippet children(f)}<Input
						{...f}
						class="fax-box-header"
						maxlength={50}
						bind:value={form.values.header}
					/>{/snippet}
			</Field>
		</FormSection>
		<FormSection title={t('fax.box_delivery')}>
			<Field label={t('fax.box_mail_to')} hint={t('fax.box_mail_to_hint')}>
				{#snippet children(f)}<Textarea
						{...f}
						class="fax-box-mail"
						rows={3}
						bind:value={form.values.mail_to}
					/>{/snippet}
			</Field>
			<Switch
				class="fax-box-mail-members"
				label={t('fax.box_mail_members')}
				bind:checked={form.values.mail_members}
			/>
		</FormSection>
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}
			>{adding ? t('fax.box_add') : t('fax.save')}</Button
		>
	{/snippet}
</Sheet>

<style>
	.note {
		margin: 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
