<!--
  The week grid of office hours: one row per weekday with its open ranges
  and its breaks as time fields, and a bar that draws the day. Every range
  is two native time fields and a remove button, so the grid works with
  the keyboard and a screen reader alone. A day's menu copies it to the
  weekdays or the whole week, or clears it. An end of 00:00 is midnight.
-->
<script lang="ts">
	import { DAYS, type Day, type ScheduleRange } from '#lib/api/schedules.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import IconButton from '#lib/ui/IconButton.svelte';
	import Input from '#lib/ui/Input.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import { ICONS } from '#lib/util/display.ts';
	import {
		DAY_KEY,
		copyDay,
		dayRanges,
		nextRange,
		overlaps,
		rangeProblem,
		sortWeek,
		stretches
	} from './hours.ts';

	interface Props {
		hours: ScheduleRange[];
		breaks: ScheduleRange[];
		disabled?: boolean;
	}

	let { hours = $bindable(), breaks = $bindable(), disabled = false }: Props = $props();

	const WEEKDAYS: Day[] = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'];

	const badHours = $derived(overlaps(hours));
	const badBreaks = $derived(overlaps(breaks));

	// The time field shows 00:00 for an end at midnight; the server takes 24:00.
	const shown = (end: string) => (end === '24:00' ? '00:00' : end);
	const taken = (end: string) => (end === '00:00' ? '24:00' : end);

	function list(kind: 'hours' | 'breaks') {
		return kind === 'hours' ? hours : breaks;
	}
	function set(kind: 'hours' | 'breaks', next: ScheduleRange[]) {
		if (kind === 'hours') hours = sortWeek(next);
		else breaks = sortWeek(next);
	}
	function change(kind: 'hours' | 'breaks', r: ScheduleRange, field: 'start' | 'end', value: string) {
		set(
			kind,
			list(kind).map((x) => (x === r ? { ...x, [field]: field === 'end' ? taken(value) : value } : x))
		);
	}
	function add(kind: 'hours' | 'breaks', day: Day) {
		set(kind, [...list(kind), nextRange(list(kind), day, kind)]);
	}
	function remove(kind: 'hours' | 'breaks', r: ScheduleRange) {
		set(
			kind,
			list(kind).filter((x) => x !== r)
		);
	}
	function copy(day: Day, to: Day[]) {
		hours = copyDay(hours, day, to);
		breaks = copyDay(breaks, day, to);
	}
	function clear(day: Day) {
		hours = hours.filter((r) => r.day !== day);
		breaks = breaks.filter((r) => r.day !== day);
	}

	function problem(kind: 'hours' | 'breaks', r: ScheduleRange): string {
		const p = rangeProblem(r);
		if (p === 'format') return t('officehours.range_format');
		if (p === 'order') return t('officehours.range_order');
		const bad = kind === 'hours' ? badHours : badBreaks;
		return bad.has(list(kind).indexOf(r)) ? t('officehours.range_overlap') : '';
	}
</script>

{#snippet ranges(kind: 'hours' | 'breaks', day: Day)}
	<ul class="ranges">
		{#each dayRanges(list(kind), day) as r, i (kind + day + i)}
			{@const why = problem(kind, r)}
			<li class={['range', why && 'is-invalid']}>
				<Input
					type="time"
					small
					class="time"
					value={r.start}
					{disabled}
					aria-label={t(kind === 'hours' ? 'officehours.open_from' : 'officehours.break_from', {
						day: t(DAY_KEY[day])
					})}
					aria-invalid={why ? true : undefined}
					onchange={(e) => change(kind, r, 'start', e.currentTarget.value)}
				/>
				<span class="dash" aria-hidden="true">–</span>
				<Input
					type="time"
					small
					class="time"
					value={shown(r.end)}
					{disabled}
					aria-label={t(kind === 'hours' ? 'officehours.open_until' : 'officehours.break_until', {
						day: t(DAY_KEY[day])
					})}
					aria-invalid={why ? true : undefined}
					onchange={(e) => change(kind, r, 'end', e.currentTarget.value)}
				/>
				{#if !disabled}
					<IconButton
						icon={ICONS.delete}
						class="remove-range"
						label={t(kind === 'hours' ? 'officehours.remove_range' : 'officehours.remove_break', {
							day: t(DAY_KEY[day])
						})}
						onclick={() => remove(kind, r)}
					/>
				{/if}
				{#if why}<span class="why" role="alert">{why}</span>{/if}
			</li>
		{/each}
	</ul>
	{#if !disabled}
		<Button
			size="sm"
			variant="ghost"
			icon={ICONS.add}
			class={kind === 'hours' ? 'add-range' : 'add-break'}
			aria-label={t(kind === 'hours' ? 'officehours.add_range_to' : 'officehours.add_break_to', {
				day: t(DAY_KEY[day])
			})}
			onclick={() => add(kind, day)}
			>{t(kind === 'hours' ? 'officehours.add_range' : 'officehours.add_break')}</Button
		>
	{/if}
{/snippet}

<div class="week-wrap">
	<table class="week">
		<caption class="sr-only">{t('officehours.week_caption')}</caption>
		<thead>
			<tr>
				<th scope="col">{t('officehours.day')}</th>
				<th scope="col">{t('officehours.hours')}</th>
				<th scope="col">{t('officehours.breaks')}</th>
				{#if !disabled}<th scope="col"><span class="sr-only">{t('officehours.day_actions')}</span></th>{/if}
			</tr>
		</thead>
		<tbody>
			{#each DAYS as day (day)}
				<tr data-day={day}>
					<th scope="row" class="day">
						<span>{t(DAY_KEY[day])}</span>
						<span class="bar" aria-hidden="true">
							{#each stretches(hours, breaks, day) as s, i (i)}
								<span
									class={['stretch', `is-${s.kind}`]}
									style:inset-inline-start="{s.left}%"
									style:width="{s.width}%"
								></span>
							{/each}
						</span>
					</th>
					<td>{@render ranges('hours', day)}</td>
					<td>{@render ranges('breaks', day)}</td>
					{#if !disabled}
						<td class="actions">
							<MenuButton kebab label={t('officehours.day_menu', { day: t(DAY_KEY[day]) })}>
								<MenuItem icon={ICONS.copy} onselect={() => copy(day, WEEKDAYS)}
									>{t('officehours.copy_weekdays')}</MenuItem
								>
								<MenuItem icon={ICONS.duplicate} onselect={() => copy(day, [...DAYS])}
									>{t('officehours.copy_week')}</MenuItem
								>
								<MenuItem icon={ICONS.delete} danger onselect={() => clear(day)}
									>{t('officehours.clear_day')}</MenuItem
								>
							</MenuButton>
						</td>
					{/if}
				</tr>
			{/each}
		</tbody>
	</table>
</div>

<style>
	.week-wrap {
		/* Positioned, so the hidden headings stay inside the scroll area
		   instead of widening the page on a phone. */
		position: relative;
		overflow-x: auto;
	}
	.week {
		width: 100%;
		border-collapse: collapse;
	}
	.week th,
	.week td {
		padding: var(--space-2) var(--space-3);
		border-block-end: 1px solid var(--border);
		text-align: start;
		vertical-align: top;
	}
	.week thead th {
		color: var(--text-muted);
		font-size: var(--text-sm);
		font-weight: 600;
	}
	.day {
		min-width: 9rem;
		font-weight: 600;
	}
	.bar {
		position: relative;
		display: block;
		height: var(--space-2);
		margin-block-start: var(--space-2);
		background: var(--bg-subtle);
		border-radius: var(--radius-sm);
	}
	.stretch {
		position: absolute;
		inset-block: 0;
		border-radius: var(--radius-sm);
	}
	.stretch.is-open {
		background: var(--success);
	}
	.stretch.is-break {
		background: var(--warning);
	}
	.ranges {
		list-style: none;
		margin: 0;
		padding: 0;
		display: grid;
		gap: var(--space-1);
	}
	.range {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-1);
	}
	.range :global(.time) {
		width: 7.5rem;
	}
	.dash {
		color: var(--text-muted);
	}
	.why {
		flex-basis: 100%;
		color: var(--danger);
		font-size: var(--text-sm);
	}
	.actions {
		width: 1%;
	}
</style>
