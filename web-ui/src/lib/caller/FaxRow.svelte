<!--
  A fax in the list: the other side, one line (where a live fax stands,
  or its subject or pages), the time. An unread fax is bold with a dot;
  otherwise an arrow says received or sent. A live fax has a thin meter
  under its line while its pages go.
-->
<script lang="ts">
	import type { Fax } from '#lib/api/fax.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { boxName, callerFax, isFailed, isLive, isUnread, nameOf, share, stateText } from './fax.svelte.ts';
	import Glyph from './Glyph.svelte';
	import Row from './Row.svelte';
	import { whenText } from './when.ts';

	interface Props {
		fax: Fax;
		selected?: boolean;
		/** Name the box in the line: the list shows several */
		showBox?: boolean;
		onclick: () => void;
	}

	let { fax: f, selected = false, showBox = false, onclick }: Props = $props();

	const p = $derived(callerFax.progress[f.id]);
	const unread = $derived(isUnread(f));
	const failed = $derived(isFailed(f, p));
	const line = $derived.by(() => {
		const state = stateText(f, p);
		if (state && (isLive(f, p) || failed || f.status === 'cancelled')) return state;
		const parts = [f.subject || tn('caller.fax.pages_one', 'caller.fax.pages_other', f.pages)];
		if (state) parts.push(state);
		const box = showBox ? callerFax.boxes.find((b) => b.id === f.box_id) : undefined;
		if (box && boxName(box) === box.name) parts.push(box.name);
		return parts.join(', ');
	});
	const meter = $derived(share(f, p));
</script>

<div class={['np-fax-row', failed && 'failed']}>
	<Row
		title={nameOf(f)}
		strong={unread}
		{selected}
		label={`${nameOf(f)}, ${t(f.direction === 'in' ? 'caller.fax.received' : 'caller.fax.sent')}${unread ? `, ${t('caller.fax.unread')}` : ''}, ${line}, ${whenText(f.created_at)}`}
		{onclick}
	>
		{#snippet start()}
			{#if unread}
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
	.dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: var(--np-ink);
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
	@media (prefers-reduced-motion: reduce) {
		.meter > span {
			transition: none;
		}
	}
</style>
