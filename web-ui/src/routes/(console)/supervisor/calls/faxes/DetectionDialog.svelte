<!--
  Turn fax detection on for a voice number (PUT /api/fax/detection/{did},
  number.edit): which DID listens and which box its fax machines go to.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { setDetection, type FaxBox, type FaxDetection } from '#lib/api/fax.ts';
	import type { DID } from '#lib/api/schedules.ts';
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
		boxes: readonly FaxBox[];
		onclose: () => void;
		onsaved: (d: FaxDetection) => void;
	}

	let { dids, boxes, onclose, onsaved }: Props = $props();

	const didOptions = $derived([
		{ value: '', label: t('fax.detection_did_pick') },
		...dids.map((d) => ({
			value: d.id,
			label: d.name ? `${formatPhone(d.number)} ${d.name}` : formatPhone(d.number)
		}))
	]);
	const boxOptions = $derived(boxes.map((b) => ({ value: b.id, label: b.name })));

	const form = createForm({
		initial: untrack(() => ({ did: '', box: boxes[0]?.id ?? '' })),
		validate: (v) => ({ did: v.did ? undefined : t('fax.detection_did_required') }),
		submit: async (v) => {
			const saved = await setDetection(v.did, v.box);
			toast.success(t('fax.detection_saved', { number: formatPhone(saved.did_number) }));
			onsaved(saved);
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
		<Field label={t('fax.detection_did')} error={form.errors.did} required>
			{#snippet children(f)}<Select
					{...f}
					class="fax-detection-did"
					options={didOptions}
					bind:value={form.values.did}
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
