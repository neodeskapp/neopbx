<!--
  The backup schedule (GET and PUT /api/backups/schedule): on or off, how
  often and when in the server's time zone, how many scheduled backups and
  for how long they are kept (here and on the targets), the passphrase
  (write-only), what to leave out and which targets get a copy. Save
  schedule sends the whole schedule; the next run shows under the group.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		getBackupSchedule,
		listBackupTargets,
		setBackupSchedule,
		type BackupSchedule,
		type BackupTarget
	} from '#lib/api/backups.ts';
	import { formatDateTime, formatWeekday } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import {
		FREQUENCY_KEY,
		scheduleBody,
		scheduleProblems,
		scheduleValues,
		type ScheduleValues
	} from './backups.ts';

	let { minPassphrase }: { minPassphrase: number } = $props();

	const canRun = canWrite('backup.run');

	let saved = $state.raw<BackupSchedule | null>(null);
	let values = $state<ScheduleValues>(scheduleValues(null));
	let targets = $state.raw<BackupTarget[]>([]);
	let error = $state<string | null>(null);
	let busy = $state(false);
	let message = $state('');
	let tone = $state<'neutral' | 'ok' | 'error'>('neutral');

	async function load() {
		try {
			const [s, tg] = await Promise.all([getBackupSchedule(), listBackupTargets()]);
			saved = s;
			values = scheduleValues(s);
			targets = tg.items;
			error = null;
		} catch (err) {
			error = failureText(err, t('backups.schedule_load_failed')) ?? '';
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	const problems = $derived(scheduleProblems(values, minPassphrase));
	const dirty = $derived(
		!!saved && JSON.stringify(scheduleBody(values)) !== JSON.stringify(scheduleBody(scheduleValues(saved)))
	);

	async function save() {
		if (Object.keys(problems).length) {
			message = t('backups.schedule_fix');
			tone = 'error';
			return;
		}
		busy = true;
		message = '';
		try {
			saved = await setBackupSchedule(scheduleBody(values));
			values = scheduleValues(saved);
			message = t('backups.schedule_saved');
			tone = 'ok';
			toast.success(t('backups.schedule_saved'));
		} catch (err) {
			message = failureText(err, t('backups.schedule_save_failed')) ?? '';
			tone = 'error';
		} finally {
			busy = false;
		}
	}

	function toggle(list: 'leave_out' | 'target_ids', value: string, on: boolean) {
		const now = values[list].filter((x) => x !== value);
		values[list] = on ? [...now, value] : now;
	}

	const frequencies = $derived(
		(['hourly', 'daily', 'weekly'] as const).map((f) => ({ value: f, label: t(FREQUENCY_KEY[f]) }))
	);
	const weekdays = $derived([1, 2, 3, 4, 5, 6, 0].map((d) => ({ value: d, label: formatWeekday(d) })));
	const err = (field: string) => (problems[field] ? t(problems[field], { min: minPassphrase }) : undefined);
</script>

<SettingsGroup
	id="backup-schedule"
	title={t('backups.schedule_title')}
	description={t('backups.schedule_desc')}
	consequence={saved?.next_run_at && saved.enabled
		? t('backups.next_run', { at: formatDateTime(saved.next_run_at) })
		: t('backups.schedule_off')}
>
	{#snippet actions()}
		{#if canRun && saved}
			<Button class="save-schedule" icon={ICONS.save} {busy} disabled={!dirty} onclick={() => void save()}
				>{t('backups.schedule_save')}</Button
			>
		{/if}
	{/snippet}
	{#if error}
		<States kind="error" message={error} onretry={() => void load()} />
	{:else if !saved}
		<States kind="loading" />
	{:else}
		<FormStatus {message} {tone} />
		<SettingRow
			id="backup-schedule-enabled"
			label={t('backups.schedule_enabled')}
			help={t('backups.schedule_enabled_help')}
			checked={values.enabled}
			disabled={!canRun}
			onchange={(on) => (values.enabled = on)}
		/>
		<SettingRow id="backup-frequency" label={t('backups.frequency')}>
			{#snippet control(f)}<Select
					id={f.id}
					describedby={f.describedby}
					disabled={!canRun}
					options={frequencies}
					bind:value={values.frequency}
				/>{/snippet}
		</SettingRow>
		{#if values.frequency === 'weekly'}
			<SettingRow id="backup-weekday" label={t('backups.weekday')}>
				{#snippet control(f)}<Select
						id={f.id}
						describedby={f.describedby}
						disabled={!canRun}
						options={weekdays}
						bind:value={values.weekday}
					/>{/snippet}
			</SettingRow>
		{/if}
		<SettingRow
			id="backup-time"
			label={values.frequency === 'hourly' ? t('backups.minute') : t('backups.time')}
			help={t('backups.time_help', { zone: saved.time_zone })}
			error={err('time')}
		>
			{#snippet control(f)}<Input
					id={f.id}
					describedby={f.describedby}
					invalid={f.invalid}
					type="time"
					width="medium"
					disabled={!canRun}
					bind:value={values.time}
				/>{/snippet}
		</SettingRow>
		<SettingRow
			id="backup-keep-count"
			label={t('backups.keep_count')}
			help={t('backups.keep_count_help')}
			error={err('keep_count')}
		>
			{#snippet control(f)}<Input
					id={f.id}
					describedby={f.describedby}
					invalid={f.invalid}
					type="number"
					width="short"
					min={0}
					max={1000}
					disabled={!canRun}
					value={values.keep_count}
					oninput={(e) => (values.keep_count = Number(e.currentTarget.value))}
				/>{/snippet}
		</SettingRow>
		<SettingRow
			id="backup-keep-days"
			label={t('backups.keep_days')}
			help={t('backups.keep_days_help')}
			error={err('keep_days')}
		>
			{#snippet control(f)}<Input
					id={f.id}
					describedby={f.describedby}
					invalid={f.invalid}
					type="number"
					width="short"
					min={0}
					max={3650}
					disabled={!canRun}
					value={values.keep_days}
					oninput={(e) => (values.keep_days = Number(e.currentTarget.value))}
				/>{/snippet}
		</SettingRow>
		<SettingRow
			id="backup-schedule-passphrase"
			label={t('backups.schedule_passphrase')}
			help={saved.passphrase_set
				? t('backups.schedule_passphrase_set')
				: t('backups.schedule_passphrase_none')}
			error={err('passphrase')}
		>
			{#snippet control(f)}<Input
					id={f.id}
					describedby={f.describedby}
					invalid={f.invalid}
					type="password"
					autocomplete="new-password"
					disabled={!canRun || values.remove_passphrase}
					bind:value={values.passphrase}
				/>{/snippet}
			{#if saved.passphrase_set && canRun}
				<Checkbox label={t('backups.schedule_passphrase_remove')} bind:checked={values.remove_passphrase} />
			{/if}
		</SettingRow>
		{#if targets.length}
			<SettingRow id="backup-schedule-targets" label={t('backups.schedule_targets')} group>
				{#snippet control()}
					<div class="choices">
						{#each targets as tg (tg.id)}
							<Checkbox
								label={tg.name}
								disabled={!canRun}
								checked={values.target_ids.includes(tg.id)}
								onchange={(e) => toggle('target_ids', tg.id, e.currentTarget.checked)}
							/>
						{/each}
					</div>
				{/snippet}
			</SettingRow>
		{/if}
	{/if}
</SettingsGroup>

<style>
	.choices {
		display: flex;
		flex-direction: column;
		gap: var(--space-2);
	}
</style>
