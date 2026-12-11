<!--
  Turn fax detection on for a voice number (PUT /api/fax/detection/{did})
  or for a line's calls that match no entered number
  (PUT /api/fax/detection/lines/{trunk}), both number.edit: what listens
  and which box its fax machines go to. A line shared with departments the
  person does not manage is refused by the server with the reason.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { setDetection, setLineDetection, type FaxBox } from '#lib/api/fax.ts';
	import type { DID } from '#lib/api/schedules.ts';
	import { parseDetectionChoice } from '#lib/fax/fax.ts';
	import { formatPhone } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Select from '#lib/ui/Select.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		dids: readonly DID[];
		/** Lines that do not listen yet */
		lines: readonly { id: string; name: string }[];
		boxes: readonly FaxBox[];
		onclose: () => void;
		onsaved: () => void;
	}

	let { dids, lines, boxes, onclose, onsaved }: Props = $props();

	const targetOptions = $derived([
		{ value: '', label: t('fax.detection_did_pick') },
		...dids.map((d) => ({
			value: `did:${d.id}`,
			label: d.name ? `${formatPhone(d.number)} ${d.name}` : formatPhone(d.number)
		})),
		...lines.map((l) => ({ value: `line:${l.id}`, label: t('fax.detection_line', { line: l.name }) }))
	]);
	const boxOptions = $derived(boxes.map((b) => ({ value: b.id, label: b.name })));

	const form = createForm({
		initial: untrack(() => ({ target: '', box: boxes[0]?.id ?? '' })),
		validate: (v) => ({
			target: parseDetectionChoice(v.target) ? undefined : t('fax.detection_did_required')
		}),
		submit: async (v) => {
			const choice = parseDetectionChoice(v.target);
			if (!choice) return;
			let name: string;
			if (choice.kind === 'line') {
				name = (await setLineDetection(choice.id, v.box)).trunk_name;
			} else {
				name = formatPhone((await setDetection(choice.id, v.box)).did_number);
			}
			toast.success(t('fax.detection_saved', { number: name }));
			onsaved();
			onclose();
		}
	});
</script>

<Dialog
	title={t('fax.detection_dialog_title')}
	open
	{onclose}
	beforeclose={() => !form.busy}
	class="fax-detection-dialog"
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field label={t('fax.detection_did')} error={form.errors.target} required>
			{#snippet children(f)}<Select
					{...f}
					class="fax-detection-did"
					options={targetOptions}
					bind:value={form.values.target}
				/>{/snippet}
		</Field>
		<Field label={t('fax.detection_box')}>
			{#snippet children(f)}<Select
					{...f}
					class="fax-detection-box"
					options={boxOptions}
					bind:value={form.values.box}
				/>{/snippet}
		</Field>
		<FormStatus status={form.status} />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('fax.detection_save')}</Button>
	{/snippet}
</Dialog>
