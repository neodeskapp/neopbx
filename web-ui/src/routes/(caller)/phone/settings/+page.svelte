<!--
  Settings of the web caller (/phone/settings), each applies right away:
  audio devices (microphone with a level meter, speaker and ringing
  device with a test tone), the ring tone, Your devices (the browsers and
  apps of the person, to rename and remove), notifications (the browser's
  permission, notifications in a hidden tab, push for incoming calls when
  no tab is open, the browsers that get them), installing the app, and
  for people with server.config the server's push settings.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import PhoneSetup from '#lib/app-sign-in/PhoneSetup.svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		getWebCallerSettings,
		listPushSubscriptions,
		saveWebCallerSettings,
		subscribePush,
		testPush,
		unsubscribePush,
		type PushSubscription as PushSub,
		type WebCallerSettings
	} from '#lib/api/webcaller.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { browserMedia, RING_TONE_IDS } from '#lib/softphone/media.ts';
	import { MICROPHONE_LABEL } from '#lib/softphone/labels.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { StepUpCancelled, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { can } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Switch from '#lib/ui/Switch.svelte';
	import Time from '#lib/ui/Time.svelte';
	import { readPref, writePref } from '#lib/util/storage.ts';
	import { caller, CALLER_PREF } from '#lib/webcaller/caller.svelte.ts';
	import { install, promptInstall, registration } from '#lib/webcaller/install.svelte.ts';
	import MicLevel from '#lib/webcaller/MicLevel.svelte';
	import OwnDevices from '#lib/webcaller/OwnDevices.svelte';
	import { NOTIFY_PREF } from '#lib/webcaller/notify.ts';
	import { browserLabel, enablePush, pushSupport } from '#lib/webcaller/push.ts';

	const phone = $derived(caller.phone);
	const snap = $derived(phone?.snapshot ?? null);
	const mic = $derived(snap ? MICROPHONE_LABEL[snap.microphone] : null);

	const RING_KEY: Record<string, string> = {
		chord: 'webcaller.settings.tone_chord',
		classic: 'webcaller.settings.tone_classic',
		bright: 'webcaller.settings.tone_bright',
		soft: 'webcaller.settings.tone_soft'
	};

	function deviceOptions(list: { id: string; label: string }[], unnamed: string) {
		return [
			{ value: '', label: t('webcaller.settings.default_device') },
			...list.map((d, i) => ({ value: d.id, label: d.label || t(unnamed, { n: formatNumber(i + 1) }) }))
		];
	}

	/** The id the server gave this browser's subscription, to remove it when push is switched off here */
	const PUSH_ID_PREF = 'neopbx_push_subscription';

	/* Audio */
	let audioMessage = $state('');
	async function allowMic() {
		audioMessage = '';
		const state = await phone?.phone.requestMicrophone();
		if (state === 'denied' || state === 'unavailable') audioMessage = t(MICROPHONE_LABEL[state].key);
	}

	let testing: { stop(): void } | null = null;
	function playTone(kind: 'test' | 'ring', deviceId: string) {
		testing?.stop();
		const tone = browserMedia().tone(kind, deviceId);
		testing = tone;
		setTimeout(
			() => {
				tone.stop();
				if (testing === tone) testing = null;
			},
			kind === 'ring' ? 3000 : 2000
		);
	}
	$effect(() => () => testing?.stop());

	let ringTone = $state(readPref(CALLER_PREF.ringTone) ?? 'chord');

	/* Notifications */
	const supported = typeof window !== 'undefined' && typeof Notification !== 'undefined';
	let permission = $state<NotificationPermission>(supported ? Notification.permission : 'denied');
	let notifyInTab = $state(readPref(NOTIFY_PREF) !== 'off');

	async function askPermission() {
		if (!supported) return;
		permission = await Notification.requestPermission();
	}

	const support = $derived(
		typeof window === 'undefined'
			? 'unsupported'
			: pushSupport({
					hasServiceWorker: 'serviceWorker' in navigator,
					hasPushManager: 'PushManager' in window,
					hasNotification: supported,
					ios: /iPhone|iPad/.test(navigator.userAgent),
					standalone: install.installed
				})
	);

	let subs = $state.raw<PushSub[]>([]);
	let subsState = $state<'loading' | 'ready' | 'error'>('loading');
	let thisEndpoint = $state<string | null>(null);
	let pushBusy = $state(false);
	let pushMessage = $state('');
	let pushTone = $state<'ok' | 'error' | 'neutral'>('neutral');

	async function loadSubs() {
		try {
			subs = (await listPushSubscriptions()).items;
			subsState = 'ready';
		} catch {
			subsState = 'error';
		}
		const reg = await registration();
		thisEndpoint = (await reg?.pushManager?.getSubscription())?.endpoint ?? null;
	}

	const pushOn = $derived(thisEndpoint !== null);

	async function togglePush(on: boolean) {
		pushBusy = true;
		pushMessage = '';
		try {
			if (on) {
				const reg = await registration();
				if (!reg) throw new Error('no service worker');
				const res = await enablePush(
					{
						permission: () => Notification.permission,
						requestPermission: () => Notification.requestPermission(),
						current: () => reg.pushManager.getSubscription(),
						subscribe: (key) =>
							reg.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: key }),
						save: (input) => subscribePush(input),
						label: browserLabel(navigator.userAgent)
					},
					caller.profile?.push.public_key ?? ''
				);
				permission = Notification.permission;
				if (res.ok) {
					writePref(PUSH_ID_PREF, res.id);
					pushMessage = t('webcaller.push.on');
					pushTone = 'ok';
				} else {
					pushMessage = t(
						res.reason === 'denied'
							? 'webcaller.push.denied'
							: res.reason === 'push_off'
								? 'webcaller.push.server_off'
								: res.reason === 'dismissed'
									? 'webcaller.push.dismissed'
									: 'webcaller.push.failed'
					);
					pushTone = 'error';
				}
			} else {
				const reg = await registration();
				const sub = await reg?.pushManager.getSubscription();
				await sub?.unsubscribe();
				// The server would forget it at its next push; remove it now when its id is known
				const id = readPref(PUSH_ID_PREF);
				if (id) await unsubscribePush(id).catch(() => undefined);
				writePref(PUSH_ID_PREF, null);
				pushMessage = t('webcaller.push.off');
				pushTone = 'ok';
			}
		} catch (err) {
			pushMessage = err instanceof ApiError && err.message ? err.message : t('webcaller.push.failed');
			pushTone = 'error';
		} finally {
			pushBusy = false;
			await loadSubs();
		}
	}

	async function sendTest() {
		pushMessage = '';
		try {
			const r = await testPush();
			pushMessage =
				r.sent > 0 ? t('webcaller.push.test_sent', { count: r.sent }) : t('webcaller.push.test_none');
			pushTone = r.sent > 0 ? 'ok' : 'error';
		} catch (err) {
			pushMessage = err instanceof ApiError ? err.message : t('webcaller.push.failed');
			pushTone = 'error';
		}
		await loadSubs();
	}

	async function removeSub(s: PushSub) {
		const yes = await confirm({
			title: t('webcaller.push.remove_title', { name: s.label || s.service }),
			message: t('webcaller.push.remove_message'),
			confirmLabel: t('webcaller.push.remove'),
			danger: true
		});
		if (!yes) return;
		try {
			await unsubscribePush(s.id);
			pushMessage = t('webcaller.push.removed', { name: s.label || s.service });
			pushTone = 'ok';
		} catch (err) {
			pushMessage = err instanceof ApiError ? err.message : t('webcaller.push.failed');
			pushTone = 'error';
		}
		await loadSubs();
	}

	/* Server push settings */
	let server = $state.raw<WebCallerSettings | null>(null);
	let serverMessage = $state('');
	let serverTone = $state<'ok' | 'error'>('ok');
	async function saveServer(patch: Partial<WebCallerSettings>) {
		serverMessage = '';
		try {
			// A browser session proves the password first (decision P26)
			server = await withStepUp(() => saveWebCallerSettings(patch));
			serverMessage = t('webcaller.settings.saved');
			serverTone = 'ok';
			void caller.loadProfile();
		} catch (err) {
			// The switches show the saved state again
			if (server) server = { ...server };
			if (err instanceof StepUpCancelled) return;
			serverMessage = err instanceof ApiError ? err.message : t('webcaller.settings.save_failed');
			serverTone = 'error';
		}
	}

	onMount(() => {
		void loadSubs();
		if (can('server.config')) {
			getWebCallerSettings()
				.then((s) => (server = s))
				.catch(() => undefined);
		}
	});
</script>

<div class="page-head"><h1>{t('webcaller.nav.settings')}</h1></div>

<section class="section" aria-labelledby="audio-head">
	<div class="section-head"><h2 id="audio-head">{t('webcaller.settings.audio')}</h2></div>
	{#if snap}
		<p class="line">
			{t('webcaller.settings.microphone_access')}
			{#if mic}<Status tone={mic.tone} label={t(mic.key)} />{/if}
			{#if snap.microphone !== 'granted'}<Button size="sm" icon="mic" onclick={() => void allowMic()}
					>{t('webcaller.settings.allow_mic')}</Button
				>{/if}
		</p>
		{#if audioMessage}<FormStatus message={audioMessage} tone="error" />{/if}
		<Field label={t('webcaller.settings.microphone')} effect={t('webcaller.settings.applies_now')}>
			{#snippet children(c)}
				<Select
					id={c.id}
					describedby={c.describedby}
					options={deviceOptions(snap.microphones, 'webcaller.settings.microphone_n')}
					value={snap.microphone_id}
					onchange={(e) => void phone?.phone.selectMicrophone((e.currentTarget as HTMLSelectElement).value)}
				/>
			{/snippet}
		</Field>
		<MicLevel deviceId={snap.microphone_id} />
		{#if snap.can_choose_speaker}
			<Field label={t('webcaller.settings.speaker')} effect={t('webcaller.settings.applies_now')}>
				{#snippet children(c)}
					<Select
						id={c.id}
						describedby={c.describedby}
						options={deviceOptions(snap.speakers, 'webcaller.settings.speaker_n')}
						value={snap.speaker_id}
						onchange={(e) => void phone?.phone.selectSpeaker((e.currentTarget as HTMLSelectElement).value)}
					/>
				{/snippet}
			</Field>
			<div>
				<Button size="sm" icon="volume_up" onclick={() => playTone('test', snap.speaker_id)}
					>{t('webcaller.settings.test_speaker')}</Button
				>
			</div>
			<Field
				label={t('webcaller.settings.ringer')}
				hint={t('webcaller.settings.ringer_hint')}
				effect={t('webcaller.settings.applies_now')}
			>
				{#snippet children(c)}
					<Select
						id={c.id}
						describedby={c.describedby}
						options={deviceOptions(snap.speakers, 'webcaller.settings.speaker_n')}
						value={snap.ringer_id}
						onchange={(e) => phone?.phone.selectRinger((e.currentTarget as HTMLSelectElement).value)}
					/>
				{/snippet}
			</Field>
		{:else}
			<p class="muted">{t('webcaller.settings.no_speaker_choice')}</p>
		{/if}
		<Field label={t('webcaller.settings.ring_tone')} effect={t('webcaller.settings.applies_now')}>
			{#snippet children(c)}
				<Select
					id={c.id}
					describedby={c.describedby}
					options={RING_TONE_IDS.map((id) => ({
						value: id,
						label: t(RING_KEY[id] ?? 'webcaller.settings.tone_chord')
					}))}
					bind:value={ringTone}
					onchange={() => caller.chooseRingTone(ringTone)}
				/>
			{/snippet}
		</Field>
		<div>
			<Button size="sm" icon="play_arrow" onclick={() => playTone('ring', snap.ringer_id)}
				>{t('webcaller.settings.play_tone')}</Button
			>
		</div>
	{/if}
</section>

<section class="section" aria-labelledby="devices-head">
	<div class="section-head"><h2 id="devices-head">{t('own_devices.title')}</h2></div>
	<OwnDevices thisDevice={snap?.device_id ?? null} onchange={() => void caller.loadMyDevices()} />
</section>

<section class="section" aria-labelledby="notify-head">
	<div class="section-head"><h2 id="notify-head">{t('webcaller.settings.notifications')}</h2></div>
	{#if !supported}
		<p class="muted">{t('webcaller.settings.notifications_unsupported')}</p>
	{:else}
		<p class="line">
			{t('webcaller.settings.permission')}
			<Status
				tone={permission === 'granted' ? 'good' : permission === 'denied' ? 'danger' : 'neutral'}
				label={t(
					permission === 'granted'
						? 'webcaller.settings.permission_granted'
						: permission === 'denied'
							? 'webcaller.settings.permission_denied'
							: 'webcaller.settings.permission_default'
				)}
			/>
			{#if permission === 'default'}<Button
					size="sm"
					icon="notifications"
					onclick={() => void askPermission()}>{t('webcaller.settings.allow_notifications')}</Button
				>{/if}
		</p>
		{#if permission === 'denied'}<p class="muted">{t('webcaller.settings.permission_denied_hint')}</p>{/if}
		<Switch
			label={t('webcaller.settings.notify_hidden_tab')}
			effect={t('webcaller.settings.applies_now')}
			bind:checked={notifyInTab}
			onchange={() => writePref(NOTIFY_PREF, notifyInTab ? null : 'off')}
		/>
	{/if}

	<h3>{t('webcaller.push.title')}</h3>
	{#if caller.profile && !caller.profile.push.enabled}
		<p class="muted">{t('webcaller.push.server_off')}</p>
	{:else if support === 'install_first'}
		<p class="muted">{t('webcaller.push.install_first')}</p>
	{:else if support === 'unsupported'}
		<p class="muted">{t('webcaller.push.unsupported')}</p>
	{:else}
		<p class="muted">{t('webcaller.push.explain')}</p>
		<Switch
			label={t('webcaller.push.this_browser')}
			effect={t('webcaller.settings.applies_now')}
			checked={pushOn}
			disabled={pushBusy}
			onchange={(e) => void togglePush((e.currentTarget as HTMLInputElement).checked)}
		/>
		<div>
			<Button size="sm" icon="notifications" disabled={!subs.length} onclick={() => void sendTest()}
				>{t('webcaller.push.send_test')}</Button
			>
		</div>
	{/if}
	{#if pushMessage}<FormStatus message={pushMessage} tone={pushTone} />{/if}

	<h3>{t('webcaller.push.browsers')}</h3>
	{#if subsState === 'loading'}
		<States kind="loading" lines={2} />
	{:else if subsState === 'error'}
		<States kind="error" message={t('webcaller.push.browsers_failed')} onretry={() => void loadSubs()} />
	{:else if subs.length === 0}
		<States kind="empty" message={t('webcaller.push.browsers_empty')} />
	{:else}
		<ul class="rows">
			{#each subs as s (s.id)}
				<li class="row">
					<div class="what">
						<span>{s.label || s.service}</span>
						<span class="meta">
							<span>{s.service}</span>
							{#if s.last_sent_at}<span
									>{t('webcaller.push.last_sent')} <Time value={s.last_sent_at} relative /></span
								>{/if}
							{#if s.last_error}<span class="err">{s.last_error}</span>{/if}
						</span>
					</div>
					<Button size="sm" variant="danger-quiet" icon="delete" onclick={() => void removeSub(s)}
						>{t('webcaller.push.remove_ask')}</Button
					>
				</li>
			{/each}
		</ul>
	{/if}
</section>

<PhoneSetup />

<section class="section" aria-labelledby="install-head">
	<div class="section-head"><h2 id="install-head">{t('webcaller.settings.install')}</h2></div>
	{#if install.installed}
		<p class="muted">{t('webcaller.settings.installed')}</p>
	{:else if install.offer}
		<p class="muted">{t('webcaller.settings.install_hint')}</p>
		<div>
			<Button icon="download" onclick={() => void promptInstall()}
				>{t('webcaller.settings.install_button')}</Button
			>
		</div>
	{:else}
		<p class="muted">{t('webcaller.settings.install_manual')}</p>
	{/if}
</section>

{#if server}
	<section class="section" aria-labelledby="server-head">
		<div class="section-head"><h2 id="server-head">{t('webcaller.settings.server')}</h2></div>
		<Switch
			label={t('webcaller.settings.server_push')}
			effect={t('webcaller.settings.applies_now')}
			checked={server.enabled}
			onchange={(e) => void saveServer({ enabled: (e.currentTarget as HTMLInputElement).checked })}
		/>
		<Switch
			label={t('webcaller.settings.server_show_caller')}
			effect={t('webcaller.settings.applies_now')}
			checked={server.show_caller}
			onchange={(e) => void saveServer({ show_caller: (e.currentTarget as HTMLInputElement).checked })}
		/>
		<p class="muted">{t('webcaller.settings.server_show_caller_hint')}</p>
		{#if serverMessage}<FormStatus message={serverMessage} tone={serverTone} />{/if}
	</section>
	<StepUpHost />
{/if}

<style>
	.line {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-2) var(--space-3);
	}
	.muted,
	.meta {
		color: var(--text-muted);
	}
	.rows {
		margin: 0;
		padding: 0;
		list-style: none;
	}
	.row {
		display: flex;
		align-items: center;
		gap: var(--space-3);
		min-height: 56px;
		border-bottom: 1px solid var(--rule);
	}
	.what {
		display: flex;
		flex: 1;
		flex-direction: column;
		min-width: 0;
	}
	.meta {
		display: flex;
		flex-wrap: wrap;
		gap: 0 var(--space-3);
		font-size: var(--text-sm);
	}
	.err {
		color: var(--danger);
	}
	h3 {
		margin-top: var(--space-3);
	}
</style>
