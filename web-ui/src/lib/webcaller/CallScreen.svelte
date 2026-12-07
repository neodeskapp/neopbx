<!--
  The call screen: who, how long, and the controls of the current call
  (mute, hold, keypad, transfer, add a call, merge, record, move to another
  device of the person), then the other
  calls with Switch, and End call apart at the bottom. Every control is a
  button with a name; toggles say their state with aria-pressed. A control
  the server cannot carry out (merge, record) is not shown.
-->
<script lang="ts">
	import { formatClock } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { CALL_LABEL } from '#lib/softphone/labels.ts';
	import type { SoftphoneState } from '#lib/softphone/softphone.svelte.ts';
	import type { CallSnapshot } from '#lib/softphone/types.ts';
	import type { CallMove, MoveTarget } from '#lib/api/owndevices.ts';
	import Button from '#lib/ui/Button.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import ListRow from '#lib/ui/ListRow.svelte';
	import RowList from '#lib/ui/RowList.svelte';
	import Status from '#lib/ui/Status.svelte';
	import type { LookupContact } from '#lib/api/lookup.ts';
	import ContactPanel from './ContactPanel.svelte';
	import { hasDetails } from './contact.ts';
	import DialPad from './DialPad.svelte';
	import QualityBars from './QualityBars.svelte';

	let {
		phone,
		nameOf,
		contactOf,
		canMerge,
		onrecord,
		recording = false,
		consult,
		onadd,
		ontransfer,
		onmerge,
		oncompletetransfer,
		message = '',
		messageTone = 'neutral',
		moveTargets = [],
		canMoveToMobile = false,
		onmove,
		move = null,
		deviceName = (id: string) => id
	}: {
		phone: SoftphoneState;
		nameOf: (call: CallSnapshot) => string;
		/** What a lookup provider knows about the other side, such as a NeoDesk contact with their computers */
		contactOf?: (call: CallSnapshot) => LookupContact | null;
		canMerge: boolean;
		/** Starts or stops recording; left out when the server cannot record on demand */
		onrecord?: (call: CallSnapshot) => void;
		recording?: boolean;
		/** The call a consultation was started from, when one is up */
		consult: { original: string; consult: string } | null;
		onadd: () => void;
		ontransfer: (call: CallSnapshot) => void;
		onmerge: (first: CallSnapshot, second: CallSnapshot) => void;
		oncompletetransfer: () => void;
		message?: string;
		messageTone?: 'neutral' | 'ok' | 'error';
		/** The person's other connected devices the call can move to */
		moveTargets?: { id: string; name: string }[];
		/** The person has a mobile number in their forwarding settings */
		canMoveToMobile?: boolean;
		/** Moves the call; left out when the engine does not run */
		onmove?: (call: CallSnapshot, target: MoveTarget) => void;
		/** The newest move of the current call */
		move?: CallMove | null;
		deviceName?: (id: string) => string;
	} = $props();

	const s = $derived(phone.snapshot);
	const call = $derived(phone.currentCall ?? s.calls.find((c) => c.state !== 'ended') ?? null);
	const others = $derived(
		s.calls.filter((c) => c.id !== call?.id && c.state !== 'ended' && c.state !== 'ringing_in')
	);
	const talking = $derived(
		call ? ['active', 'held', 'remote_held', 'recovering'].includes(call.state) : false
	);
	const held = $derived(call?.state === 'held');
	const contact = $derived(call && contactOf ? contactOf(call) : null);

	let keypad = $state(false);
	let now = $state(Date.now());
	$effect(() => {
		if (!call?.answered_at) return;
		const timer = setInterval(() => (now = Date.now()), 1000);
		return () => clearInterval(timer);
	});
	const seconds = $derived(call?.answered_at ? Math.max(0, Math.floor((now - call.answered_at) / 1000)) : 0);
	const recoveringFor = $derived(
		call?.recovering_since ? Math.max(0, Math.floor((now - call.recovering_since) / 1000)) : null
	);

	function toggleHold() {
		if (!call) return;
		if (held) phone.phone.resume(call.id);
		else phone.phone.hold(call.id);
	}

	const MOVE_FAILED: Record<string, string> = {
		no_answer: 'webcaller.move.failed_no_answer',
		busy: 'webcaller.move.failed_busy',
		declined: 'webcaller.move.failed_declined',
		unavailable: 'webcaller.move.failed_unavailable',
		not_confirmed: 'webcaller.move.failed_not_confirmed'
	};

	/** Where the move goes, as the person named it */
	function target(m: CallMove): string {
		return m.to_mobile ? t('webcaller.move.mobile') : deviceName(m.to_device_id) || m.to_device_id;
	}

	/** What the screen says about the call's move, before the call's own message */
	const moveLine = $derived.by((): { message: string; tone: 'neutral' | 'ok' | 'error' } | null => {
		if (!move || move.take) return null;
		const device = target(move);
		if (move.state === 'ringing')
			return { message: t('webcaller.move.ringing', { device }), tone: 'neutral' };
		if (move.state === 'moved') return { message: t('webcaller.move.done', { device }), tone: 'ok' };
		const key = MOVE_FAILED[move.reason];
		return { message: key ? t(key, { device }) : t('webcaller.move.failed'), tone: 'error' };
	});
	const line = $derived(message ? { message, tone: messageTone } : moveLine);
	const moving = $derived(move?.state === 'ringing');

	function sendKey(key: string) {
		if (!call) return;
		try {
			phone.phone.sendDTMF(call.id, key);
		} catch {
			/* a key the pad does not have */
		}
	}
</script>

{#if call}
	{@const label = CALL_LABEL[call.state]}
	<section class="call" aria-labelledby="call-{call.id}">
		<div class="who">
			<h2 id="call-{call.id}">{nameOf(call) || call.remote.number}</h2>
			{#if nameOf(call) && call.remote.number}<p class="number mono">{call.remote.number}</p>{/if}
			<p class="state">
				<Status tone={label.tone} label={t(label.key)} />
				{#if call.answered_at}<span class="timer" role="timer" aria-label={t('webcaller.call.duration')}
						>{formatClock(seconds)}</span
					>{/if}
			</p>
			{#if recoveringFor !== null}
				<p class="recovering" role="timer" data-testid="call-recovering">
					{t('webcaller.call.recovering_for', { time: formatClock(recoveringFor) })}
				</p>
			{:else if call.state !== 'held'}
				<QualityBars quality={call.quality} />
			{/if}
		</div>

		<div class="controls" role="group" aria-label={t('webcaller.call.controls')}>
			<Button
				icon={s.muted ? 'mic_off' : 'mic'}
				aria-pressed={s.muted}
				disabled={!talking}
				onclick={() => phone.phone.setMuted(!s.muted)}>{t('webcaller.call.mute')}</Button
			>
			<Button
				icon={held ? 'play_arrow' : 'pause'}
				aria-pressed={held}
				disabled={!talking}
				onclick={toggleHold}>{t('webcaller.call.hold')}</Button
			>
			<Button
				icon="dialpad"
				aria-pressed={keypad}
				aria-expanded={keypad}
				disabled={!talking}
				onclick={() => (keypad = !keypad)}>{t('webcaller.call.keypad')}</Button
			>
			<Button
				icon="phone_forwarded"
				aria-haspopup="dialog"
				disabled={!talking || call.transferring}
				onclick={() => ontransfer(call)}>{t('webcaller.call.transfer_ask')}</Button
			>
			<Button icon="add_call" disabled={!talking} onclick={onadd}>{t('webcaller.call.add')}</Button>
			{#if canMerge && others.length === 1}
				{@const other = others[0]}
				{#if other}
					<Button icon="call_merge" disabled={!talking} onclick={() => onmerge(other, call)}
						>{t('webcaller.call.merge')}</Button
					>
				{/if}
			{/if}
			{#if onrecord}
				<Button
					icon="fiber_manual_record"
					aria-pressed={recording}
					disabled={!talking}
					onclick={() => onrecord(call)}>{t('webcaller.call.record')}</Button
				>
			{/if}
			{#if onmove}
				<MenuButton label={t('webcaller.move.menu')} icon="devices" disabled={!talking || moving}>
					{#each moveTargets as d (d.id)}
						<MenuItem icon="devices" onselect={() => onmove(call, { device_id: d.id })}>{d.name}</MenuItem>
					{/each}
					{#if canMoveToMobile}
						<MenuItem icon="call" onselect={() => onmove(call, { to: 'mobile' })}
							>{t('webcaller.move.mobile')}</MenuItem
						>
					{/if}
					{#if !moveTargets.length && !canMoveToMobile}
						<MenuItem icon="devices" disabled>{t('webcaller.move.none')}</MenuItem>
					{/if}
				</MenuButton>
			{/if}
		</div>

		{#if keypad && talking}
			<DialPad label={t('webcaller.call.keypad')} compact onkey={sendKey} />
		{/if}

		{#if consult && others.some((o) => o.id === consult.original) && call.id === consult.consult}
			<Button variant="primary" icon="phone_forwarded" onclick={oncompletetransfer}
				>{t('webcaller.transfer.complete')}</Button
			>
		{/if}

		<FormStatus message={line?.message ?? ''} tone={line?.tone ?? 'neutral'} />

		{#if contact && hasDetails(contact)}<ContactPanel {contact} />{/if}

		{#if others.length}
			<RowList label={t('webcaller.call.other_calls')}>
				{#each others as o (o.id)}
					<ListRow title={nameOf(o) || o.remote.number} sub={t(CALL_LABEL[o.state].key)}>
						{#snippet actions()}
							<Button size="sm" icon="swap_horiz" onclick={() => phone.phone.switchTo(o.id)}
								>{t('webcaller.call.switch')}</Button
							>
						{/snippet}
					</ListRow>
				{/each}
			</RowList>
		{/if}

		<div class="end">
			<Button variant="danger" icon="call_end" block onclick={() => phone.phone.hangup(call.id)}
				>{t('webcaller.call.end')}</Button
			>
		</div>
	</section>
{/if}

<style>
	.call {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
	.who {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: var(--space-1);
		text-align: center;
	}
	.who h2 {
		font-size: var(--text-xl);
		overflow-wrap: anywhere;
	}
	.number {
		color: var(--text-muted);
	}
	.state {
		display: flex;
		gap: var(--space-3);
		align-items: baseline;
	}
	.timer,
	.recovering {
		font-variant-numeric: tabular-nums;
	}
	.recovering {
		color: var(--text-muted);
	}
	.controls {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
		gap: var(--space-2);
	}
	.controls :global(.btn) {
		min-height: 56px;
		flex-direction: column;
		white-space: normal;
	}
	.end {
		margin-top: var(--space-2);
	}
</style>
