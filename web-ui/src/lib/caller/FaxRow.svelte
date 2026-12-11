<!--
  A fax in a list: the other side, one line (where a live fax stands, or
  its pages), the time. An unread fax is bold with a dot; otherwise an
  arrow says received or sent. `thumb` puts the first page at the start
  instead (concept "Pages first").
-->
<script lang="ts">
	import type { Fax } from '#lib/api/fax.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { boxName, callerFax, isLive, nameOf, share, stateText } from './fax.svelte.ts';
	import { exampleSource } from './fax-source.ts';
	import Glyph from './Glyph.svelte';
	import PagePicture from './PagePicture.svelte';
	import Row from './Row.svelte';
	import { whenText } from './when.ts';

	interface Props {
		fax: Fax;
		selected?: boolean;
		expanded?: boolean;
		thumb?: boolean;
		/** Name the box in the line: the list shows several */
		showBox?: boolean;
		onclick: () => void;
	}

	let { fax: f, selected = false, expanded, thumb = false, showBox = false, onclick }: Props = $props();

	const p = $derived(callerFax.progress[f.id]);
	const unread = $derived(f.direction === 'in' && f.status === 'received' && !f.read_at);
	const live = $derived(isLive(f, p));
	const failed = $derived(p ? p.phase === 'failed' : f.status === 'failed');
	const line = $derived.by(() => {
		const state = stateText(f, p);
		if (state && (live || failed || f.status === 'cancelled')) return state;
		const parts = [f.subject || tn('caller.fax.pages_one', 'caller.fax.pages_other', f.pages)];
		if (state) parts.push(state);
		const box = showBox ? callerFax.boxes.find((b) => b.id === f.box_id) : undefined;
		if (box && boxName(box) === box.name) parts.push(box.name);
		return parts.join(', ');
	});
	const meter = $derived(share(f, p));
</script>

<div class={['np-fax-row', thumb && 'thumb', failed && 'failed']}>
	<Row
		title={nameOf(f)}
		strong={unread}
		{selected}
		{expanded}
		label={`${nameOf(f)}, ${t(f.direction === 'in' ? 'caller.fax.received' : 'caller.fax.sent')}, ${line}, ${whenText(f.created_at)}`}
		{onclick}
	>
		{#snippet start()}
			{#if thumb && f.pages > 0}
				<span class="thumb-pic">
					<PagePicture id={exampleSource(f.id)} page={1} alt="" sizes="44px" />
					{#if unread}<span class="dot on-thumb"></span>{/if}
				</span>
			{:else if unread}
				<span class="dot"></span>
			{:else}
				<Glyph name={f.direction === 'in' ? 'incoming' : 'outgoing'} size={20} />
			{/if}
		{/snippet}
		{#snippet sub()}
			<span class="line">{line}</span>
			{#if meter !== null}<span class="meter" aria-hidden="true"
					><span style:inline-size={`${Math.round(meter * 100)}%`}></span></span
				>{/if}
		{/snippet}
		{#snippet end()}{whenText(f.created_at)}{/snippet}
	</Row>
</div>

<style>
	.np-fax-row :global(.np-row .copy > span) {
		display: grid;
		gap: 6px;
	}
	.thumb {
		--np-avatar-row: 44px;
	}
	.thumb :global(.np-row) {
		padding-block: var(--np-space-3);
	}
	.thumb-pic {
		position: relative;
		display: block;
		width: 44px;
	}
	.dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: var(--np-ink);
	}
	.dot.on-thumb {
		position: absolute;
		inset-block-start: -3px;
		inset-inline-end: -3px;
		width: 10px;
		height: 10px;
		box-shadow: 0 0 0 2px var(--np-bg);
	}
	.line {
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.failed .line {
		color: var(--np-ink);
	}
	.meter {
		display: block;
		block-size: 2px;
		background: var(--np-line);
	}
	.meter > span {
		display: block;
		block-size: 100%;
		background: var(--np-ink);
		transition: inline-size 400ms var(--np-ease-out);
	}
</style>
