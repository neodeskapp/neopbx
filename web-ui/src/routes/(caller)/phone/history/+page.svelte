<!--
  History (/phone/history): the calls of one's own extension from the
  call journal, newest first, all of them or only the missed ones, with
  Call back. The filter and the page are in the address. Missed calls
  are picked out of each page of the journal (a call to the extension
  that nobody answered, whatever its outcome).
-->
<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { ApiError } from '#lib/api/client.ts';
	import { listCalls, type Call } from '#lib/api/calls.ts';
	import { formatDuration } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { ERROR_KEY } from '#lib/softphone/labels.ts';
	import { SoftphoneError } from '#lib/softphone/types.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Icon from '#lib/ui/Icon.svelte';
	import Pagination from '#lib/ui/Pagination.svelte';
	import SegmentedFilter from '#lib/ui/SegmentedFilter.svelte';
	import States from '#lib/ui/States.svelte';
	import Time from '#lib/ui/Time.svelte';
	import { link } from '#lib/nav.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import { historyRows, KIND_LABEL } from '#lib/webcaller/history.ts';

	const PAGE = 50;
	const missedOnly = $derived(page.url.searchParams.get('show') === 'missed');
	const pageNo = $derived(Math.max(1, Number(page.url.searchParams.get('page')) || 1));
	const ext = $derived(caller.profile?.extension ?? null);
	const ready = $derived(caller.phone?.snapshot.registration === 'registered');

	let calls = $state.raw<Call[]>([]);
	let total = $state(0);
	let loadState = $state<'loading' | 'ready' | 'error'>('loading');
	let error = $state('');
	let message = $state('');
	let gen = 0;

	async function load() {
		const e = ext;
		if (!e) return;
		const my = ++gen;
		loadState = 'loading';
		try {
			const res = await listCalls({
				extension_id: e.id,
				limit: PAGE,
				offset: (pageNo - 1) * PAGE
			});
			if (my !== gen) return;
			calls = res.items;
			total = res.total;
			loadState = 'ready';
		} catch (err) {
			if (my !== gen) return;
			error = err instanceof ApiError ? err.message : t('webcaller.history.load_failed');
			loadState = 'error';
		}
	}

	$effect(() => {
		void [ext?.id, missedOnly, pageNo];
		void load();
	});

	const numbers = $derived(new Map(caller.colleagues.map((c) => [c.extension_id, c.number])));
	const rows = $derived(ext ? historyRows(calls, ext.id, missedOnly, (id) => numbers.get(id) ?? '') : []);

	/** This page's own address with another view (link() adds the base) */
	function view(missed: boolean, n: number, push: boolean) {
		const parts = [missed ? 'show=missed' : '', n > 1 ? `page=${n}` : ''].filter(Boolean);
		const qs = parts.join('&');
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link('/phone/history' + (qs ? '?' + qs : '')), { replace: !push, reset: false });
	}

	function show(value: 'all' | 'missed') {
		view(value === 'missed', 1, false);
	}

	function goPage(n: number) {
		view(missedOnly, n, true);
	}

	async function callBack(number: string) {
		message = '';
		try {
			await caller.dial(number);
			// eslint-disable-next-line svelte/no-navigation-without-resolve
			void goto(link('/phone'));
		} catch (err) {
			message = err instanceof SoftphoneError ? t(ERROR_KEY[err.code]) : t('webcaller.call_failed');
		}
	}
</script>

<div class="page-head">
	<h1>{t('webcaller.nav.history')}</h1>
</div>

<SegmentedFilter
	label={t('webcaller.history.filter')}
	options={[
		{ value: 'all', label: t('webcaller.history.all') },
		{ value: 'missed', label: t('webcaller.history.missed') }
	]}
	value={missedOnly ? 'missed' : 'all'}
	onchange={show}
/>

{#if message}<FormStatus {message} tone="error" />{/if}

{#if !caller.profile && !caller.profileFailed}
	<States kind="loading" />
{:else if !ext}
	<States kind="empty" message={t('softphone.error.no_extension')} />
{:else if loadState === 'loading'}
	<States kind="loading" />
{:else if loadState === 'error'}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if rows.length === 0}
	<States
		kind="empty"
		message={missedOnly ? t('webcaller.history.empty_missed') : t('webcaller.history.empty')}
	/>
{:else}
	<ul class="calls">
		{#each rows as r (r.id)}
			{@const k = KIND_LABEL[r.kind]}
			<li class="call">
				<span class={['kind', r.kind === 'missed' && 'is-missed']}><Icon name={k.icon} /></span>
				<div class="what">
					<span class="who">{r.name || r.number || t('webcaller.history.hidden_number')}</span>
					<span class="meta">
						<span>{t(k.key)}</span>
						{#if r.name && r.number}<span class="mono">{r.number}</span>{/if}
						<Time value={r.at} relative />
						{#if r.talk_seconds > 0}<span>{formatDuration(r.talk_seconds)}</span>{/if}
						{#if r.elsewhere}<span>{t('webcaller.history.elsewhere')}</span>{/if}
					</span>
				</div>
				{#if r.callback}
					<Button
						size="sm"
						icon="call"
						disabled={!ready}
						aria-label={t('webcaller.history.call_back_name', { name: r.name || r.number })}
						onclick={() => void callBack(r.callback)}>{t('webcaller.history.call_back')}</Button
					>
				{/if}
			</li>
		{/each}
	</ul>
	{#if total > PAGE}
		<Pagination page={pageNo} pageSize={PAGE} {total} onchange={goPage} />
	{/if}
{/if}

<style>
	.calls {
		margin: 0;
		padding: 0;
		list-style: none;
	}
	.call {
		display: flex;
		align-items: center;
		gap: var(--space-3);
		min-height: 56px;
		padding-block: var(--space-2);
		border-bottom: 1px solid var(--rule);
	}
	.kind {
		color: var(--text-muted);
	}
	.kind.is-missed {
		color: var(--danger);
	}
	.what {
		display: flex;
		flex: 1;
		flex-direction: column;
		min-width: 0;
	}
	.who {
		overflow-wrap: anywhere;
	}
	.is-missed + .what .who {
		color: var(--danger);
	}
	.meta {
		display: flex;
		flex-wrap: wrap;
		gap: 0 var(--space-3);
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
