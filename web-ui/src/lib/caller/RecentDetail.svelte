<!--
  One recent call: who, the number, Call back, the facts (what kind of
  call, when, how long), and the recording when there is one and the
  person may hear it. On the phone it replaces the list (Back); on the
  desktop it fills the side column (Close).
-->
<script lang="ts">
	import { listRecordings, audioHref, type Recording } from '#lib/api/recordings.ts';
	import { formatClock, formatPhone } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import { KIND_LABEL, type HistoryRow } from '#lib/webcaller/history.ts';
	import Btn from './Btn.svelte';
	import DetailHead from './DetailHead.svelte';
	import Facts from './Facts.svelte';
	import PlayBar from './PlayBar.svelte';
	import { ui, upCalls } from './ui.svelte.ts';
	import { whenText } from './when.ts';

	interface Props {
		row: HistoryRow;
		side: boolean;
	}

	let { row, side }: Props = $props();

	const busy = $derived(
		upCalls(caller.phone?.snapshot ?? null).length > 0 || caller.phone?.snapshot.registration !== 'registered'
	);
	const title = $derived(
		row.name || (row.number ? formatPhone(row.number) : t('webcaller.history.hidden_number'))
	);

	let recordings = $state.raw<Recording[]>([]);
	$effect(() => {
		const id = row.id;
		recordings = [];
		listRecordings({ call_id: id, limit: 5, offset: 0 })
			.then((p) => id === row.id && (recordings = p.items.filter((r) => r.state === 'ready')))
			.catch(() => undefined);
	});

	const callKind = $derived(
		row.line && row.kind !== 'outgoing'
			? t(row.kind === 'incoming' ? 'caller.recent.line_incoming_on' : 'caller.recent.line_missed_on', {
					line: row.line
				})
			: t(KIND_LABEL[row.kind].key)
	);

	const facts = $derived([
		{
			label: t('caller.recent.fact_call'),
			value: callKind + (row.elsewhere ? `, ${t('webcaller.history.elsewhere')}` : '')
		},
		{ label: t('caller.recent.fact_when'), value: whenText(row.at) },
		...(row.talk_seconds > 0
			? [{ label: t('caller.recent.fact_length'), value: formatClock(row.talk_seconds, { pad: true }) }]
			: [])
	]);
</script>

<section class="np-detail">
	<DetailHead {title} back={t('caller.recent.back')} {side} onclose={() => (ui.selected = null)}>
		{#snippet sub()}{row.name && row.number ? formatPhone(row.number) : ''}{/snippet}
	</DetailHead>
	{#if row.callback}
		<div class="actions">
			<Btn
				variant={side ? 'default' : 'lime'}
				glyph="call"
				disabled={busy}
				onclick={() => void ui.dial(row.callback)}>{t('webcaller.history.call_back')}</Btn
			>
		</div>
	{/if}
	<Facts items={facts} />
	{#each recordings.slice(0, 1) as r (r.id)}
		<h3 class="group">{t('caller.recent.recording')}</h3>
		<PlayBar src={audioHref(r.id)} length={Math.round(r.duration_ms / 1000)} />
	{/each}
</section>

<style>
	.np-detail {
		padding: 0 var(--np-space-5) var(--np-space-5);
	}
	.actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--np-space-2);
		margin: var(--np-space-5) 0;
	}
	.group {
		margin: 0;
		padding: var(--np-space-4) var(--np-space-1) var(--np-space-2);
		color: var(--np-ink-2);
		font-size: var(--np-size-1);
		font-weight: 500;
		line-height: var(--np-line-1);
	}
</style>
