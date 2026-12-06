<!--
  One trunk (/trunks/<id>, trunk.view): what it is, its live state with
  Test registration (POST /api/trunks/{id}/register, then the state
  again), its numbers, the departments that may use it with their call
  limits, and at the end turning it off and deleting it. Changes need
  trunk.edit from a system role; the edit sheet changes everything but
  the template, whose numbers are DIDs on the Numbers page.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import {
		deleteTrunk,
		getTrunk,
		getTrunkStatus,
		listDIDs,
		listDestinations,
		listProviders,
		registerTrunk,
		updateTrunk,
		type DID,
		type DestinationOption,
		type Provider,
		type Trunk,
		type TrunkStatus
	} from '#lib/api/trunks.ts';
	import { destinationParts } from '#lib/callrules/callrules.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { setPageTitle } from '#lib/shell/page.svelte.ts';
	import { poll } from '#lib/state/live.ts';
	import { can, canWrite } from '#lib/state/session.svelte.ts';
	import { defaultTransport, directionKey, templateName, trunkState } from '#lib/trunks/trunks.ts';
	import Button from '#lib/ui/Button.svelte';
	import DangerZone from '#lib/ui/DangerZone.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import Facts, { type Fact } from '#lib/ui/Facts.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import ValueCopy from '#lib/ui/ValueCopy.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import TrunkDepartmentsSheet from './TrunkDepartmentsSheet.svelte';
	import TrunkEditSheet from './TrunkEditSheet.svelte';

	const allowed = can('trunk.view');
	const canEdit = canWrite('trunk.edit');
	const id = $derived(page.params.id ?? '');

	let trunk = $state.raw<Trunk | null>(null);
	let status = $state.raw<TrunkStatus | null>(null);
	let providers = $state.raw<Provider[]>([]);
	let departments = $state.raw<Department[]>([]);
	let dids = $state.raw<DID[]>([]);
	let didTotal = $state(0);
	let fallback = $state.raw<DestinationOption | null>(null);
	let loadError = $state<string | null>(null);
	let notFound = $state(false);

	async function load() {
		try {
			trunk = await getTrunk(id);
			loadError = null;
			notFound = false;
			void loadStatus();
			void loadDIDs();
			const d = trunk.default_destination;
			fallback = d
				? ((await listDestinations({ ref: `${d.kind}:${d.id}` }).catch(() => []))[0] ?? null)
				: null;
		} catch (err) {
			if (err instanceof ApiError && err.status === 404) notFound = true;
			else loadError = err instanceof Error && err.message ? err.message : t('trunks.load_failed');
		}
	}

	async function loadStatus() {
		try {
			status = await getTrunkStatus(id);
		} catch {
			status = null;
		}
	}

	async function loadDIDs() {
		try {
			const p = await listDIDs({ trunk_id: id, limit: 10, offset: 0 });
			dids = p.items;
			didTotal = p.total;
		} catch {
			dids = [];
		}
	}

	$effect(() => {
		if (!allowed) return;
		void id;
		untrack(() => void load());
		const ctrl = new AbortController();
		listProviders(ctrl.signal).then(
			(p) => (providers = p.items),
			() => (providers = [])
		);
		if (can('department.view'))
			allDepartments(ctrl.signal).then(
				(list) => (departments = list),
				() => (departments = [])
			);
		const stop = poll(() => loadStatus(), { every: 15_000, immediate: false });
		return () => {
			ctrl.abort();
			stop();
		};
	});

	$effect(() => setPageTitle(trunk?.name ?? null));

	const shown = $derived(trunk ? trunkState(trunk, status) : null);
	const deptName = (did: string) => departments.find((d) => d.id === did)?.name ?? did;

	/* ── Test registration ── */

	let testing = $state(false);
	let testLine = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({
		message: '',
		tone: 'neutral'
	});

	async function testRegistration() {
		if (!trunk) return;
		testing = true;
		testLine = { message: t('trunks.register_waiting'), tone: 'neutral' };
		try {
			await registerTrunk(trunk.id);
			// The provider answers after the request; look a few times
			for (const wait of [1500, 3000, 5000]) {
				await new Promise((r) => setTimeout(r, wait));
				await loadStatus();
				if (status?.registration && status.registration !== 'Unregistered') break;
			}
			const s = status;
			testLine =
				s?.registered === true
					? { message: t('trunks.register_ok'), tone: 'ok' }
					: {
							message: t('trunks.register_failed', {
								state: s?.registration || t('trunks.state_unknown')
							}),
							tone: 'error'
						};
		} catch (err) {
			testLine = {
				message: err instanceof Error && err.message ? err.message : t('trunks.action_failed'),
				tone: 'error'
			};
		} finally {
			testing = false;
		}
	}

	/* ── Changes ── */

	let editing = $state(false);
	let assigning = $state(false);
	let busy = $state('');

	async function setEnabled(enabled: boolean) {
		if (!trunk) return;
		if (!enabled) {
			const ok = await confirm({
				title: t('trunks.disable_title'),
				message: t('trunks.disable_confirm', { name: trunk.name }),
				confirmLabel: t('trunks.disable'),
				confirmIcon: ICONS.disable,
				danger: true
			});
			if (!ok) return;
		}
		busy = 'enable';
		try {
			trunk = await updateTrunk(trunk.id, { enabled });
			toast.success(t(enabled ? 'trunks.enabled_done' : 'trunks.disabled_done', { name: trunk.name }));
			void loadStatus();
		} catch (err) {
			toast.error(err instanceof Error && err.message ? err.message : t('trunks.action_failed'));
		} finally {
			busy = '';
		}
	}

	async function remove() {
		if (!trunk) return;
		const ok = await confirm({
			title: t('trunks.delete_title'),
			message: t('trunks.delete_confirm', { name: trunk.name }),
			confirmLabel: t('trunks.delete'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		busy = 'delete';
		try {
			await deleteTrunk(trunk.id);
			toast.success(t('trunks.deleted_done', { name: trunk.name }));
			// eslint-disable-next-line svelte/no-navigation-without-resolve
			void goto(link('/trunks'));
		} catch (err) {
			toast.error(err instanceof Error && err.message ? err.message : t('trunks.action_failed'));
		} finally {
			busy = '';
		}
	}

	/* ── What is shown ── */

	/** The template's variant the trunk uses: its own, else the template's first */
	const variant = $derived.by(() => {
		const p = providers.find((x) => x.id === trunk?.template_id);
		return p?.variants.find((v) => v.id === trunk?.variant) ?? p?.variants[0];
	});
	const variantText = $derived.by(() => {
		const mode = variant?.mode ?? trunk?.settings.mode ?? '';
		if (!mode) return '';
		return t(mode === 'address' ? 'trunks.variant_address' : 'trunks.variant_register');
	});
	const transportText = $derived((trunk?.transport || defaultTransport(variant)).toUpperCase());

	const facts = $derived.by<Fact[]>(() => {
		if (!trunk) return [];
		const tr = trunk;
		return [
			{ label: t('trunks.fact_provider'), value: templateName(tr, providers) || t('trunks.generic') },
			{ label: t('trunks.fact_variant'), value: variantText },
			{ label: t('trunks.transport'), value: transportText },
			{ label: t('trunks.fact_main_number'), value: tr.main_number, empty: t('trunks.none') },
			{
				label: t('trunks.fact_call_limit'),
				value: tr.call_limit ? formatNumber(tr.call_limit) : t('trunks.no_limit')
			},
			{ label: t('trunks.col_direction'), value: t(directionKey(tr)) },
			{ label: t('trunks.fact_default'), value: defaultCell },
			{
				label: t('trunks.fact_password'),
				value: tr.has_password ? t('trunks.password_set') : t('trunks.password_none')
			}
		];
	});

	const liveFacts = $derived.by<Fact[]>(() => {
		const s = status;
		return [
			{ label: t('trunks.col_state'), value: stateCell },
			{ label: t('trunks.fact_registration'), value: s?.registration, empty: t('trunks.none') },
			{
				label: t('trunks.fact_reachable'),
				value: s?.reachable === null || !s ? '' : s.reachable ? t('trunks.yes') : t('trunks.no'),
				empty: t('trunks.not_known')
			},
			{ label: t('trunks.col_calls'), value: s ? formatNumber(s.calls_up) : '' },
			{
				label: t('trunks.col_last_error'),
				value: s?.last_error ? errorCell : '',
				empty: t('trunks.no_error')
			}
		];
	});

	type Assignment = { department_id: string; call_limit: number };
	const assignColumns = $derived<Column<Assignment>[]>([
		{ id: 'department', label: t('trunks.col_department'), cell: deptCell, primary: true },
		{ id: 'limit', label: t('trunks.fact_call_limit'), cell: limitCell, align: 'num' }
	]);
</script>

{#snippet defaultCell()}{#if fallback}{@const p = destinationParts(fallback)}{t('callrules.dest_option', {
			kind: p.kindKey ? t(p.kindKey) : p.kind,
			number: p.number,
			name: p.name || p.number
		})}{:else if trunk?.default_destination}{t('callrules.dest_hidden', {
			kind: trunk.default_destination.kind,
			id: trunk.default_destination.id
		})}{:else}<Empty word={t('trunks.default_refuse')} />{/if}{/snippet}
{#snippet stateCell()}{#if shown}<Status tone={shown.tone} label={t(shown.key)} />{/if}{/snippet}
{#snippet errorCell()}<span class="mono">{status?.last_error}</span>
	{#if status?.last_error_at}<span class="sub"><Time value={status.last_error_at} /></span>{/if}{/snippet}
{#snippet deptCell(a: Assignment)}{deptName(a.department_id)}{/snippet}
{#snippet limitCell(a: Assignment)}{a.call_limit
		? formatNumber(a.call_limit)
		: t('trunks.no_limit')}{/snippet}

{#if !allowed}
	<NoAccess />
{:else if notFound}
	<div class="page">
		<div class="page-head"><h1>{t('trunks.not_found_title')}</h1></div>
		<p>{t('trunks.not_found')}</p>
		<p><Button href={link('/trunks')} icon={ICONS.open}>{t('trunks.back_to_list')}</Button></p>
	</div>
{:else if loadError}
	<div class="page"><States kind="error" message={loadError} onretry={() => void load()} /></div>
{:else if !trunk}
	<div class="page"><States kind="loading" message={t('trunks.loading_one')} /></div>
{:else}
	<div class="page trunk-page">
		<div class="page-head">
			<h1>{trunk.name}</h1>
			{#if canEdit}
				<div class="page-actions">
					<Button class="edit-trunk" variant="primary" icon={ICONS.edit} onclick={() => (editing = true)}
						>{t('trunks.edit')}</Button
					>
				</div>
			{/if}
			<p class="page-description">{t('trunks.detail_description')}</p>
		</div>

		<section class="section" aria-labelledby="trunk-live-title">
			<div class="section-head">
				<h2 id="trunk-live-title">{t('trunks.live_title')}</h2>
				{#if canEdit && !trunk.enabled}
					<Button
						class="enable-trunk"
						size="sm"
						icon={ICONS.enable}
						busy={busy === 'enable'}
						onclick={() => void setEnabled(true)}>{t('trunks.enable')}</Button
					>
				{/if}
				{#if canEdit && trunk.enabled}
					<Button
						class="test-registration"
						size="sm"
						icon={ICONS.refresh}
						busy={testing}
						onclick={() => void testRegistration()}>{t('trunks.register')}</Button
					>
				{/if}
			</div>
			<Facts items={liveFacts} label={t('trunks.live_title')} />
			<FormStatus message={testLine.message} tone={testLine.tone} />
		</section>

		<section class="section" aria-labelledby="trunk-facts-title">
			<h2 id="trunk-facts-title">{t('trunks.facts_title')}</h2>
			<Facts items={facts} label={t('trunks.facts_title')} />
		</section>

		<section class="section" aria-labelledby="trunk-numbers-title">
			<div class="section-head">
				<h2 id="trunk-numbers-title">{t('trunks.numbers_title')}</h2>
				{#if can('number.view')}
					<Button size="sm" icon={ICONS.open} href={link(`/numbers?trunk=${encodeURIComponent(trunk.id)}`)}
						>{t('trunks.numbers_open')}</Button
					>
				{/if}
			</div>
			{#if dids.length}
				<ul class="numbers">
					{#each dids as d (d.id)}
						<li><ValueCopy value={d.number} label={t('trunks.copy_number', { number: d.number })} /></li>
					{/each}
				</ul>
				{#if didTotal > dids.length}<p class="sub">
						{t('trunks.numbers_more', { count: formatNumber(didTotal - dids.length) })}
					</p>{/if}
			{:else}
				<p class="sub">{t('trunks.numbers_empty')}</p>
			{/if}
		</section>

		<section class="section" aria-labelledby="trunk-departments-title">
			<div class="section-head">
				<h2 id="trunk-departments-title">{t('trunks.departments_title')}</h2>
				{#if canEdit}
					<Button class="edit-departments" size="sm" icon={ICONS.edit} onclick={() => (assigning = true)}
						>{t('trunks.departments_edit')}</Button
					>
				{/if}
			</div>
			<p class="sub">{t('trunks.departments_note')}</p>
			<Table
				rows={trunk.departments}
				columns={assignColumns}
				key={(a) => a.department_id}
				label={t('trunks.departments_title')}
				emptyText={t('trunks.departments_empty')}
			/>
		</section>

		{#if canEdit}
			<DangerZone
				title={t('trunks.danger_title')}
				rows={[
					...(trunk.enabled
						? [
								{
									title: t('trunks.disable'),
									consequence: t('trunks.disable_consequence'),
									action: t('trunks.disable_menu'),
									busy: busy === 'enable',
									onclick: () => void setEnabled(false)
								}
							]
						: []),
					{
						title: t('trunks.delete'),
						consequence: t('trunks.delete_consequence'),
						action: t('trunks.delete_menu'),
						busy: busy === 'delete',
						onclick: () => void remove()
					}
				]}
			/>
		{/if}
	</div>

	{#if editing}
		<TrunkEditSheet
			{trunk}
			{providers}
			onclose={() => (editing = false)}
			onsaved={(tr) => {
				trunk = tr;
				void load();
			}}
		/>
	{/if}
	{#if assigning}
		<TrunkDepartmentsSheet
			{trunk}
			{departments}
			onclose={() => (assigning = false)}
			onsaved={(tr) => (trunk = tr)}
		/>
	{/if}
{/if}

<style>
	.sub {
		margin: 0 0 var(--space-2);
		color: var(--text-muted);
		font-size: var(--text-sm);
		max-width: var(--measure);
	}
	.trunk-page :global(.mono) {
		font-family: var(--mono);
		font-size: var(--text-sm);
	}
	.numbers {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2) var(--space-4);
		margin: 0 0 var(--space-2);
		padding: 0;
		list-style: none;
	}
</style>
