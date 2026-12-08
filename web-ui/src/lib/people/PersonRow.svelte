<!--
  One person in the People list: the initials with a mark for what a caller
  meets now, the name and extension, a quiet line with the department and
  the devices (or why calls do not reach them, in amber), and at the end
  the state with the direct number or the role. The whole row is one link
  to the person's page.
-->
<script lang="ts">
	import type { Person } from '#lib/api/people.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Icon from '#lib/ui/Icon.svelte';
	import { formatPhone } from '#lib/i18n/format.ts';
	import PersonMark from './PersonMark.svelte';
	import { deviceWords, personState } from './reach.ts';

	let { person, href }: { person: Person; href: string } = $props();

	const shown = $derived(personState(person));
	const warn = $derived(
		person.reach === 'unreachable' || person.reach === 'no_device' || person.reach === 'extension_off'
	);
	const department = $derived(
		person.extension?.department_name ?? person.user.memberships[0]?.department_name ?? ''
	);
	const sub = $derived.by(() => {
		const parts: string[] = [];
		if (department) parts.push(department);
		if (person.reach === 'no_device') parts.push(t('people.sub_no_device'));
		else if (person.reach === 'no_extension') parts.push(t('people.sub_no_extension'));
		else if (person.reach === 'extension_off') parts.push(t('people.sub_extension_off'));
		else if (person.reach === 'unreachable') {
			const off = (person.devices ?? []).filter((d) => d.enabled);
			parts.push(
				off.length === 1
					? t('people.sub_device_offline', { device: t(deviceWords(off)[0] ?? 'own_devices.kind_other') })
					: t('people.sub_devices_offline')
			);
		} else if (person.devices) parts.push(...deviceWords(person.devices).map((k) => t(k)));
		return parts.join(', ');
	});
	const meta = $derived(
		person.direct_numbers?.length
			? formatPhone(person.direct_numbers[0] ?? '')
			: person.user.system_role_label || person.user.memberships[0]?.role_label || ''
	);
	const mark = $derived(
		shown.key === 'people.state_on_call' || shown.key === 'people.state_ringing'
			? 'live'
			: person.reach === 'reachable'
				? person.presence && person.presence.status !== 'available'
					? 'away'
					: 'good'
				: warn
					? person.reach === 'unreachable'
						? 'warn'
						: 'warn-ring'
					: 'off'
	);
</script>

<li class="person-row">
	<a class="row" {href}>
		<PersonMark name={person.user.display_name} {mark} />
		<span class="main">
			<span class="title-line">
				<span class="name">{person.user.display_name}</span>
				{#if person.extension}<span class="ext">{person.extension.number}</span>{/if}
			</span>
			{#if sub}<span class={['sub', warn && 'warn']}>{sub}</span>{/if}
		</span>
		<span class="end">
			<span class={['state', `is-${shown.tone}`, mark === 'live' && 'is-live']}>{t(shown.key)}</span>
			{#if meta}<span class="meta">{meta}</span>{/if}
		</span>
		<Icon name="chevron_right" class="chev" />
	</a>
</li>

<style>
	.person-row {
		display: block;
	}
	.row {
		display: grid;
		grid-template-columns: auto minmax(0, 1fr) auto auto;
		align-items: center;
		gap: var(--np-space-3, 12px) 20px;
		min-height: 64px;
		padding: 12px 10px;
		border-bottom: 1px solid var(--np-line);
		color: var(--np-ink);
		text-decoration: none;
		transition: background-color var(--np-motion-fill, 0.12s);
	}
	.row:hover {
		background: var(--np-hover);
	}
	.row:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: -2px;
	}
	.main {
		display: grid;
		gap: 2px;
		min-width: 0;
	}
	.title-line {
		display: flex;
		align-items: baseline;
		gap: 10px;
		min-width: 0;
	}
	.name {
		overflow: hidden;
		color: var(--np-ink);
		font-size: 15px;
		font-weight: 500;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.ext,
	.meta {
		flex: none;
		color: var(--np-ink-2);
		font-size: 13px;
		font-variant-numeric: tabular-nums;
	}
	.sub {
		overflow: hidden;
		color: var(--np-ink-2);
		font-size: 13px;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.sub.warn {
		color: var(--np-amber);
	}
	.end {
		display: flex;
		flex-direction: column;
		align-items: flex-end;
		gap: 2px;
		white-space: nowrap;
	}
	.state {
		color: var(--np-ink-2);
		font-size: 13px;
	}
	.state.is-good {
		color: var(--np-lime-ink);
		font-weight: 500;
	}
	.state.is-warning {
		color: var(--np-amber);
		font-weight: 500;
	}
	.state.is-live {
		color: var(--np-ink);
		font-weight: 500;
	}
	.row :global(.chev) {
		color: var(--np-ink-2);
	}
	@media (max-width: 640px) {
		.row {
			grid-template-columns: auto minmax(0, 1fr) auto;
			gap: 12px;
			padding: 12px 4px;
		}
		.row :global(.chev) {
			display: none;
		}
		.meta {
			display: none;
		}
	}
</style>
