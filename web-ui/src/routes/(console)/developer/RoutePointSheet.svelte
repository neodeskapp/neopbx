<!--
  Add or change a route point (route.edit): its name, a free internal
  number, how long a call waits for the application (1 to 300 seconds),
  and where a call goes that no application routed in time.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { createRoutePoint, updateRoutePoint, type RoutePoint } from '#lib/api/routepoints.ts';
	import type { Destination } from '#lib/api/trunks.ts';
	import DestinationPicker from '#lib/callrules/DestinationPicker.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';

	let {
		point = null,
		onclose,
		onsaved
	}: { point?: RoutePoint | null; onclose: () => void; onsaved: (p: RoutePoint) => void } = $props();

	const form = createForm({
		initial: untrack(() => ({
			name: point?.name ?? '',
			number: point?.number ?? '',
			timeout: point?.timeout_seconds ?? 10,
			fallback: (point?.fallback ?? null) as Destination | null
		})),
		validate: (v) => ({
			name: v.name.trim() ? undefined : t('route_points.name_required'),
			number: /^[1-9][0-9]{1,7}$/.test(v.number.trim()) ? undefined : t('route_points.number_required'),
			timeout: v.timeout >= 1 && v.timeout <= 300 ? undefined : t('route_points.timeout_range')
		}),
		submit: async (v) => {
			const body = {
				name: v.name.trim(),
				number: v.number.trim(),
				timeout_seconds: Number(v.timeout),
				fallback: v.fallback
			};
			onsaved(point ? await updateRoutePoint(point.id, body) : await createRoutePoint(body));
		}
	});
</script>

<Sheet
	class="route-point-sheet"
	title={point ? t('route_points.edit_title') : t('route_points.add_title')}
	subtitle={point?.name}
	status={form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field label={t('route_points.name')} error={form.errors.name} required>
			{#snippet children(f)}<Input
					{...f}
					data-autofocus
					maxlength={80}
					bind:value={form.values.name}
				/>{/snippet}
		</Field>
		<Field
			label={t('route_points.number')}
			hint={t('route_points.number_hint')}
			error={form.errors.number}
			width="short"
			required
		>
			{#snippet children(f)}<Input
					{...f}
					inputmode="numeric"
					maxlength={8}
					bind:value={form.values.number}
				/>{/snippet}
		</Field>
		<Field
			label={t('route_points.timeout')}
			hint={t('route_points.timeout_hint')}
			error={form.errors.timeout}
			width="short"
		>
			{#snippet children(f)}<Input
					{...f}
					type="number"
					min={1}
					max={300}
					bind:value={form.values.timeout}
				/>{/snippet}
		</Field>
		<Field label={t('route_points.fallback')} hint={t('route_points.fallback_hint')}>
			{#snippet children(f)}<DestinationPicker
					{...f}
					none={t('route_points.no_fallback')}
					bind:value={form.values.fallback}
				/>{/snippet}
		</Field>
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}
			>{point ? t('route_points.save') : t('route_points.create')}</Button
		>
	{/snippet}
</Sheet>
