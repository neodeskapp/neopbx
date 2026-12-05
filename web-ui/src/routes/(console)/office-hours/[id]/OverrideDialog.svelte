<!--
  Open now or Close now (officehours.override): for an hour, four hours,
  the rest of the day in the schedule's zone, or until someone takes it
  back. The state wins over the week, the breaks and the holidays.
-->
<script lang="ts">
	import { setOverride, type Schedule } from '#lib/api/schedules.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { overrideUntil, type OverrideLength } from '#lib/officehours/hours.ts';
	import { failureText } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Select from '#lib/ui/Select.svelte';

	interface Props {
		schedule: Schedule;
		target: 'open' | 'closed';
		onclose: () => void;
		onsaved: (s: Schedule) => void;
	}

	let { schedule, target, onclose, onsaved }: Props = $props();

	let length = $state<OverrideLength>('until_changed');
	let busy = $state(false);
	let error = $state('');

	const options = $derived([
		{ value: 'until_changed' as const, label: t('officehours.length_until_changed') },
		{ value: 'hour' as const, label: t('officehours.length_hour') },
		{ value: 'hours4' as const, label: t('officehours.length_hours4') },
		{ value: 'today' as const, label: t('officehours.length_today') }
	]);

	async function save() {
		busy = true;
		error = '';
		try {
			const saved = await setOverride(
				schedule.id,
				target,
				overrideUntil(length, new Date(), schedule.state.time_zone)
			);
			onsaved(saved);
			onclose();
		} catch (err) {
			error = failureText(err, t('officehours.action_failed')) ?? '';
		} finally {
			busy = false;
		}
	}
</script>

<Dialog
	class="override-dialog"
	title={target === 'open' ? t('officehours.open_now_title') : t('officehours.close_now_title')}
	message={target === 'open' ? t('officehours.open_now_text') : t('officehours.close_now_text')}
	beforeclose={() => !busy}
	{onclose}
>
	<Field label={t('officehours.length')}>
		{#snippet children(f)}<Select {...f} class="override-length" {options} bind:value={length} />{/snippet}
	</Field>
	<FormStatus message={error} tone="error" />
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" class="override-save" {busy} onclick={() => void save()}
			>{target === 'open' ? t('officehours.open_now_title') : t('officehours.close_now_title')}</Button
		>
	{/snippet}
</Dialog>
