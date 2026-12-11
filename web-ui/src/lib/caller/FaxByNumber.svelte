<!--
  Concept B, "By number": faxes grouped by the other side's number like a
  conversation, received and sent in one timeline with small page
  pictures, and the sender as the line at the bottom of that timeline
  (drop a file anywhere on it). A page picture opens the fax with its
  pages. On a phone, or beside a call, the timeline takes the list's
  place with Back.
-->
<script lang="ts">
	import type { Fax } from '#lib/api/fax.ts';
	import { formatPhone } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import Btn from './Btn.svelte';
	import Chips from './Chips.svelte';
	import FaxComposer from './FaxComposer.svelte';
	import FaxDetail from './FaxDetail.svelte';
	import {
		boxName,
		boxNameOf,
		callerFax,
		isLive,
		nameOf,
		numberKey,
		share,
		stateText
	} from './fax.svelte.ts';
	import { exampleSource } from './fax-source.ts';
	import Glyph from './Glyph.svelte';
	import PagePicture from './PagePicture.svelte';
	import Row from './Row.svelte';
	import SearchField from './SearchField.svelte';
	import { ringingCalls, ui, upCalls } from './ui.svelte.ts';
	import { viewport } from './viewport.svelte.ts';
	import { whenText } from './when.ts';

	interface Thread {
		key: string;
		number: string;
		name: string;
		faxes: Fax[];
		unread: number;
	}

	// Another concept may have left a fax open
	callerFax.openId = null;
	const snap = $derived(caller.phone?.snapshot ?? null);
	const roomy = $derived(viewport.layout === 'wide' && !upCalls(snap).length && !ringingCalls(snap).length);
	const busy = $derived(snap?.registration !== 'registered' || upCalls(snap).length > 0);

	const threads = $derived.by(() => {
		const map: Record<string, Thread> = {};
		const list: Thread[] = [];
		for (const f of callerFax.shown) {
			const key = f.remote_number ? numberKey(f.remote_number) : `none-${f.id}`;
			let th = map[key];
			if (!th) {
				th = { key, number: f.remote_number, name: nameOf(f), faxes: [], unread: 0 };
				map[key] = th;
				list.push(th);
			}
			if (!th.name || th.name === formatPhone(th.number)) th.name = nameOf(f);
			th.faxes.push(f);
			if (f.direction === 'in' && f.status === 'received' && !f.read_at) th.unread++;
		}
		return list;
	});

	let chosen = $state<string | null>(null);
	/** A new fax to a number with no thread yet */
	let fresh = $state(false);
	const thread = $derived(threads.find((th) => th.key === chosen) ?? null);
	const opened = $derived(callerFax.opened);

	// Side by side, the newest conversation is open from the start
	$effect(() => {
		if (roomy && !chosen && !fresh && threads[0]) chosen = threads[0].key;
	});

	// A sender opened from elsewhere (a contact, Answer by fax) goes to its number's timeline
	$effect(() => {
		const d = callerFax.draft;
		if (!d) return;
		const key = numberKey(d.number);
		if (d.number && threads.some((th) => th.key === key)) {
			chosen = key;
			fresh = false;
		} else {
			fresh = true;
			chosen = null;
		}
		callerFax.openId = null;
	});

	function choose(th: Thread) {
		chosen = th.key;
		fresh = false;
		callerFax.draft = null;
		callerFax.open(null);
		// Looking at a conversation reads what came in
		for (const f of th.faxes)
			if (f.direction === 'in' && !f.read_at && f.status === 'received') callerFax.open(f);
		callerFax.openId = null;
	}

	function lineOf(th: Thread): string {
		const f = th.faxes[0];
		if (!f) return '';
		const p = callerFax.progress[f.id];
		if (isLive(f, p) || f.status === 'failed') return stateText(f, p);
		const what = f.subject || tn('caller.fax.pages_one', 'caller.fax.pages_other', f.pages);
		return t(f.direction === 'in' ? 'caller.fax.line_in' : 'caller.fax.line_out', { what });
	}

	let timeline = $state<HTMLElement | null>(null);
	// The newest fax at the bottom is in view
	$effect(() => {
		void thread?.faxes.length;
		void chosen;
		queueMicrotask(() => timeline?.scrollTo({ top: timeline.scrollHeight }));
	});
</script>

{#snippet entry(f: Fax)}
	{@const p = callerFax.progress[f.id]}
	{@const live = isLive(f, p)}
	{@const failed = p ? p.phase === 'failed' : f.status === 'failed'}
	{@const meter = share(f, p)}
	{@const unread = f.direction === 'in' && f.status === 'received' && !f.read_at}
	<li class={['entry', f.direction === 'out' ? 'out' : 'in']}>
		<button
			type="button"
			class="pics"
			aria-label={t('caller.fax.open_pages', { when: whenText(f.created_at) })}
			onclick={() => callerFax.open(f)}
		>
			{#each Array.from({ length: Math.min(f.pages, 3) }, (_, i) => i + 1) as n (n)}
				<span class="pic"><PagePicture id={exampleSource(f.id)} page={n} alt="" sizes="72px" /></span>
			{/each}
			{#if f.pages > 3}<span class="more">+{f.pages - 3}</span>{/if}
		</button>
		<p class={['meta', unread && 'unread']}>
			{#if live || failed}{stateText(f, p)}{:else}{[
					whenText(f.created_at),
					f.subject,
					tn('caller.fax.pages_one', 'caller.fax.pages_other', f.pages),
					callerFax.boxes.length > 1 && boxNameOf(f) === f.box_name ? f.box_name : ''
				]
					.filter(Boolean)
					.join(', ')}{/if}
		</p>
		{#if meter !== null}<span class="meter" aria-hidden="true"
				><span style:inline-size={`${Math.round(meter * 100)}%`}></span></span
			>{/if}
		{#if live && f.direction === 'out'}
			<Btn variant="text" onclick={() => void callerFax.cancel(f)}>{t('caller.fax.cancel')}</Btn>
		{:else if failed && f.direction === 'out'}
			<Btn variant="text" glyph="redial" onclick={() => void callerFax.retry(f)}
				>{t('caller.fax.send_again')}</Btn
			>
		{/if}
	</li>
{/snippet}

<div class={['np-fax-b', roomy && 'roomy']}>
	{#if roomy || (!thread && !fresh)}
		<section class="threads" aria-label={t('caller.fax.conversations')}>
			<div class="head">
				<div class="line">
					<SearchField
						bind:value={callerFax.query}
						label={t('caller.fax.search')}
						placeholder={t('caller.fax.search_placeholder')}
					/>
					<Btn variant="primary" glyph="fax" onclick={() => callerFax.compose()}>{t('caller.fax.new')}</Btn>
				</div>
				{#if callerFax.boxes.length > 1}
					<Chips
						label={t('caller.fax.boxes')}
						options={[
							{ value: '', label: t('caller.fax.all_boxes') },
							...callerFax.boxes.map((b) => ({ value: b.id, label: boxName(b) }))
						]}
						value={callerFax.box}
						onchange={(v) => (callerFax.box = v)}
					/>
				{/if}
			</div>
			<div class="rows">
				{#each threads as th (th.key)}
					<Row
						title={th.name}
						detail={lineOf(th)}
						strong={th.unread > 0}
						selected={roomy && chosen === th.key && !fresh}
						onclick={() => choose(th)}
					>
						{#snippet start()}
							{#if th.unread}<span
									class="count"
									role="img"
									aria-label={t('caller.fax.unread_count', { count: th.unread })}>{th.unread}</span
								>{:else}<Glyph name="fax" size={20} />{/if}
						{/snippet}
						{#snippet end()}{th.faxes[0] ? whenText(th.faxes[0].created_at) : ''}{/snippet}
					</Row>
				{:else}
					<p class="quiet">{t(callerFax.query ? 'caller.fax.none_found' : 'caller.fax.none')}</p>
				{/each}
			</div>
		</section>
	{/if}

	{#if opened}
		<div class="pane reader">
			{#key opened.id}
				<FaxDetail fax={opened} side={false}>
					{#each Array.from({ length: opened.pages }, (_, i) => i + 1) as n (n)}
						<PagePicture
							id={exampleSource(opened.id)}
							page={n}
							eager={n === 1}
							alt={t('caller.fax.page_of', { page: n, pages: opened.pages })}
							sizes={roomy ? 'min(720px, 50vw)' : '100vw'}
						/>
					{/each}
				</FaxDetail>
			{/key}
		</div>
	{:else if thread}
		<section class="pane conversation" aria-label={t('caller.fax.timeline', { name: thread.name })}>
			<header class="top">
				{#if !roomy}
					<button
						type="button"
						class="icon"
						aria-label={t('caller.fax.back')}
						onclick={() => {
							chosen = null;
							callerFax.draft = null;
						}}><Glyph name="back" /></button
					>
				{/if}
				<div class="who">
					<h2>{thread.name}</h2>
					{#if thread.number && thread.name !== formatPhone(thread.number)}<p>
							{formatPhone(thread.number)}
						</p>{/if}
				</div>
				{#if thread.number}
					<Btn
						glyph="call"
						disabled={busy}
						label={t('caller.fax.call')}
						onclick={() => void ui.dial(thread.number)}
						>{#if roomy}{t('caller.fax.call')}{/if}</Btn
					>
				{/if}
			</header>
			<ol class="timeline" bind:this={timeline}>
				{#each [...thread.faxes].reverse() as f (f.id)}{@render entry(f)}{/each}
			</ol>
			{#key thread.key}
				<FaxComposer
					number={thread.number}
					name={thread.name}
					boxId={thread.faxes[0]?.box_id ?? ''}
					disabled={!thread.number}
				/>
			{/key}
		</section>
	{:else if fresh}
		<section class="pane conversation" aria-label={t('caller.fax.new')}>
			<header class="top">
				<button
					type="button"
					class="icon"
					aria-label={t('caller.fax.back')}
					onclick={() => {
						fresh = false;
						callerFax.draft = null;
					}}><Glyph name={roomy ? 'close' : 'back'} /></button
				>
				<div class="who"><h2>{t('caller.fax.new')}</h2></div>
			</header>
			<div class="timeline"></div>
			{#key callerFax.draft}
				<FaxComposer
					number={callerFax.draft?.number ?? ''}
					name={callerFax.draft?.name ?? ''}
					boxId={callerFax.draft?.boxId ?? ''}
					askTo
				/>
			{/key}
		</section>
	{/if}
</div>

<style>
	.np-fax-b {
		height: 100%;
	}
	.np-fax-b.roomy {
		display: grid;
		grid-template-columns: minmax(320px, 400px) minmax(0, 1fr);
	}
	.threads {
		padding: 0 var(--np-space-4) var(--np-space-5);
	}
	.roomy .threads {
		min-height: 0;
		overflow: auto;
		scrollbar-width: thin;
	}
	.head {
		padding-block: var(--np-space-4) var(--np-space-2);
	}
	.line {
		display: flex;
		align-items: center;
		gap: var(--np-space-2);
	}
	.rows {
		border-top: 1px solid var(--np-line);
	}
	.count {
		display: inline-grid;
		place-items: center;
		min-width: 22px;
		height: 22px;
		padding: 0 6px;
		border-radius: var(--np-radius-round);
		background: var(--np-ink);
		color: var(--np-inverse);
		font-size: var(--np-size-1);
		font-weight: 600;
	}
	.pane {
		min-height: 0;
	}
	.roomy .pane {
		border-inline-start: 1px solid var(--np-line);
	}
	.reader {
		overflow: auto;
		scrollbar-width: thin;
	}
	.conversation {
		display: grid;
		grid-template-rows: auto minmax(0, 1fr) auto;
		height: 100%;
	}
	.top {
		display: flex;
		align-items: center;
		gap: var(--np-space-3);
		min-height: 72px;
		padding: var(--np-space-2) var(--np-space-4) var(--np-space-2) var(--np-space-5);
		border-bottom: 1px solid var(--np-line);
	}
	.top .icon {
		margin-inline-start: calc(var(--np-space-3) * -1);
	}
	.who {
		flex: 1;
		min-width: 0;
	}
	.who h2 {
		margin: 0;
		overflow: hidden;
		font: 500 var(--np-size-4) / var(--np-line-4) var(--np-font-display);
		letter-spacing: -0.015em;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.who p {
		margin: 0;
		color: var(--np-ink-2);
	}
	.icon {
		display: inline-grid;
		flex: none;
		place-items: center;
		width: var(--np-touch);
		height: var(--np-touch);
		padding: 0;
		border: 0;
		border-radius: var(--np-radius-m);
		background: none;
		color: var(--np-ink);
		cursor: pointer;
	}
	.timeline {
		display: flex;
		flex-direction: column;
		gap: var(--np-space-6);
		margin: 0;
		padding: var(--np-space-5);
		overflow: auto;
		list-style: none;
		scrollbar-width: thin;
	}
	.entry {
		display: grid;
		justify-items: start;
		gap: var(--np-space-2);
		max-width: min(100%, 420px);
	}
	.entry.out {
		align-self: flex-end;
		justify-items: end;
		text-align: end;
	}
	.pics {
		display: flex;
		align-items: flex-end;
		gap: var(--np-space-2);
		padding: 0;
		border: 0;
		background: none;
		cursor: zoom-in;
	}
	.pic {
		display: block;
		width: 72px;
	}
	.more {
		color: var(--np-ink-2);
		font-size: var(--np-size-1);
		font-variant-numeric: tabular-nums;
	}
	.pics:focus-visible,
	.icon:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	.meta {
		margin: 0;
		color: var(--np-ink-2);
	}
	.meta.unread {
		color: var(--np-ink);
		font-weight: 600;
	}
	.meter {
		display: block;
		inline-size: 232px;
		block-size: 2px;
		background: var(--np-line);
	}
	.meter > span {
		display: block;
		block-size: 100%;
		background: var(--np-ink);
		transition: inline-size 400ms var(--np-ease-out);
	}
	.entry :global(.np-btn) {
		margin-inline: calc(var(--np-space-3) * -1);
	}
	.quiet {
		margin: 0;
		padding: var(--np-space-4) 0;
		color: var(--np-ink-2);
	}
	@media (hover: hover) {
		.icon:hover {
			background: var(--np-hover);
		}
	}
</style>
