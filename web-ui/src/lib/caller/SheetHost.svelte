<!--
  The caller's sheets, one at a time (ui.sheet): status, phone system,
  audio devices, the keypad of a call, transfer and add a person. Each is
  the one Sheet: a bottom sheet on the phone, a popover next to its
  control elsewhere. Every action says near the call or the pad whether it
  worked (ui.say).
-->
<script lang="ts">
	import { STATUSES } from '#lib/api/forwarding.ts';
	import { formatNumber, formatPhone } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import Btn from './Btn.svelte';
	import Keypad from './Keypad.svelte';
	import LineRow from './LineRow.svelte';
	import MoveCallSheet from './MoveCallSheet.svelte';
	import Option from './Option.svelte';
	import { statusMark } from './people.ts';
	import PickTarget, { type Target } from './PickTarget.svelte';
	import PresenceMark from './PresenceMark.svelte';
	import Rows from './Rows.svelte';
	import Sheet from './Sheet.svelte';
	import { myStatus } from './status.svelte.ts';
	import { ui, upCalls } from './ui.svelte.ts';
	import { MOVE_MOBILE_ID, moveDevices } from './views.ts';
	import { viewport } from './viewport.svelte.ts';

	const phone = $derived(caller.phone);
	const snap = $derived(phone?.snapshot ?? null);
	const kind = $derived(ui.sheet?.kind ?? null);
	const call = $derived(phone?.currentCall ?? upCalls(snap)[0] ?? null);
	const callName = $derived(
		call ? caller.nameOf(call.remote.number, call.remote.name) || formatPhone(call.remote.number) : ''
	);

	let target = $state.raw<Target | null>(null);
	let moveTarget = $state<string | null>(null);
	const moveList = $derived(moveDevices(caller.myDevices, snap?.device_id ?? null, caller.hasMobile));
	const hasMoveTarget = $derived(moveList.some((d) => !d.current));
	$effect(() => {
		void kind;
		target = null;
		moveTarget = null;
	});

	const TITLE: Record<string, string> = {
		status: 'caller.status.title',
		system: 'caller.system.title',
		audio: 'caller.call.audio',
		keypad: 'caller.call.keypad',
		add: 'caller.add.title',
		move: 'caller.move.title'
	};
	const title = $derived(
		kind === 'transfer' ? t('webcaller.transfer.title', { name: callName }) : kind ? t(TITLE[kind] ?? '') : ''
	);

	function deviceName(
		list: { id: string; label: string }[],
		i: number,
		d: { label: string },
		unnamed: string
	) {
		return d.label || t(unnamed, { n: formatNumber(i + 1) });
	}

	async function chooseStatus(s: (typeof STATUSES)[number]) {
		const ext = caller.profile?.extension;
		if (!ext) return;
		ui.say(await myStatus.choose(ext.id, s));
	}
</script>

{#snippet done()}
	<Btn variant="primary" onclick={() => ui.closeSheet()}>{t('caller.done')}</Btn>
{/snippet}

<Sheet
	open={kind !== null}
	{title}
	kind={kind ?? undefined}
	mode={viewport.sheetMode}
	anchor={ui.sheet?.anchor ?? null}
	onclose={() => ui.closeSheet()}
	foot={kind === 'transfer' || kind === 'add' ? targetFoot : kind === 'move' ? moveFoot : done}
>
	{#if kind === 'status' && myStatus.current}
		{@const now = myStatus.current.status}
		<Rows role="radiogroup" name={t('caller.status.title')}>
			{#each STATUSES as s (s)}
				<Option title={myStatus.word(s)} checked={now === s} onpick={() => void chooseStatus(s)}>
					{#snippet start()}<PresenceMark mark={statusMark(s)} />{/snippet}
				</Option>
			{/each}
		</Rows>
		<LineRow label={t('webcaller.status.forwarding')} glyph="transfer" href={link('/phone/status')} />
	{:else if kind === 'system'}
		<Rows role="radiogroup" name={t('caller.system.title')}>
			<Option
				title={session.appName}
				detail={caller.profile?.extension
					? t('caller.system.detail', {
							name: session.raw?.user.display_name ?? '',
							number: caller.profile.extension.number
						})
					: ''}
				checked
				onpick={() => ui.closeSheet()}
			/>
		</Rows>
	{:else if kind === 'audio' && snap && phone}
		{#if snap.can_choose_speaker}
			<Rows label={t('webcaller.settings.speaker')} role="radiogroup">
				<Option
					title={t('webcaller.settings.default_device')}
					checked={snap.speaker_id === ''}
					onpick={() => void phone.phone.selectSpeaker('')}
				/>
				{#each snap.speakers as d, i (d.id)}
					<Option
						title={deviceName(snap.speakers, i, d, 'webcaller.settings.speaker_n')}
						checked={snap.speaker_id === d.id}
						onpick={() => void phone.phone.selectSpeaker(d.id)}
					/>
				{/each}
			</Rows>
		{/if}
		<Rows label={t('webcaller.settings.microphone')} role="radiogroup">
			<Option
				title={t('webcaller.settings.default_device')}
				checked={snap.microphone_id === ''}
				onpick={() => void phone.phone.selectMicrophone('')}
			/>
			{#each snap.microphones as d, i (d.id)}
				<Option
					title={deviceName(snap.microphones, i, d, 'webcaller.settings.microphone_n')}
					checked={snap.microphone_id === d.id}
					onpick={() => void phone.phone.selectMicrophone(d.id)}
				/>
			{/each}
		</Rows>
	{:else if kind === 'keypad'}
		<output class="readout" aria-label={t('caller.dial.tones_sent')}>{ui.dtmf}</output>
		<Keypad label={t('caller.dial.keys')} small pressed={ui.pressed} onkey={(k) => ui.tone(k)} />
	{:else if kind === 'transfer' || kind === 'add'}
		<PickTarget colleagues={caller.others} picked={target} onpick={(x) => (target = x)} />
	{:else if kind === 'move'}
		{#if !hasMoveTarget}
			<p class="quiet">{t('webcaller.move.none')}</p>
		{/if}
		{#if moveList.length > 0}
			<MoveCallSheet devices={moveList} picked={moveTarget} onpick={(id) => (moveTarget = id)} />
		{/if}
	{/if}
</Sheet>

{#snippet moveFoot()}
	<Btn
		variant="primary"
		disabled={!moveTarget || !call}
		onclick={() => {
			const c = call;
			const id = moveTarget;
			ui.closeSheet();
			if (c && id) void ui.moveCall(c, id === MOVE_MOBILE_ID ? { to: 'mobile' } : { device_id: id });
		}}>{t('caller.move.title')}</Btn
	>
{/snippet}

{#snippet targetFoot()}
	{#if kind === 'transfer'}
		<Btn
			disabled={!target}
			onclick={() => {
				if (call && target) ui.sendNow(call, target.number, target.name);
				ui.closeSheet();
			}}>{t('caller.transfer.send_now')}</Btn
		>
		<Btn
			variant="primary"
			disabled={!target}
			onclick={() => {
				const c = call;
				const to = target;
				ui.closeSheet();
				if (c && to) void ui.askFirst(c, to.number);
			}}>{t('webcaller.transfer.ask_first')}</Btn
		>
	{:else}
		<Btn
			variant="primary"
			disabled={!target}
			onclick={() => {
				const to = target;
				ui.closeSheet();
				if (to) void ui.dial(to.number);
			}}>{t('caller.add.add')}</Btn
		>
	{/if}
{/snippet}

<style>
	.readout {
		min-height: var(--np-line-4);
		font: 500 var(--np-size-4) / var(--np-line-4) var(--np-font-display);
		letter-spacing: 0.04em;
		text-align: center;
	}
	.quiet {
		margin: var(--np-space-2) 0;
		color: var(--np-ink-2);
	}
</style>
