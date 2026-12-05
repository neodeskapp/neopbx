<!--
  One schedule of office hours (/office-hours/<id>, officehours.view).

  - Now: the state, and Open now and Close now for a while or until taken
    back (officehours.override).
  - The week grid of hours and breaks, the schedule's own holidays and its
    public holiday sets, saved together (officehours.edit), and the
    holidays of a year as they fall.
  - What follows the schedule: DIDs, inbound rules and IVR menus; numbers
    and rules are sent by these hours from here (number.edit, route.edit).
  - Settings (the sheet) and delete, apart at the end, only while nothing
    follows the schedule.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import {
		clearOverride,
		deleteSchedule,
		getSchedule,
		listHolidaySets,
		listScheduleHolidays,
		updateSchedule,
		type HolidayDate,
		type HolidaySet,
		type Schedule,
		type ScheduleHoliday,
		type ScheduleUse
	} from '#lib/api/schedules.ts';
	import { formatDate, regionName } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import HoursStatus from '#lib/officehours/HoursStatus.svelte';
	import WeekEditor from '#lib/officehours/WeekEditor.svelte';
	import { groupSets, overlaps, rangeProblem } from '#lib/officehours/hours.ts';
	import { failureText } from '#lib/people/step-up.svelte.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { setPageTitle } from '#lib/shell/page.svelte.ts';
	import { can, canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import DangerZone from '#lib/ui/DangerZone.svelte';
	import Disclosure from '#lib/ui/Disclosure.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import IconButton from '#lib/ui/IconButton.svelte';
	import SaveBar from '#lib/ui/SaveBar.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import Table from '#lib/ui/Table.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import { createForm, FormError } from '#lib/ui/form.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import ScheduleSheet from '../ScheduleSheet.svelte';
	import FollowDialog from './FollowDialog.svelte';
	import HolidayDialog from './HolidayDialog.svelte';
	import OverrideDialog from './OverrideDialog.svelte';

	const allowed = can('officehours.view');
	const id = $derived(page.params.id ?? '');
	const canEdit = canWrite('officehours.edit');
	const canOverride = canWrite('officehours.override');
	const canFollow = canWrite('number.edit') || canWrite('route.edit');

	let schedule = $state.raw<Schedule | null>(null);
	let loadError = $state<string | null>(null);
	let notFound = $state(false);
	let departments = $state.raw<Department[]>([]);
	let sets = $state.raw<HolidaySet[]>([]);

	const form = createForm({
		initial: {
			hours: [] as Schedule['hours'],
			breaks: [] as Schedule['breaks'],
			holidays: [] as ScheduleHoliday[],
			holiday_sets: [] as string[]
		},
		validate: (v) => {
			const bad =
				[...v.hours, ...v.breaks].some((r) => rangeProblem(r)) ||
				overlaps(v.hours).size + overlaps(v.breaks).size > 0;
			return { hours: bad ? t('officehours.week_invalid') : undefined };
		},
		submit: async (v) => {
			if (!schedule) return;
			try {
				const saved = await updateSchedule(schedule.id, v);
				schedule = saved;
				void loadCalendar();
				return {
					hours: saved.hours,
					breaks: saved.breaks,
					holidays: saved.holidays,
					holiday_sets: saved.holiday_sets
				};
			} catch (err) {
				throw new FormError(failureText(err, t('officehours.save_failed')) ?? '');
			}
		}
	});

	function fill(s: Schedule) {
		schedule = s;
		form.reset({ hours: s.hours, breaks: s.breaks, holidays: s.holidays, holiday_sets: s.holiday_sets });
	}

	async function load() {
		try {
			fill(await getSchedule(id));
			loadError = null;
			notFound = false;
		} catch (err) {
			if (err instanceof ApiError && err.status === 404) notFound = true;
			else loadError = err instanceof Error && err.message ? err.message : t('officehours.load_failed');
		}
	}

	$effect(() => {
		if (!allowed) return;
		void id;
		untrack(() => {
			schedule = null;
			void load().then(() => void loadCalendar());
		});
	});

	$effect(() => {
		if (!allowed) return;
		const ctrl = new AbortController();
		listHolidaySets(ctrl.signal).then(
			(p) => (sets = p.items),
			() => (sets = [])
		);
		if (can('department.view'))
			allDepartments(ctrl.signal).then(
				(d) => (departments = d),
				() => (departments = [])
			);
		return () => ctrl.abort();
	});

	$effect(() => setPageTitle(schedule?.name ?? null));

	/* ── The holidays of a year as they fall ── */

	const thisYear = new Date().getFullYear();
	let year = $state(thisYear);
	let calendar = $state.raw<HolidayDate[]>([]);
	let calendarLoading = $state(true);
	let calendarError = $state<string | null>(null);

	async function loadCalendar() {
		if (!schedule) return;
		calendarLoading = true;
		try {
			calendar = (await listScheduleHolidays(schedule.id, year)).items;
			calendarError = null;
		} catch (err) {
			calendarError = err instanceof Error && err.message ? err.message : t('officehours.calendar_failed');
		} finally {
			calendarLoading = false;
		}
	}

	const yearOptions = [thisYear - 1, thisYear, thisYear + 1, thisYear + 2].map((y) => ({
		value: y,
		label: String(y)
	}));
	const setName = (sid: string) => sets.find((s) => s.id === sid)?.name ?? sid;

	/* ── Now: open or close by hand ── */

	let overriding = $state<'open' | 'closed' | null>(null);
	let line = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({ message: '', tone: 'neutral' });

	async function resume() {
		if (!schedule) return;
		try {
			fill(await clearOverride(schedule.id));
			line = { message: t('officehours.resumed'), tone: 'ok' };
		} catch (err) {
			line = { message: failureText(err, t('officehours.action_failed')) ?? '', tone: 'error' };
		}
	}

	/* ── Holidays of the schedule's own ── */

	let addingHoliday = $state(false);
	function removeHoliday(h: ScheduleHoliday) {
		form.values.holidays = form.values.holidays.filter((x) => x !== h);
	}

	/* ── What follows the schedule ── */

	let following = $state(false);
	let editing = $state(false);
	let busy = $state('');

	const USE_KEY: Record<ScheduleUse['kind'], string> = {
		did: 'officehours.use_did',
		inbound_rule: 'officehours.use_rule',
		ivr_menu: 'officehours.use_menu'
	};

	async function removeSchedule() {
		if (!schedule) return;
		const ok = await confirm({
			title: t('officehours.delete_title'),
			message: t('officehours.delete_confirm', { name: schedule.name }),
			confirmLabel: t('officehours.delete'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		busy = 'delete';
		try {
			await deleteSchedule(schedule.id);
			toast.success(t('officehours.deleted_done', { name: schedule.name }));
			// eslint-disable-next-line svelte/no-navigation-without-resolve
			void goto(link('/office-hours'));
		} catch (err) {
			toast.error(failureText(err, t('officehours.action_failed')) ?? '');
		} finally {
			busy = '';
		}
	}

	const facts = $derived(
		schedule
			? [
					{
						label: t('officehours.department'),
						value: departments.find((d) => d.id === schedule?.department_id)?.name ?? ''
					},
					{
						label: t('officehours.time_zone'),
						value: schedule.time_zone.replace(/_/g, ' '),
						empty: t('officehours.zone_default')
					},
					{
						label: t('officehours.department_hours'),
						value: schedule.department_hours ? t('officehours.yes') : t('officehours.no')
					},
					{
						label: t('officehours.code'),
						value: schedule.code
							? t('officehours.codes_text', {
									open: `*31*${schedule.code}`,
									closed: `*32*${schedule.code}`,
									resume: `*33*${schedule.code}`
								})
							: '',
						empty: t('officehours.code_none')
					}
				]
			: []
	);

	const holidayColumns = $derived<Column<ScheduleHoliday>[]>([
		{ id: 'name', label: t('officehours.holiday_name'), cell: hName, primary: true },
		{ id: 'dates', label: t('officehours.holiday_dates'), cell: hDates },
		{ id: 'yearly', label: t('officehours.holiday_yearly'), cell: hYearly },
		...(canEdit
			? [
					{
						id: 'remove',
						label: t('officehours.remove'),
						labelHidden: true,
						cell: hRemove,
						align: 'actions' as const
					}
				]
			: [])
	]);
	const calendarColumns = $derived<Column<HolidayDate>[]>([
		{ id: 'date', label: t('officehours.holiday_date'), cell: cDate, class: 'col-nowrap' },
		{ id: 'name', label: t('officehours.holiday_name'), cell: cName, primary: true },
		{ id: 'source', label: t('officehours.holiday_source'), cell: cSource }
	]);
	const useColumns = $derived<Column<ScheduleUse>[]>([
		{ id: 'kind', label: t('officehours.use_kind'), cell: uKind },
		{ id: 'name', label: t('officehours.use_name'), cell: uName, primary: true }
	]);
</script>

{#snippet hName(h: ScheduleHoliday)}{h.name}{/snippet}
{#snippet hDates(h: ScheduleHoliday)}{h.end_date
		? t('officehours.date_range', { from: formatDate(h.date), to: formatDate(h.end_date) })
		: formatDate(h.date)}{/snippet}
{#snippet hYearly(h: ScheduleHoliday)}{h.yearly ? t('officehours.yes') : t('officehours.no')}{/snippet}
{#snippet hRemove(h: ScheduleHoliday)}<IconButton
		icon={ICONS.delete}
		class="remove-holiday"
		label={t('officehours.remove_holiday', { name: h.name })}
		onclick={() => removeHoliday(h)}
	/>{/snippet}
{#snippet cDate(d: HolidayDate)}{formatDate(d.date)}{/snippet}
{#snippet cName(d: HolidayDate)}{d.name}{/snippet}
{#snippet cSource(d: HolidayDate)}{d.set ? setName(d.set) : t('officehours.own_holiday')}{/snippet}
{#snippet uKind(u: ScheduleUse)}{t(USE_KEY[u.kind])}{/snippet}
{#snippet uName(u: ScheduleUse)}{#if u.kind === 'ivr_menu'}<a
			href={link(`/receptionists/${encodeURIComponent(u.id)}`)}>{u.name}</a
		>{:else}{u.name}{/if}{/snippet}

{#if !allowed}
	<NoAccess />
{:else if notFound}
	<div class="page">
		<div class="page-head"><h1>{t('officehours.not_found_title')}</h1></div>
		<p>{t('officehours.not_found')}</p>
		<p><Button href={link('/office-hours')} icon={ICONS.open}>{t('officehours.back_to_list')}</Button></p>
	</div>
{:else if loadError}
	<div class="page"><States kind="error" message={loadError} onretry={() => void load()} /></div>
{:else if !schedule}
	<div class="page"><States kind="loading" message={t('officehours.loading_one')} /></div>
{:else}
	<div class="page schedule-page">
		<div class="page-head">
			<h1>{schedule.name}</h1>
			{#if canEdit}
				<div class="page-actions">
					<Button class="edit-schedule" icon={ICONS.settings} onclick={() => (editing = true)}
						>{t('officehours.edit_settings')}</Button
					>
				</div>
			{/if}
			<p class="page-description">{t('officehours.detail_description')}</p>
		</div>

		<section class="section now" aria-labelledby="now-title">
			<h2 id="now-title">{t('officehours.now_title')}</h2>
			<p class="state"><HoursStatus value={schedule.state} /></p>
			{#if canOverride}
				<div class="override-actions">
					{#if schedule.override}
						<Button class="resume" icon={ICONS.reset} onclick={() => void resume()}
							>{t('officehours.resume')}</Button
						>
					{:else}
						<Button class="close-now" icon={ICONS.stop} onclick={() => (overriding = 'closed')}
							>{t('officehours.close_now')}</Button
						>
						<Button class="open-now" icon={ICONS.start} onclick={() => (overriding = 'open')}
							>{t('officehours.open_now')}</Button
						>
					{/if}
				</div>
			{/if}
			<FormStatus message={line.message} tone={line.tone} />
		</section>

		<section class="section" aria-labelledby="facts-title">
			<h2 id="facts-title">{t('officehours.facts_title')}</h2>
			<Facts items={facts} />
		</section>

		<form id={form.id} onsubmit={form.onsubmit} novalidate>
			<section class="section" aria-labelledby="week-title">
				<h2 id="week-title">{t('officehours.week_title')}</h2>
				<p class="note">{t('officehours.week_note')}</p>
				<WeekEditor bind:hours={form.values.hours} bind:breaks={form.values.breaks} disabled={!canEdit} />
				{#if form.errors.hours}<p class="error" role="alert">{form.errors.hours}</p>{/if}
			</section>

			<section class="section" aria-labelledby="holidays-title">
				<div class="section-head">
					<h2 id="holidays-title">{t('officehours.holidays_title')}</h2>
					{#if canEdit}
						<Button class="add-holiday" size="sm" icon={ICONS.add} onclick={() => (addingHoliday = true)}
							>{t('officehours.add_holiday')}</Button
						>
					{/if}
				</div>
				<Table
					rows={form.values.holidays}
					columns={holidayColumns}
					key={(h) => h.name + h.date}
					label={t('officehours.holidays_title')}
					emptyText={t('officehours.holidays_empty')}
				/>
				<h3 class="sets-title">{t('officehours.sets_title')}</h3>
				<p class="note">{t('officehours.sets_note')}</p>
				{#each groupSets(sets) as group (group.country)}
					<Disclosure
						title={regionName(group.country, t('officehours.sets_of', { country: group.country }))}
						open={group.country === 'DE'}
					>
						<div class="sets">
							{#each group.sets as s (s.id)}
								<Checkbox
									label={s.name}
									class="set-{s.id}"
									disabled={!canEdit}
									checked={form.values.holiday_sets.includes(s.id)}
									onchange={(e) =>
										(form.values.holiday_sets = e.currentTarget.checked
											? [...form.values.holiday_sets, s.id]
											: form.values.holiday_sets.filter((x) => x !== s.id))}
								/>
							{/each}
						</div>
					</Disclosure>
				{/each}
			</section>
			{#if canEdit}<SaveBar {form} label={t('officehours.save_week')} />{/if}
		</form>

		<section class="section" aria-labelledby="calendar-title">
			<div class="section-head">
				<h2 id="calendar-title">{t('officehours.calendar_title', { year })}</h2>
				<Select
					small
					class="calendar-year"
					width="short"
					aria-label={t('officehours.year')}
					options={yearOptions}
					bind:value={year}
					onchange={() => void loadCalendar()}
				/>
			</div>
			<Table
				rows={calendar}
				columns={calendarColumns}
				key={(d) => d.date}
				label={t('officehours.calendar_title', { year })}
				loading={calendarLoading && !calendar.length}
				loadingText={t('officehours.calendar_loading')}
				error={calendarError}
				onretry={() => void loadCalendar()}
				emptyText={t('officehours.calendar_empty')}
			/>
		</section>

		<section class="section" aria-labelledby="uses-title">
			<div class="section-head">
				<h2 id="uses-title">{t('officehours.uses_title')}</h2>
				{#if canFollow}
					<Button class="follow" size="sm" icon={ICONS.link} onclick={() => (following = true)}
						>{t('officehours.follow')}</Button
					>
				{/if}
			</div>
			<p class="note">{t('officehours.uses_note')}</p>
			<Table
				rows={schedule.used_by ?? []}
				columns={useColumns}
				key={(u) => u.kind + u.id}
				label={t('officehours.uses_title')}
				emptyText={t('officehours.uses_empty')}
			/>
		</section>

		{#if canEdit}
			<DangerZone
				title={t('officehours.danger_title')}
				rows={[
					{
						title: t('officehours.delete'),
						consequence: schedule.used_by?.length
							? t('officehours.delete_in_use')
							: t('officehours.delete_consequence'),
						action: t('officehours.delete_menu'),
						disabled: !!schedule.used_by?.length,
						busy: busy === 'delete',
						onclick: () => void removeSchedule()
					}
				]}
			/>
		{/if}
	</div>

	{#if editing}
		<ScheduleSheet {schedule} {departments} onclose={() => (editing = false)} onsaved={(s) => fill(s)} />
	{/if}
	{#if overriding}
		<OverrideDialog
			{schedule}
			target={overriding}
			onclose={() => (overriding = null)}
			onsaved={(s) => {
				fill(s);
				line = {
					message: t(s.state.state === 'open' ? 'officehours.opened' : 'officehours.closed_done'),
					tone: 'ok'
				};
			}}
		/>
	{/if}
	{#if addingHoliday}
		<HolidayDialog
			onclose={() => (addingHoliday = false)}
			onadd={(h) =>
				(form.values.holidays = [...form.values.holidays, h].sort((a, b) => a.date.localeCompare(b.date)))}
		/>
	{/if}
	{#if following}
		<FollowDialog {schedule} onclose={() => (following = false)} onsaved={() => void load()} />
	{/if}
{/if}

<style>
	.schedule-page > form {
		display: flex;
		flex-direction: column;
		gap: var(--space-6);
	}
	.note {
		margin: 0 0 var(--space-3);
		color: var(--text-muted);
		font-size: var(--text-sm);
		max-width: var(--measure);
	}
	.state {
		margin: 0 0 var(--space-3);
	}
	.override-actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
	}
	.error {
		color: var(--danger);
		margin: var(--space-2) 0 0;
	}
	.sets-title {
		margin: var(--space-5) 0 var(--space-2);
		font-size: var(--text-md);
	}
	.sets {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(16rem, 1fr));
		gap: var(--space-2) var(--space-4);
		padding-block: var(--space-2);
	}
	.schedule-page :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
