<!--
  Call rules (/call-rules, route.view): how calls find their way, one tab
  at a time (?tab=):

    outbound    the ordered outbound rules and Try a number
    inbound     the inbound rules by caller, per DID
    blocked     blocked numbers and refused ranges
    emergency   the emergency route of the server and the departments

  Each tab is its own component in lib/callrules and loads its data. The
  trunks and departments the tabs name are loaded once here.
-->
<script lang="ts">
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import { listTrunks, type Trunk } from '#lib/api/trunks.ts';
	import BlockedTab from '#lib/callrules/BlockedTab.svelte';
	import EmergencyTab from '#lib/callrules/EmergencyTab.svelte';
	import InboundTab from '#lib/callrules/InboundTab.svelte';
	import OutboundTab from '#lib/callrules/OutboundTab.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import Tabs from '#lib/ui/Tabs.svelte';

	const TABS = ['outbound', 'inbound', 'blocked', 'emergency'] as const;
	type Tab = (typeof TABS)[number];
	const TITLE: Record<Tab, string> = {
		outbound: 'callrules.tab_outbound',
		inbound: 'callrules.tab_inbound',
		blocked: 'callrules.tab_blocked',
		emergency: 'callrules.tab_emergency'
	};

	const allowed = can('route.view');
	const tab = $derived<Tab>(
		(TABS as readonly string[]).includes(page.url.searchParams.get('tab') ?? '')
			? (page.url.searchParams.get('tab') as Tab)
			: 'outbound'
	);

	function go(id: string) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link(id === 'outbound' ? '/call-rules' : `/call-rules?tab=${id}`), { reset: false });
	}

	let trunks = $state.raw<Trunk[]>([]);
	let departments = $state.raw<Department[]>([]);
	$effect(() => {
		if (!allowed) return;
		const ctrl = new AbortController();
		if (can('trunk.view'))
			listTrunks(ctrl.signal).then(
				(p) => (trunks = p.items),
				() => (trunks = [])
			);
		if (can('department.view'))
			allDepartments(ctrl.signal).then(
				(list) => (departments = list),
				() => (departments = [])
			);
		return () => ctrl.abort();
	});
</script>

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page page-wide call-rules-page">
		<div class="page-head">
			<h1>{t('server.nav.call_rules')}</h1>
			<p class="page-description">{t('callrules.description')}</p>
		</div>
		<ReadOnlyHint writes={['route.edit']} />
		<Tabs
			tabs={TABS.map((id) => ({ id, label: t(TITLE[id]) }))}
			value={tab}
			label={t('callrules.tabs_label')}
			onchange={go}
		/>
		{#key tab}
			{#if tab === 'outbound'}
				<OutboundTab {trunks} {departments} />
			{:else if tab === 'inbound'}
				<InboundTab />
			{:else if tab === 'blocked'}
				<BlockedTab {departments} />
			{:else}
				<EmergencyTab {trunks} {departments} />
			{/if}
		{/key}
	</div>
{/if}
