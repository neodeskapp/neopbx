<!--
  The call screen, drawn flat: the name large, the number under it, the
  timer (with the quality bars and their sentence only when the call goes
  bad), then the controls. Mute, Hold and, where the dial pad is not on the
  screen, Keypad are round keys without words, because everyone reads
  their icons; every other action is one word in one row under them,
  shown only when it can work now. Hang up is at the bottom, the widest
  thing on the screen. On hold the time says "On hold 00:42" and Resume is
  the lime action. The other call (on hold, or ringing during this one)
  is a plain row at the top with its actions at the end. While a call
  rings out only the name, the word "Ringing", Audio and Hang up show.
  While reconnecting the controls are dimmed and Hang up still works.
  Everything comes in through props (types.ts); the component keeps no
  call state.
-->
<script lang="ts">
	import type { LookupContact } from '#lib/api/lookup.ts';
	import { formatClock, formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Btn from './Btn.svelte';
	import Control from './Control.svelte';
	import Glyph from './Glyph.svelte';
	import Hangup from './Hangup.svelte';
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
		/** The desktop's column: less space above the name, popovers to its side */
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

	const reconnecting = $derived(call.reconnectingSeconds !== null);
	/** Answered (talking, on hold or reconnecting): the controls belong to it */
	const answered = $derived(call.talking || call.held);
	const off = $derived(reconnecting || !call.talking);
	const two = $derived(!!parked);
	const clock = (s: number) => formatClock(s, { pad: true });
	const tip = (id: string, key: string) => (features.tips ? { id: `np-tip-${call.id}-${id}`, key } : null);

	function anchor(e: MouseEvent): HTMLElement {
		return e.currentTarget as HTMLElement;
	}
</script>

{#snippet action(
	label: string,
	onclick: (e: MouseEvent) => void,
	opts: { disabled?: boolean; haspopup?: boolean; pressed?: boolean; timer?: string } = {}
)}
	<button
		type="button"
		class="act"
		aria-pressed={opts.pressed === undefined ? undefined : opts.pressed}
		aria-haspopup={opts.haspopup ? 'dialog' : undefined}
		disabled={opts.disabled}
		{onclick}
		>{#if opts.timer}<span class="dot" aria-hidden="true"></span>{/if}<span>{label}</span
		>{#if opts.timer}<span class="rec-time" role="timer">{opts.timer}</span>{/if}</button
	>
{/snippet}

<section
	class={['np-call', column && 'column', two && 'two']}
	aria-label={t('caller.call.label', { name: call.name })}
>
	{#if waiting}
		<div class="other" role="group" aria-label={t('caller.call.second_call')}>
			<p class="other-who">
				<strong>{waiting.name}</strong>{#if waiting.detail}<span>{waiting.detail}</span>{/if}
			</p>
			<div class="other-actions">
				<button type="button" class="act end" onclick={on.declineWaiting}
					>{t('webcaller.incoming.decline')}</button
				>
				<Pill tone="lime" glyph="call" label={t('caller.call.hold_and_answer')} onclick={on.answerWaiting} />
			</div>
		</div>
	{/if}

	{#if parked}
		<div class="other" role="group" aria-label={t('caller.call.label', { name: parked.name })}>
			<p class="other-who">
				<strong>{parked.name}</strong><span
					>{t('caller.call.on_hold', { time: clock(parked.heldSeconds) })}</span
				>
			</p>
			<div class="other-actions">
				{@render action(t('caller.call.swap'), on.swap)}
				{#if features.join}{@render action(t('caller.call.join'), on.join)}{/if}
				{#if transferring}{@render action(t('caller.call.transfer'), on.completeTransfer)}{/if}
			</div>
		</div>
	{/if}

	<div class={['party', call.held && 'held']}>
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
				{#if call.quality === 'weak'}<QualityBars level={call.quality} />{/if}
			</p>
		{:else}
			<p class="time quiet">{call.stateWord}</p>
		{/if}
		{#if call.weakText && call.quality === 'weak' && !reconnecting && !call.held}<p class="weak">
				{call.weakText}
			</p>{/if}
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
			{#if answered}
				<div class="keys">
					<Control
						bare
						label={t('caller.call.mute')}
						glyph={call.muted ? 'mic_off' : 'mic'}
						pressed={call.muted}
						disabled={off}
						tip={tip('mute', 'M')}
						onclick={on.mute}
					/>
					<Control
						bare
						label={t('caller.call.hold')}
						glyph="pause"
						pressed={call.held}
						disabled={reconnecting}
						tip={tip('hold', 'H')}
						onclick={on.hold}
					/>
					{#if features.keypad}
						<Control
							bare
							label={t('caller.call.keypad')}
							glyph="dialpad"
							haspopup
							disabled={off}
							onclick={(e) => on.keypad(anchor(e))}
						/>
					{/if}
				</div>
			{/if}
			<div class="acts">
				{#if answered && !two}
					{@render action(t('caller.call.transfer'), (e) => on.transfer(anchor(e)), {
						disabled: off,
						haspopup: true
					})}
					{@render action(t('caller.call.add'), (e) => on.add(anchor(e)), { disabled: off, haspopup: true })}
				{/if}
				{#if answered && features.record}
					{@render action(t('caller.call.record'), on.record, {
						disabled: off,
						pressed: call.recordingSeconds !== null,
						timer: call.recordingSeconds !== null ? clock(call.recordingSeconds) : ''
					})}
				{/if}
				{@render action(t('caller.call.audio'), (e) => on.audio(anchor(e)), {
					disabled: reconnecting,
					haspopup: true
				})}
				{#if answered && features.move}
					{@render action(t('caller.move.title'), (e) => on.move(anchor(e)), {
						disabled: off || moveBusy,
						haspopup: true
					})}
				{/if}
				{#if features.noise}
					{@render action(t('caller.call.noise'), on.noise, {
						disabled: reconnecting,
						pressed: features.noise.on
					})}
				{/if}
				{#if features.mini}{@render action(t('caller.mini.open'), on.mini)}{/if}
			</div>
		</div>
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
		padding-top: var(--np-space-7);
		text-align: center;
	}
	.column .party,
	.two .party {
		padding-top: var(--np-space-5);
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
		font-variant-numeric: var(--np-numbers);
		unicode-bidi: plaintext;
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
	.resume:active {
		transform: scale(var(--np-press-scale));
	}
	.controls {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--np-space-4);
		margin-top: var(--np-space-6);
	}
	.column .controls,
	.two .controls {
		margin-top: var(--np-space-5);
	}
	.keys {
		display: flex;
		justify-content: center;
		gap: var(--np-space-5);
	}
	/* The rest: one row of words, wrapping on narrow screens */
	.acts {
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: 0 var(--np-space-1);
	}
	.act {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		min-height: var(--np-touch);
		padding: 0 var(--np-space-3);
		border: 0;
		border-radius: var(--np-radius-m);
		background: none;
		color: var(--np-ink);
		font: inherit;
		font-weight: 500;
		white-space: nowrap;
		cursor: pointer;
	}
	.act:disabled {
		color: var(--np-ink-3);
		cursor: default;
	}
	.act[aria-pressed='true'] {
		text-decoration: underline;
		text-decoration-thickness: 2px;
		text-underline-offset: 6px;
	}
	.act.end {
		color: var(--np-red);
	}
	.dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: var(--np-red);
	}
	.rec-time {
		font-variant-numeric: var(--np-numbers);
	}
	.act:focus-visible,
	.resume:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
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
	}
	.moved-line {
		display: inline-flex;
		align-items: center;
		gap: var(--np-space-2);
		margin: 0;
		font-size: var(--np-size-3);
		font-weight: 500;
	}
	/* The other call: a plain row with a hairline under it, its actions at the end */
	.other {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--np-space-2) var(--np-space-3);
		padding: var(--np-space-3) 0;
		border-bottom: 1px solid var(--np-line);
	}
	.other-who {
		display: grid;
		min-width: 0;
		margin: 0;
	}
	.other-who strong {
		overflow: hidden;
		font-size: var(--np-size-3);
		font-weight: 500;
		line-height: var(--np-line-3);
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.other-who span {
		color: var(--np-ink-2);
		font-variant-numeric: var(--np-numbers);
	}
	.other-actions {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--np-space-1);
		margin-inline-start: auto;
	}
	@media (hover: hover) {
		.act:not(:disabled):hover {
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
		.keys {
			gap: var(--np-space-4);
		}
	}
</style>
