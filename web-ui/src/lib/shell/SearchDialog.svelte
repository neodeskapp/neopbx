<!--
  Global search: one field for pages, things to do, settings and the
  records the server finds (people, and what features add). Opened from the top bar, with Ctrl+K /
  Cmd+K anywhere, or "/" when focus is not in a field (the shell listens
  for the keys and sets `open`). Pages come from the navigation the server
  sent (only pages this person may open); settings from the Settings page's
  own list, filtered by the account's permissions (lib/settings/search.ts);
  actions from actions.ts; records from GET /api/search, asked for a
  moment after typing stops. Each group names how many matched.
  With the field empty, the account's recent searches show (kept in this
  browser only); one is picked to search it again.

  A modal dialog: combobox field with a listbox of results in groups.
  ArrowUp and ArrowDown move, Enter opens, Escape closes and returns
  focus. Once the arrows have moved into the list, Home and End jump to
  the first and last result; while typing they move the caret. Tab cycles
  through the field, Cancel and Clear recent searches (trapTab, as in
  Dialog); a click on the dimmed page closes. On
  phones and touch screens, which have no Escape key, Cancel next to the
  field closes it too.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { goto } from '$app/navigation';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t, tf, tn } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { REVEAL_EVENT } from '#lib/settings/reveal-event.ts';
	import { settingEntries } from '#lib/settings/search.ts';
	import { can, session } from '#lib/state/session.svelte.ts';
	import { theme } from '#lib/state/theme.svelte.ts';
	import Icon from '#lib/ui/Icon.svelte';
	import { trapTab } from '#lib/ui/focus.ts';
	import { openLayer } from '#lib/ui/layers.ts';
	import { portal } from '#lib/ui/portal.ts';
	import { searchActions } from './actions.ts';
	import { searchRecords, type SearchRecordList } from './api.ts';
	import { searchPages } from './nav-model.ts';
	import { runAction } from './run-action.ts';
	import {
		addRecent,
		groupResults,
		readRecent,
		recentKey,
		searchGrouped,
		writeRecent,
		MAX_RECORDS,
		MIN_RECORD_QUERY,
		type ResultKind,
		type SearchResult
	} from './search.ts';

	let { open = $bindable(false) }: { open?: boolean } = $props();

	const uid = $props.id();
	const ESC_KEY = 'Esc';
	/** How long after the last key the records are asked for */
	const RECORD_DELAY_MS = 200;

	let query = $state('');
	let active = $state(0);
	/** The arrows moved into the list: Home and End move there, not the caret */
	let inList = false;
	let dialog = $state<HTMLElement | null>(null);
	let input = $state<HTMLInputElement | null>(null);
	let overlay = $state<HTMLElement | null>(null);
	/** The server's records and the words they were found for */
	let records = $state.raw<{ q: string; list: SearchRecordList } | null>(null);

	const pages = $derived(searchPages(session.nav));
	const settings = $derived(settingEntries({ t, can, owner: session.isOwner }));
	const actions = $derived(
		searchActions({
			can,
			dark: theme.shown === 'dark',
			t
		})
	);
	// Records found for other words than the field holds now are not shown
	const shownRecords = $derived(records && records.q === query.trim() ? records.list : null);
	const found = $derived(searchGrouped(query, { pages, actions, settings, records: shownRecords }));

	/** Recent searches of this account, in this browser only */
	const storeKey = $derived(session.user ? recentKey(session.user.id) : '');
	let recent = $state<string[]>([]);
	function store(): Storage | null {
		try {
			return window.localStorage;
		} catch {
			return null;
		}
	}
	const recentResults = $derived(
		recent.map((q): SearchResult => ({
			kind: 'recent',
			title: q,
			sub: '',
			href: '',
			external: false,
			icon: 'history'
		}))
	);

	const typed = $derived(query.trim() !== '');
	const results = $derived(typed ? found.results : recentResults);
	const groups = $derived(groupResults(results));
	const optionId = (i: number) => `${uid}-opt-${i}`;

	const GROUP_KEY: Record<ResultKind, string> = {
		recent: 'search.group_recent',
		page: 'search.group_pages',
		action: 'search.group_actions',
		setting: 'search.group_settings',
		record: 'search.results'
	};
	const ICON: Record<ResultKind, string> = {
		recent: 'history',
		page: 'arrow_forward',
		action: 'arrow_forward',
		setting: 'settings',
		record: 'arrow_forward'
	};

	/** "8 of 23" when the list leaves some out */
	function groupCount(kind: ResultKind, shown: number): string {
		const total = typed ? found.totals[kind] : shown;
		return total > shown
			? t('search.group_count_of', { shown: formatNumber(shown), total: formatNumber(total) })
			: formatNumber(shown);
	}

	const status = $derived(
		!typed
			? ''
			: !results.length
				? t('search.no_results_for', { query: query.trim() })
				: tn('search.count_one', 'search.count', results.length)
	);

	/** The highlighted result, kept inside the list when results change */
	const current = $derived(results.length ? Math.min(active, results.length - 1) : -1);

	// The server's records for the words typed, a moment after typing stops; a
	// newer query cancels the request of an older one, and a failed request
	// leaves the group out (pages, actions and settings still show)
	$effect(() => {
		const q = query.trim();
		if (!open || q.length < MIN_RECORD_QUERY) {
			records = null;
			return;
		}
		const ctrl = new AbortController();
		const timer = setTimeout(() => {
			searchRecords(q, MAX_RECORDS, ctrl.signal)
				.then((list) => void (records = { q, list }))
				.catch(() => {
					if (!ctrl.signal.aborted) records = null;
				});
		}, RECORD_DELAY_MS);
		return () => {
			clearTimeout(timer);
			ctrl.abort();
		};
	});

	function close() {
		open = false;
	}

	function setActive(i: number) {
		if (i < 0 || i >= results.length) return;
		active = i;
		document.getElementById(optionId(i))?.scrollIntoView({ block: 'nearest' });
	}

	function remember() {
		if (!typed || !storeKey) return;
		recent = addRecent(recent, query);
		writeRecent(store(), storeKey, recent);
	}

	function clearRecent() {
		recent = [];
		if (storeKey) writeRecent(store(), storeKey, []);
		input?.focus();
	}

	async function go(i: number) {
		const r: SearchResult | undefined = results[i];
		if (!r) return;
		if (r.kind === 'recent') {
			query = r.title;
			active = 0;
			inList = false;
			input?.focus();
			return;
		}
		remember();
		close();
		if (r.kind === 'action') {
			await runAction(r.id ?? '');
			return;
		}
		const href = link(r.href);
		// The same setting again on the page that shows it: no navigation for the page to follow
		if (r.kind === 'setting' && location.pathname + location.search + location.hash === href) {
			window.dispatchEvent(new CustomEvent(REVEAL_EVENT, { detail: r.id }));
			return;
		}
		if (r.external) {
			window.open(href, '_blank', 'noopener');
			return;
		}
		// eslint-disable-next-line svelte/no-navigation-without-resolve -- link() adds the base
		await goto(href);
	}

	function onkeydown(e: KeyboardEvent) {
		switch (e.key) {
			case 'ArrowDown':
				e.preventDefault();
				inList = true;
				setActive(Math.min(results.length - 1, current + 1));
				break;
			case 'ArrowUp':
				e.preventDefault();
				inList = true;
				setActive(Math.max(0, current - 1));
				break;
			case 'Home':
			case 'End':
				if (!inList || !results.length || e.shiftKey) break;
				e.preventDefault();
				setActive(e.key === 'Home' ? 0 : results.length - 1);
				break;
			case 'Enter':
				e.preventDefault();
				void go(current);
				break;
			case 'Escape':
				e.preventDefault();
				close();
				break;
		}
	}

	$effect(() => {
		const el = dialog;
		const back = overlay;
		if (!open || !el || !back) return;
		return untrack(() => {
			query = '';
			active = 0;
			recent = storeKey ? readRecent(store(), storeKey) : [];
			const closed = openLayer({
				kind: 'dialog',
				element: el,
				dismiss: close,
				replace: close,
				blocking: () => false
			});
			const down = (e: PointerEvent) => {
				if (e.target === back) close();
			};
			back.addEventListener('pointerdown', down);
			const tab = (e: KeyboardEvent) => trapTab(el, e);
			el.addEventListener('keydown', tab);
			inList = false;
			input?.focus();
			return () => {
				back.removeEventListener('pointerdown', down);
				el.removeEventListener('keydown', tab);
				closed();
			};
		});
	});
</script>

{#if open}
	<div class="search-overlay" bind:this={overlay} {@attach portal}>
		<div
			bind:this={dialog}
			class="search-dialog"
			role="dialog"
			aria-modal="true"
			aria-label={t('search.title')}
			tabindex="-1"
		>
			<div class="search-field">
				<Icon name="search" />
				<input
					bind:this={input}
					bind:value={query}
					type="text"
					role="combobox"
					aria-expanded="true"
					aria-controls={`${uid}-results`}
					aria-autocomplete="list"
					aria-activedescendant={current >= 0 ? optionId(current) : undefined}
					aria-label={t('search.title')}
					placeholder={tf('search.placeholder', t('search.title'))}
					autocomplete="off"
					spellcheck="false"
					oninput={() => {
						active = 0;
						inList = false;
					}}
					{onkeydown}
				/>
				<kbd class="search-esc" aria-hidden="true">{ESC_KEY}</kbd>
				<button type="button" class="search-cancel" onclick={close}>{t('common.cancel')}</button>
			</div>
			<div class="search-results" id={`${uid}-results`} role="listbox" aria-label={t('search.results')}>
				{#each groups as g (g.kind)}
					<div role="group" aria-labelledby={`${uid}-g-${g.kind}`}>
						<div class="search-group" id={`${uid}-g-${g.kind}`} role="presentation">
							<span>{t(GROUP_KEY[g.kind])}</span>
							<span class="search-group-count">{groupCount(g.kind, g.items.length)}</span>
						</div>
						{#each g.items as { r, index } (index)}
							<!-- Options are chosen with the keyboard in the field; the mouse picks them here -->
							<!-- svelte-ignore a11y_click_events_have_key_events -->
							<div
								id={optionId(index)}
								class="search-result"
								role="option"
								aria-selected={index === current}
								tabindex="-1"
								onmousemove={() => (active = index)}
								onclick={() => go(index)}
							>
								<Icon name={r.icon ?? ICON[r.kind]} />
								<span class="search-result-main">
									<span class="search-result-title">{r.title}</span>
									{#if r.sub}<span class="search-result-sub">{r.sub}</span>{/if}
								</span>
							</div>
						{/each}
					</div>
				{/each}
			</div>
			<div class="search-foot">
				<p class="search-status" role="status">{status}</p>
				{#if !typed && recent.length}
					<button type="button" class="search-clear" onclick={clearRecent}>{t('search.clear_recent')}</button>
				{/if}
			</div>
			<p class="search-keys">{t('search.keys')}</p>
		</div>
	</div>
{/if}

<style>
	.search-overlay {
		position: fixed;
		inset: 0;
		z-index: var(--layer-search);
		display: flex;
		align-items: flex-start;
		justify-content: center;
		padding: 72px var(--space-4) var(--space-4);
		background: var(--np-scrim);
	}
	.search-dialog {
		display: flex;
		flex-direction: column;
		width: min(560px, 100%);
		max-height: calc(100dvh - 120px);
		overflow: hidden;
		border: 1px solid var(--np-line-strong);
		border-radius: 14px;
		background: var(--np-raised);
		box-shadow: var(--np-shadow);
		color: var(--text);
		text-align: start;
	}
	.search-dialog:focus {
		outline: none;
	}
	.search-field {
		position: relative;
		display: flex;
		align-items: center;
		gap: var(--space-2);
		padding: 12px 16px;
		border-bottom: 1px solid var(--np-line);
	}
	.search-field > :global(.material-icons) {
		position: absolute;
		top: 50%;
		inset-inline-start: 16px;
		color: var(--np-ink-2);
		font-size: 20px;
		transform: translateY(-50%);
		pointer-events: none;
	}
	.search-field input {
		flex: 1;
		box-sizing: border-box;
		width: 100%;
		min-width: 0;
		min-height: 36px;
		padding-block: 0;
		padding-inline: 30px 0;
		border: 0;
		background: transparent;
		color: var(--text);
		font: inherit;
		font-size: 15px;
	}
	.search-field input::placeholder {
		color: var(--text-muted);
		opacity: 1;
	}
	.search-field input:focus {
		outline: none;
	}
	.search-esc {
		display: inline-flex;
		flex: none;
		align-items: center;
		justify-content: center;
		min-width: 24px;
		height: 22px;
		padding: 0 6px;
		border: 1px solid var(--np-line-strong);
		border-bottom-width: 2px;
		border-radius: 5px;
		background: var(--np-bg);
		color: var(--np-ink-2);
		font-family: var(--np-font-text);
		font-size: 11px;
		font-weight: 500;
		line-height: 1;
	}
	/* Only where there is no Escape key to press */
	.search-cancel {
		display: none;
		flex: none;
		min-height: 44px;
		padding: 0 var(--space-2);
		border: 0;
		border-radius: var(--radius);
		background: transparent;
		color: var(--accent);
		font: inherit;
		font-weight: var(--control-weight);
		cursor: pointer;
	}
	.search-cancel:hover {
		background: var(--hover);
	}
	@media (max-width: 767px), (pointer: coarse) {
		.search-esc {
			display: none;
		}
		.search-cancel {
			display: inline-flex;
			align-items: center;
		}
	}
	.search-results {
		flex: 1;
		min-height: 0;
		padding: 8px 8px 12px;
		overflow-y: auto;
	}
	.search-results:empty {
		display: none;
	}
	.search-group {
		display: flex;
		align-items: baseline;
		gap: var(--space-2);
		padding: 10px 10px 4px;
		color: var(--text-muted);
		font-size: 12px;
		font-weight: 600;
	}
	.search-group-count {
		font-weight: 400;
		font-variant-numeric: tabular-nums;
	}
	.search-result {
		display: flex;
		align-items: center;
		gap: 10px;
		min-height: 40px;
		padding: 6px 10px;
		border-radius: 8px;
		cursor: pointer;
	}
	.search-result > :global(.material-icons) {
		color: var(--text-muted);
		font-size: 18px;
	}
	.search-result[aria-selected='true'] {
		background: var(--np-fill);
	}
	.search-result-main {
		display: flex;
		flex: 1;
		align-items: baseline;
		justify-content: space-between;
		gap: 12px;
		min-width: 0;
	}
	.search-result-title {
		overflow: hidden;
		font-size: 14px;
		font-weight: 500;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.search-result-sub {
		flex: none;
		color: var(--text-muted);
		font-size: 12px;
		white-space: nowrap;
	}
	@media (max-width: 520px) {
		.search-result-main {
			flex-direction: column;
			gap: 2px;
		}
		.search-result-title,
		.search-result-sub {
			white-space: normal;
			overflow-wrap: anywhere;
		}
	}
	.search-status,
	.search-keys {
		margin: 0;
		padding: var(--space-2) var(--space-3);
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.search-foot {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-2);
		border-top: 1px solid var(--rule);
	}
	.search-clear {
		flex: none;
		margin-inline-end: var(--space-2);
		padding: var(--space-1) var(--space-2);
		border: 0;
		border-radius: var(--radius);
		background: transparent;
		color: var(--accent);
		font: inherit;
		font-size: var(--text-sm);
		cursor: pointer;
	}
	.search-clear:hover {
		background: var(--hover);
	}
	.search-clear:focus-visible {
		outline: 2px solid var(--focus);
		outline-offset: 1px;
	}
	.search-keys {
		padding-top: 0;
	}
	@media (pointer: coarse) {
		.search-keys {
			display: none;
		}
	}
	@media (forced-colors: active) {
		.search-result[aria-selected='true'] {
			outline: 2px solid Highlight;
			outline-offset: -2px;
		}
	}
</style>
