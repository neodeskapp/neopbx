<!--
  The parking settings (server.config): the park and retrieve codes and the
  limit of parked calls on the server. Three fields, so a dialog. A browser
  session proves the password first (withStepUp, StepUpHost on the page).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { updateParkingSettings, type ParkingSettings } from '#lib/api/parking.ts';
	import { codesProblem } from '#lib/callfeatures/parking.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { StepUpCancelled, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		settings: ParkingSettings;
		onclose: () => void;
		onsaved: (s: ParkingSettings) => void;
	}

	let { settings, onclose, onsaved }: Props = $props();

	const form = createForm({
		initial: untrack(() => ({ ...settings })),
		validate: (v) => {
			const p = codesProblem(v.park_code.trim(), v.retrieve_code.trim());
			const limit =
				Number.isInteger(v.max_parked_calls) && v.max_parked_calls >= 0 && v.max_parked_calls <= 1000;
			return {
				park_code: p === 'park' ? t('api_errors.dial_code_invalid') : undefined,
				retrieve_code: p === 'retrieve' || p === 'overlap' ? t('api_errors.dial_code_invalid') : undefined,
				max_parked_calls: limit ? undefined : t('api_errors.max_parked_invalid')
			};
		},
		submit: async (v) => {
			const body = {
				park_code: v.park_code.trim(),
				retrieve_code: v.retrieve_code.trim(),
				max_parked_calls: v.max_parked_calls
			};
			let saved;
			try {
				saved = await withStepUp(() => updateParkingSettings(body));
			} catch (err) {
				if (err instanceof StepUpCancelled) return;
				throw err;
			}
			toast.success(t('parking.settings_saved'));
			onsaved(saved);
			onclose();
		}
	});
</script>

<Dialog title={t('parking.settings_title')} {onclose} beforeclose={() => !form.busy}>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field
			label={t('parking.park_code')}
			hint={t('parking.park_code_hint')}
			error={form.errors.park_code}
			width="short"
		>
			{#snippet children(f)}<Input
					{...f}
					data-autofocus
					class="mono"
					bind:value={form.values.park_code}
				/>{/snippet}
		</Field>
		<Field
			label={t('parking.retrieve_code')}
			hint={t('parking.retrieve_code_hint')}
			error={form.errors.retrieve_code}
			width="short"
		>
			{#snippet children(f)}<Input {...f} class="mono" bind:value={form.values.retrieve_code} />{/snippet}
		</Field>
		<Field
			label={t('parking.max_parked')}
			hint={t('parking.max_parked_hint')}
			error={form.errors.max_parked_calls}
			width="short"
		>
			{#snippet children(f)}<Input
					{...f}
					type="number"
					min="0"
					max="1000"
					bind:value={form.values.max_parked_calls}
				/>{/snippet}
		</Field>
		<FormStatus message={form.status.state === 'error' ? form.status.message : ''} tone="error" />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}
			>{t('parking.settings_save')}</Button
		>
	{/snippet}
</Dialog>
