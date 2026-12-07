<!--
  Overview (/), the first page after sign-in: the state of the phone
  system as far as the person may see it (GET /api/overview). The link to
  Asterisk, the calls up now, the devices with whether each is registered
  (device.view, else one's own extension's), and the trunks with whether
  each is up (trunk.view). Sentences and rows, no tiles.

  It loads again when a live event says something changed (a call started
  or ended, a registration, a trunk, the link), and every 30 seconds;
  while live updates are paused it holds still and says that changes
  wait.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { getOverview, type Overview, type OverviewDevice, type OverviewTrunk } from '#lib/api/calls.ts';
	import { ApiError } from '#lib/api/client.ts';
	import {
		TRUNK_STATE_KEY,
		devicesInOrder,
		linkWords,
		reloadsOverview,
		trunkTone,
		trunksUp
	} from '#lib/calls/overview.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { setPageTitle } from '#lib/shell/page.svelte.ts';
	import { onConsoleEvents } from '#lib/shell/live-events.svelte.ts';
	import { HeldPushes } from '#lib/state/held-pushes.svelte.ts';
	import { reloadWhileShown } from '#lib/state/live.ts';
	import { markUpdated } from '#lib/state/live-updates.svelte.ts';
	import { can, session } from '#lib/state/session.svelte.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import LiveStatus from '#lib/ui/LiveStatus.svelte';
	import NewEntries from '#lib/ui/NewEntries.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import type { Column } from '#lib/ui/table.ts';

	const allowed = $derived(session.nav.some((a) => a.id === 'admin'));

	$effect(() => setPageTitle(t('server.nav.entry_home')));

	/** The devices the page lists; the sentence counts them all */
	const MAX_DEVICES = 50;

	let overview = $state.raw<Overview | null>(null);
	let loadError = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		const from = held.begin();
		try {
			const o = await getOverview();
			if (gen !== generation) return;
			overview = o;
			loadError = null;
			markUpdated();
			held.loaded(from);
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status !== 500 ? err.message : t('home.load_failed');
		}
	}

	const held = new HeldPushes(load);
	let pushTimer: ReturnType<typeof setTimeout> | undefined;

	$effect(() => {
		if (!allowed) return;
		untrack(() => void load());
		const stopPoll = reloadWhileShown(load);
		const off = onConsoleEvents((e) => {
			if (!reloadsOverview(e.type)) return;
			// Several changes in a moment load once
			clearTimeout(pushTimer);
			pushTimer = setTimeout(() => held.push(), 500);
		});
		return () => {
			stopPoll();
			off();
			clearTimeout(pushTimer);
		};
	});

	const words = $derived(overview ? linkWords(overview) : null);
	const devices = $derived(overview?.devices ? devicesInOrder(overview.devices) : []);
	const trunks = $derived(overview?.trunks ?? []);
	const up = $derived(trunksUp(trunks));
	let sectionsBox = $state<HTMLElement | null>(null);

	const deviceColumns = $derived<Column<OverviewDevice>[]>([
		{ id: 'name', label: t('home.col_device'), cell: deviceCell, primary: true },
		{ id: 'extension', label: t('home.col_extension'), cell: extensionCell },
		{ id: 'state', label: t('home.col_registration'), cell: registrationCell }
	]);
	const trunkColumns = $derived<Column<OverviewTrunk>[]>([
		{ id: 'name', label: t('home.col_trunk'), cell: trunkCell, primary: true },
		{ id: 'state', label: t('home.col_state'), cell: trunkStateCell },
		{ id: 'calls', label: t('home.col_calls'), cell: trunkCallsCell, align: 'num' }
	]);
</script>

{#snippet deviceCell(d: OverviewDevice)}{d.name}{/snippet}
{#snippet extensionCell(d: OverviewDevice)}{d.extension}<span class="cell-sub">{d.extension_name}</span
	>{/snippet}
{#snippet registrationCell(d: OverviewDevice)}{#if !d.enabled}<Status
			tone="neutral"
			label={t('home.device_off')}
		/>{:else if d.registered}<Status tone="good" label={t('home.device_registered')} />{:else}<Status
			tone="warning"
			label={t('home.device_not_registered')}
		/>{/if}{/snippet}
{#snippet trunkCell(x: OverviewTrunk)}{x.name}{#if x.registration}<span class="cell-sub"
			>{x.registration}</span
		>{/if}{/snippet}
{#snippet trunkStateCell(x: OverviewTrunk)}<Status
		tone={trunkTone(x.state)}
		label={t(TRUNK_STATE_KEY[x.state])}
	/>{/snippet}
{#snippet trunkCallsCell(x: OverviewTrunk)}{formatNumber(x.calls_up)}{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page overview-page" bind:this={sectionsBox}>
		<div class="page-head">
			<h1>{t('server.nav.entry_home')}</h1>
			<LiveStatus />
		</div>

		{#if !overview}
			{#if loadError}
				<States kind="error" message={loadError} onretry={() => void load()} />
			{:else}
				<States kind="loading" message={t('home.loading')} />
			{/if}
		{:else}
			<NewEntries {held} focus={() => sectionsBox} />
			<section class="section" aria-labelledby="home-link">
				<h2 id="home-link">{t('home.link_title')}</h2>
				<p class="state-line">
					{#if words}<Status tone={words.tone} label={t(words.key)} />{/if}
				</p>
				{#if words}<p class="section-note">{t(words.textKey)}</p>{/if}
				{#if can('server.config')}
					<p><a href={link('/admin/settings/network/phone-engine')}>{t('home.link_details')}</a></p>
				{/if}
			</section>

			<section class="section" aria-labelledby="home-calls">
				<h2 id="home-calls">{t('home.calls_title')}</h2>
				<p>
					{overview.calls_now === 0
						? t('home.calls_none')
						: t(pluralKey('home.calls_now_one', 'home.calls_now_other', overview.calls_now), {
								count: formatNumber(overview.calls_now)
							})}
				</p>
				<p>
					{#if can('call.view')}
						<a href={link('/supervisor/live')}>{t('home.calls_live_link')}</a>
					{:else}
						<a href={link('/phone/calls')}>{t('home.calls_log_link')}</a>
					{/if}
				</p>
			</section>

			{#if overview.devices}
				<section class="section" aria-labelledby="home-devices">
					<h2 id="home-devices">{t('home.devices_title')}</h2>
					<p>
						{overview.devices_on === 0
							? t('home.devices_none')
							: t('home.devices_registered', {
									registered: formatNumber(overview.devices_registered),
									total: formatNumber(overview.devices_on)
								})}
					</p>
					{#if devices.length}
						<div class="overview-table">
							<Table
								rows={devices.slice(0, MAX_DEVICES)}
								columns={deviceColumns}
								key={(d) => d.id}
								label={t('home.devices_title')}
								scrollX
							/>
						</div>
						{#if devices.length > MAX_DEVICES}
							<p class="section-note">
								{t('home.devices_more', {
									shown: formatNumber(MAX_DEVICES),
									total: formatNumber(devices.length)
								})}
							</p>
						{/if}
					{/if}
				</section>
			{/if}

			{#if overview.trunks}
				<section class="section" aria-labelledby="home-trunks">
					<h2 id="home-trunks">{t('home.trunks_title')}</h2>
					<p>
						{trunks.length === 0
							? t('home.trunks_none')
							: up.on === 0
								? t(pluralKey('home.trunks_all_off_one', 'home.trunks_all_off_other', trunks.length), {
										count: formatNumber(trunks.length)
									})
								: t('home.trunks_up', { up: formatNumber(up.up), on: formatNumber(up.on) })}
					</p>
					{#if trunks.length}
						<div class="overview-table">
							<Table
								rows={trunks}
								columns={trunkColumns}
								key={(x) => x.id}
								label={t('home.trunks_title')}
								scrollX
							/>
						</div>
					{/if}
				</section>
			{/if}
		{/if}
	</div>
{/if}

<style>
	.state-line {
		margin: 0;
	}
	.overview-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
