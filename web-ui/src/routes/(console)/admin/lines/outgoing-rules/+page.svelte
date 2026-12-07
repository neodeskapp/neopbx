<!--
  Outgoing rules (/admin/lines/outgoing-rules, route.view): outbound rules
  and Try a number, inbound caller rules and blocked numbers. Emergency
  calls sits in its own tab under Lines (/admin/lines/emergency).
-->
<script lang="ts">
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import { listTrunks, type Trunk } from '#lib/api/trunks.ts';
	import BlockedTab from '#lib/callrules/BlockedTab.svelte';
	import InboundTab from '#lib/callrules/InboundTab.svelte';
	import OutboundTab from '#lib/callrules/OutboundTab.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import EntryTabs from '#lib/shell/EntryTabs.svelte';
	import { entryTitle } from '#lib/shell/nav-model.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can, session } from '#lib/state/session.svelte.ts';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import Tabs from '#lib/ui/Tabs.svelte';

	const TABS = ['outbound', 'inbound', 'blocked'] as const;
	type Tab = (typeof TABS)[number];
	const TITLE: Record<Tab, string> = {
		outbound: 'callrules.tab_outbound',
		inbound: 'callrules.tab_inbound',
		blocked: 'callrules.tab_blocked'
	};

	const allowed = can('route.view');
	const tab = $derived<Tab>(
		(TABS as readonly string[]).includes(page.url.searchParams.get('tab') ?? '')
			? (page.url.searchParams.get('tab') as Tab)
			: 'outbound'
	);

	function go(id: string) {
		const dest = link(
			id === 'outbound' ? '/admin/lines/outgoing-rules' : `/admin/lines/outgoing-rules?tab=${id}`
		);
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(dest, { reset: false });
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
			<h1>{entryTitle(session.nav, 'admin', 'lines', t('server.nav.outgoing_rules'))}</h1>
		</div>
		<EntryTabs area="admin" entry="lines" />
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
			{:else}
				<BlockedTab {departments} />
			{/if}
		{/key}
	</div>
{/if}
