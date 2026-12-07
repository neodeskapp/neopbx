<!--
  The call screen: the person (initials in a 72 px circle, the name large,
  one line on how the call came), the timer with the quality bars, then
  the controls as round keys in a grid of four, two quiet rows (noise
  suppression, move this call), and Hang up at the bottom, the widest
  thing on the screen. On hold the time says "On hold 00:42" and Resume is
  the lime action. With a second call (`parked`) the waiting one sits at
  the top with Swap and Join; a call that rings during this one
  (`waiting`) gets its card at the top. While reconnecting the controls
  are dimmed and Hang up still works. Everything comes in through props
  (types.ts); the component keeps no call state.
-->
<script lang="ts">
	import type { LookupContact } from '#lib/api/lookup.ts';
	import { formatClock, formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Avatar from './Avatar.svelte';
	import Btn from './Btn.svelte';
	import Control from './Control.svelte';
	import Glyph from './Glyph.svelte';
	import Hangup from './Hangup.svelte';
	import LineRow from './LineRow.svelte';
	import Pill from './Pill.svelte';
	import QualityBars from './QualityBars.svelte';
	import ContactPanel from '#lib/webcaller/ContactPanel.svelte';
	import { hasDetails } from '#lib/webcaller/contact.ts';
	import type { CallFeatures, CallView, ParkedView, RingingView } from './types.ts';

	interface Props {
		call: CallView;
		features: CallFeatures;
		parked?: ParkedView | null;
		/** The second call is the target of a transfer that asked first */
		transferring?: boolean;
		waiting?: RingingView | null;
		/** The desktop's column: smaller person, popovers to its side */
		column?: boolean;
		/** Where you are: "phone" or "computer", for Move back */
		here?: 'phone' | 'computer';
		/** What a lookup provider knows about the other side, such as a NeoDesk contact with their computers (docs/lookup.md) */
		contact?: LookupContact | null;
		/** A move of this call is ringing right now */
		moveBusy?: boolean;
		/** Status of a move of this call (ringing on the target, or why it failed) */
		moveNote?: { message: string; error?: boolean } | null;
		on: {
			mute: () => void;
			hold: () => void;
			keypad: (anchor: HTMLElement) => void;
			audio: (anchor: HTMLElement) => void;
			transfer: (anchor: HTMLElement) => void;
			add: (anchor: HTMLElement) => void;
			record: () => void;
			hangup: () => void;
			swap: () => void;
			join: () => void;
			completeTransfer: () => void;
			answerWaiting: () => void;
			declineWaiting: () => void;
			noise: () => void;
			move: (anchor: HTMLElement) => void;
			moveBack: () => void;
			mini: () => void;
		};
	}

	let {
		call,
		features,
		parked = null,
		transferring = false,
		waiting = null,
		column = false,
		here = 'computer',
		contact = null,
		moveBusy = false,
		moveNote = null,
		on
	}: Props = $props();

	const compact = $derived(!!parked || !!waiting || (column && call.held));
	const reconnecting = $derived(call.reconnectingSeconds !== null);
	const off = $derived(reconnecting || !call.talking);
	const clock = (s: number) => formatClock(s, { pad: true });
	const tip = (id: string, key: string) => (features.tips ? { id: `np-tip-${call.id}-${id}`, key } : null);

	function anchor(e: MouseEvent): HTMLElement {
		return e.currentTarget as HTMLElement;
	}
</script>

<section
	class={['np-call', compact && 'compact', column && 'column']}
	aria-label={t('caller.call.label', { name: call.name })}
>
	{#if waiting}
		<div class="waiting" role="group" aria-label={t('caller.call.second_call')}>
			<div class="waiting-who">
				<strong>{waiting.name}</strong><span>{waiting.line}{waiting.detail ? `, ${waiting.detail}` : ''}</span
				>
			</div>
			<div class="waiting-actions">
				<Pill tone="red" glyph="end" label={t('webcaller.incoming.decline')} onclick={on.declineWaiting} />
				<Pill tone="lime" glyph="call" label={t('caller.call.hold_and_answer')} onclick={on.answerWaiting} />
			</div>
		</div>
	{/if}

	{#if parked}
		<button type="button" class="parked" onclick={on.swap}>
			<Avatar name={parked.name} size="s" />
			<span class="parked-copy"
				><strong>{parked.name}</strong><span
					>{t('caller.call.on_hold', { time: clock(parked.heldSeconds) })}</span
				></span
			>
			<span class="parked-state"
				><Glyph name="pause" /><span class="sr-only">{t('caller.call.swap')}</span></span
			>
		</button>
		<div class="pair-bar">
			<button type="button" class="pair" onclick={on.swap}
				><Glyph name="swap" size={20} /><span>{t('caller.call.swap')}</span></button
			>
			{#if features.join}
				<button type="button" class="pair" onclick={on.join}
					><Glyph name="merge" size={20} /><span>{t('caller.call.join')}</span></button
				>
			{/if}
			{#if transferring}
				<button type="button" class="pair" onclick={on.completeTransfer}
					><Glyph name="transfer" size={20} /><span>{t('caller.call.transfer')}</span></button
				>
			{/if}
		</div>
	{/if}

	<div class={['party', call.held && 'held']}>
		{#if !compact}<span class="avatar"><Avatar name={call.name} size="l" /></span>{/if}
		<h2 class="name">{call.name}</h2>
		{#if call.meta}<p class="meta">{call.meta}</p>{/if}
		{#if reconnecting}
			<p class="time quiet">
				{t('caller.call.reconnecting', { seconds: formatNumber(call.reconnectingSeconds) })}
			</p>
		{:else if call.held}
			<p class="time">{t('caller.call.on_hold', { time: clock(call.heldSeconds ?? 0) })}</p>
		{:else if call.seconds !== null}
			<p class="time">
				<span role="timer" aria-label={t('caller.call.duration')}>{clock(call.seconds)}</span>
				<QualityBars level={call.quality} />
			</p>
		{:else}
			<p class="time quiet">{call.stateWord}</p>
		{/if}
		{#if call.weakText && !reconnecting && !call.held}<p class="weak">{call.weakText}</p>{/if}
	</div>

	{#if call.held && !reconnecting && !call.movedTo}
		<button type="button" class="resume" onclick={on.hold}
			><Glyph name="play" /><span>{t('caller.call.resume')}</span></button
		>
	{/if}

	{#if call.movedTo}
		<div class="moved">
			<p class="moved-line">
				<Glyph name="move" /><span>{t('caller.move.now_on', { device: call.movedTo })}</span>
			</p>
			<Btn onclick={on.moveBack}
				>{here === 'phone' ? t('caller.move.back_phone') : t('caller.move.back_computer')}</Btn
			>
		</div>
	{:else}
		<div class="controls" role="group" aria-label={t('caller.call.controls')}>
			<Control
				label={t('caller.call.mute')}
				glyph={call.muted ? 'mic_off' : 'mic'}
				pressed={call.muted}
				disabled={off}
				tip={tip('mute', 'M')}
				onclick={on.mute}
			/>
			<Control
				label={t('caller.call.hold')}
				glyph="pause"
				pressed={call.held}
				disabled={reconnecting || (!call.talking && !call.held)}
				tip={tip('hold', 'H')}
				onclick={on.hold}
			/>
			<Control
				label={t('caller.call.keypad')}
				glyph="dialpad"
				haspopup={!column}
				disabled={off}
				onclick={(e) => on.keypad(anchor(e))}
			/>
			<Control
				label={t('caller.call.audio')}
				glyph="audio"
				haspopup
				disabled={reconnecting}
				onclick={(e) => on.audio(anchor(e))}
			/>
			<Control
				label={t('caller.call.transfer')}
				glyph="transfer"
				haspopup
				disabled={off || !!parked}
				onclick={(e) => on.transfer(anchor(e))}
			/>
			<Control
				label={t('caller.call.add')}
				glyph="person_add"
				haspopup
				disabled={off || !!parked}
				onclick={(e) => on.add(anchor(e))}
			/>
			{#if features.record}
				<Control
					label={t('caller.call.record')}
					glyph="record"
					pressed={call.recordingSeconds !== null}
					recording={call.recordingSeconds !== null ? clock(call.recordingSeconds) : ''}
					disabled={off}
					onclick={on.record}
				/>
			{/if}
			{#if features.mini}
				<Control label={t('caller.mini.open')} glyph="mini" onclick={on.mini} />
			{/if}
		</div>
		{#if features.noise || features.move}
			<div class="rows">
				{#if features.noise}
					<LineRow
						label={t('caller.call.noise')}
						glyph="noise"
						checked={features.noise.on}
						disabled={reconnecting}
						onclick={on.noise}
					/>
				{/if}
				{#if features.move}
					<LineRow
						label={t('caller.move.title')}
						glyph="move"
						haspopup
						disabled={off || moveBusy}
						onclick={(e) => on.move(anchor(e))}
					/>
				{/if}
			</div>
		{/if}
		{#if moveNote}
			<p class={['move-note', moveNote.error && 'err']} role="status">{moveNote.message}</p>
		{/if}
	{/if}

	{#if contact && hasDetails(contact) && !call.movedTo}
		<div class="contact"><ContactPanel {contact} /></div>
	{/if}

	<div class="end">
		<Hangup
			label={t('caller.call.hangup')}
			tip={features.tips ? { id: `np-tip-${call.id}-end`, label: t('caller.call.hangup'), key: 'Esc' } : null}
			onclick={on.hangup}
		/>
	</div>
</section>

<style>
	.np-call {
		display: flex;
		flex-direction: column;
		width: 100%;
		max-width: 560px;
		min-height: 100%;
		margin-inline: auto;
		padding: 0 var(--np-space-5) var(--np-space-4);
	}
	.column {
		padding-bottom: var(--np-space-5);
	}
	.party {
		padding-top: var(--np-space-6);
		text-align: center;
	}
	.compact .party {
		padding-top: var(--np-space-4);
	}
	.column .party {
		padding-top: var(--np-space-4);
	}
	.column.compact .party {
		padding-top: var(--np-space-3);
	}
	.avatar {
		display: flex;
		justify-content: center;
		margin-bottom: var(--np-space-4);
	}
	.column .avatar :global(.np-avatar) {
		width: 56px;
		height: 56px;
		font-size: var(--np-size-3);
	}
	.column .avatar {
		margin-bottom: var(--np-space-3);
	}
	.name {
		margin: 0;
		font: 500 var(--np-size-5) / var(--np-line-5) var(--np-font-display);
		letter-spacing: -0.02em;
		overflow-wrap: anywhere;
		unicode-bidi: plaintext;
	}
	.held .name {
		color: var(--np-ink-2);
	}
	.meta {
		margin: var(--np-space-1) 0 0;
		color: var(--np-ink-2);
	}
	.time {
		display: inline-flex;
		align-items: center;
		gap: var(--np-space-3);
		margin: var(--np-space-3) 0 0;
		font-size: var(--np-size-4);
		font-variant-numeric: var(--np-numbers);
		line-height: var(--np-line-4);
	}
	.column.compact .time {
		margin-top: var(--np-space-2);
	}
	.time.quiet {
		color: var(--np-ink-2);
	}
	.weak {
		margin: var(--np-space-1) 0 0;
		color: var(--np-amber);
	}
	.resume {
		display: inline-flex;
		align-self: center;
		align-items: center;
		justify-content: center;
		gap: var(--np-space-2);
		min-width: 200px;
		height: 48px;
		margin-top: var(--np-space-4);
		border: 0;
		border-radius: var(--np-radius-round);
		background: var(--np-lime);
		color: var(--np-on-lime);
		font: inherit;
		font-size: var(--np-size-3);
		font-weight: 600;
		cursor: pointer;
		transition: transform var(--np-motion-press) var(--np-ease-out);
	}
	.column .resume {
		height: 44px;
		margin-top: var(--np-space-3);
	}
	.resume:active {
		transform: scale(var(--np-press-scale));
	}
	.controls {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		row-gap: var(--np-space-4);
		justify-items: center;
		margin-top: var(--np-space-6);
	}
	.compact .controls {
		margin-top: var(--np-space-5);
	}
	.column .controls {
		margin-top: 20px;
	}
	.column.compact .controls {
		row-gap: var(--np-space-3);
		margin-top: var(--np-space-4);
	}
	.rows {
		margin-top: var(--np-space-5);
		border-top: 1px solid var(--np-line);
	}
	.column .rows {
		margin-top: var(--np-space-4);
	}
	.move-note {
		margin: var(--np-space-3) 0 0;
		color: var(--np-ink-2);
		text-align: center;
	}
	.move-note.err {
		color: var(--np-red);
	}
	.contact {
		margin-top: var(--np-space-4);
	}
	.end {
		margin-top: auto;
		padding-top: var(--np-space-5);
	}
	.column .end {
		padding-top: var(--np-space-4);
	}
	.moved {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--np-space-4);
		margin-top: var(--np-space-6);
		padding: var(--np-space-5) 0;
		border-block: 1px solid var(--np-line);
	}
	.moved-line {
		display: inline-flex;
		align-items: center;
		gap: var(--np-space-2);
		margin: 0;
		font-size: var(--np-size-3);
		font-weight: 500;
	}
	.waiting {
		display: grid;
		gap: var(--np-space-3);
		margin-top: var(--np-space-3);
		padding: var(--np-space-3) var(--np-space-4) var(--np-space-4);
		border: 1px solid var(--np-line-strong);
		border-radius: var(--np-radius-l);
	}
	.column .waiting {
		gap: var(--np-space-2);
		padding: var(--np-space-2) var(--np-space-3) var(--np-space-3);
	}
	.waiting-who {
		display: grid;
	}
	.waiting-who strong {
		font-size: var(--np-size-3);
		font-weight: 600;
		line-height: var(--np-line-3);
	}
	.waiting-who span {
		color: var(--np-ink-2);
	}
	/*
	 * Decline and Hold and answer side by side as 1 to 1.6 (the column: as
	 * wide as their words); long labels (German) put the second pill under
	 * the first instead of past the card
	 */
	.waiting-actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--np-space-2);
	}
	.waiting-actions > :global(.np-pill) {
		flex: 1 1 0;
		min-width: max-content;
	}
	.waiting-actions > :global(.np-pill.lime) {
		flex-grow: 1.6;
	}
	.column .waiting-actions > :global(.np-pill) {
		flex: 1 1 auto;
	}
	.parked {
		display: grid;
		grid-template-columns: 32px minmax(0, 1fr) auto;
		align-items: center;
		gap: var(--np-space-3);
		width: 100%;
		min-height: 64px;
		margin-top: var(--np-space-2);
		padding: 0 var(--np-space-1);
		border: 0;
		border-bottom: 1px solid var(--np-line);
		background: none;
		color: var(--np-ink);
		font: inherit;
		text-align: start;
		cursor: pointer;
	}
	.column .parked {
		min-height: 56px;
		margin-top: var(--np-space-1);
	}
	.parked-copy {
		display: grid;
		min-width: 0;
	}
	.parked-copy strong {
		overflow: hidden;
		font-size: var(--np-size-3);
		font-weight: 500;
		line-height: var(--np-line-3);
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.parked-copy span,
	.parked-state {
		color: var(--np-ink-2);
	}
	.pair-bar {
		display: flex;
		justify-content: center;
		gap: var(--np-space-2);
		padding: var(--np-space-3) 0;
		border-bottom: 1px solid var(--np-line);
	}
	.column .pair-bar {
		padding: var(--np-space-2) 0;
	}
	.pair {
		display: inline-flex;
		align-items: center;
		gap: var(--np-space-2);
		min-height: var(--np-touch);
		padding: 0 var(--np-space-4);
		border: 1px solid var(--np-line-strong);
		border-radius: var(--np-radius-round);
		background: none;
		color: var(--np-ink);
		font: inherit;
		font-weight: 500;
		cursor: pointer;
	}
	.parked:focus-visible,
	.pair:focus-visible,
	.resume:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.parked:hover,
		.pair:hover {
			background: var(--np-hover);
		}
		.resume:hover {
			background: var(--np-lime-hover);
		}
	}
	@media (max-width: 359px) {
		.np-call {
			padding-inline: var(--np-space-4);
		}
		.controls :global(.np-control) {
			min-width: 56px;
		}
		.controls :global(.np-control .face) {
			width: 56px;
			height: 56px;
		}
	}
</style>
