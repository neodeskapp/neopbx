<!--
  Phone (/phone): the number field with search as you type over
  colleagues and the phonebooks, the dial pad and Call, and the
  favourites with their lamps. While a call is up the call screen takes
  the place, until Add call brings the pad back for a second call. A push
  notification opens /phone?answer=<call id>: once the softphone is
  ready, the call is picked up if it still rings at one's extension.
  /phone?dial=<number> and the desktop app's phone links put a number into
  the field, ready to call with Enter.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import { liveCalls } from '#lib/api/calls.ts';
	import type { MoveTarget } from '#lib/api/owndevices.ts';
	import { listPhonebook, type PhonebookEntry } from '#lib/api/phonebook.ts';
	import type { PresenceEntry } from '#lib/api/presence.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { ERROR_KEY } from '#lib/softphone/labels.ts';
	import { SoftphoneError, type CallSnapshot } from '#lib/softphone/types.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import IconButton from '#lib/ui/IconButton.svelte';
	import CallScreen from '#lib/webcaller/CallScreen.svelte';
	import { contactOf } from '#lib/webcaller/contact.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import DialPad from '#lib/webcaller/DialPad.svelte';
	import { appendKey, cleanNumber, isNumberLike, pasted } from '#lib/webcaller/dial.ts';
	import Favourites from '#lib/webcaller/Favourites.svelte';
	import { searchResults } from '#lib/webcaller/search.ts';
	import TransferDialog from '#lib/webcaller/TransferDialog.svelte';

	const phone = $derived(caller.phone);
	const snap = $derived(phone?.snapshot ?? null);
	const ready = $derived(snap?.registration === 'registered');
	const upCalls = $derived(snap?.calls.filter((c) => c.state !== 'ended' && c.state !== 'ringing_in') ?? []);

	let value = $state('');
	let message = $state('');
	let messageTone = $state<'neutral' | 'ok' | 'error'>('neutral');
	let adding = $state(false);
	let field = $state<HTMLInputElement | null>(null);
	let entries = $state.raw<PhonebookEntry[]>([]);

	const inCall = $derived(upCalls.length > 0 && !adding);
	const results = $derived(searchResults(value, caller.colleagues, entries));

	// The phonebooks are searched on the server as people type
	let gen = 0;
	$effect(() => {
		const q = value.trim();
		const my = ++gen;
		if (q.length < 2) {
			entries = [];
			return;
		}
		const timer = setTimeout(() => {
			listPhonebook({ search: q, limit: 8 })
				.then((p) => {
					if (my === gen) entries = p.items;
				})
				.catch(() => undefined);
		}, 250);
		return () => clearTimeout(timer);
	});

	$effect(() => {
		if (upCalls.length === 0) adding = false;
	});

	function say(text: string, tone: 'neutral' | 'ok' | 'error' = 'neutral') {
		message = text;
		messageTone = tone;
	}

	function errorText(err: unknown): string {
		if (err instanceof SoftphoneError) return t(ERROR_KEY[err.code]);
		if (err instanceof ApiError && err.message) return err.message;
		return t('webcaller.call_failed');
	}

	async function dial(input: string) {
		const n = cleanNumber(input);
		if (!n) {
			say(t('webcaller.number_needed'), 'error');
			field?.focus();
			return;
		}
		say('');
		try {
			await caller.dial(n);
			value = '';
			adding = false;
		} catch (err) {
			say(errorText(err), 'error');
		}
	}

	function onkey(key: string) {
		value = appendKey(value, key);
		field?.focus({ preventScroll: true });
	}

	function onpaste(e: ClipboardEvent) {
		const text = e.clipboardData?.getData('text') ?? '';
		if (!isNumberLike(text)) return;
		e.preventDefault();
		value = pasted('', text);
	}

	async function pickup(c: PresenceEntry) {
		say('');
		try {
			await caller.pickup(c.number);
		} catch (err) {
			say(errorText(err), 'error');
		}
	}

	/* Move to another device of the person (docs/own-devices.md) */

	async function moveCall(c: CallSnapshot, target: MoveTarget) {
		say('');
		try {
			await caller.moveCall(c, target);
		} catch (err) {
			if (err instanceof ApiError && err.message) say(err.message, 'error');
			else say(t('webcaller.move.failed'), 'error');
		}
	}

	/* Transfer */
	let transferOpen = $state(false);
	let transferCall = $state.raw<CallSnapshot | null>(null);
	let consult = $state.raw<{ original: string; consult: string } | null>(null);

	function openTransfer(call: CallSnapshot) {
		transferCall = call;
		transferOpen = true;
	}

	function blind(number: string) {
		if (!transferCall || !phone) return;
		try {
			phone.phone.blindTransfer(transferCall.id, number);
			say(t('webcaller.transfer.sent', { number }), 'ok');
		} catch (err) {
			say(errorText(err), 'error');
		}
	}

	async function attended(number: string) {
		if (!transferCall) return;
		const original = transferCall.id;
		try {
			const id = await caller.dial(number);
			consult = { original, consult: id };
			say(t('webcaller.transfer.asking', { number }));
		} catch (err) {
			say(errorText(err), 'error');
		}
	}

	function completeTransfer() {
		if (!consult || !phone) return;
		try {
			phone.phone.attendedTransfer(consult.original, consult.consult);
			say(t('webcaller.transfer.completing'), 'ok');
		} catch (err) {
			say(errorText(err), 'error');
		}
		consult = null;
	}

	$effect(() => {
		const c = consult;
		if (c && !upCalls.some((x) => x.id === c.consult)) consult = null;
	});

	/* Recording on demand, per call of the softphone */
	let recording = $state<Record<string, boolean>>({});
	const current = $derived(phone?.currentCall ?? upCalls[0] ?? null);

	async function toggleRecord(c: CallSnapshot) {
		say('');
		try {
			const on = await caller.record(c, !recording[c.id]);
			recording = { ...recording, [c.id]: on };
			say(t(on ? 'webcaller.call.recording_on' : 'webcaller.call.recording_off'), 'ok');
		} catch (err) {
			say(
				err instanceof ApiError && err.status === 404 && err.code === 'call_not_found'
					? t('webcaller.call.record_not_found')
					: errorText(err),
				'error'
			);
		}
	}

	async function merge(first: CallSnapshot, second: CallSnapshot) {
		say('');
		try {
			await caller.merge(first, second);
			say(t('webcaller.merged'), 'ok');
		} catch (err) {
			say(
				err instanceof ApiError && err.status === 404 ? t('webcaller.merge_not_found') : errorText(err),
				'error'
			);
		}
	}

	/* A number a link or the desktop app brought: into the field, ready to call */
	$effect(() => {
		const n = caller.prefill;
		if (!n) return;
		caller.prefill = null;
		adding = upCalls.length > 0;
		value = n;
		say('');
		queueMicrotask(() => field?.focus());
	});

	/* A call a push notification asked to take */
	$effect(() => {
		const id = caller.answerCall;
		const ext = caller.profile?.extension;
		if (!id || !ready || !ext) return;
		caller.answerCall = null;
		liveCalls()
			.then(({ items: live }) => {
				const c = live.find((x) => x.id === id);
				if (!c || c.state === 'ended') return say(t('webcaller.push_call.ended'));
				if (c.state !== 'ringing' && c.state !== 'routing') return say(t('webcaller.push_call.taken'));
				return caller.pickup(ext.number).then(() => say(''));
			})
			.catch((err) => say(errorText(err), 'error'));
	});

	function nameOf(c: CallSnapshot): string {
		return caller.nameOf(c.remote.number, c.remote.name);
	}
</script>

{#if inCall && phone}
	<h1 class="sr-only">{t('webcaller.call.title')}</h1>
	<CallScreen
		{phone}
		{nameOf}
		contactOf={(c) => contactOf(caller.names[c.remote.number])}
		canMerge={caller.profile?.features.merge ?? false}
		onrecord={caller.profile?.features.record ? (c) => void toggleRecord(c) : undefined}
		recording={current ? (recording[current.id] ?? false) : false}
		{consult}
		onadd={() => {
			adding = true;
			say('');
		}}
		ontransfer={openTransfer}
		onmerge={(a, b) => void merge(a, b)}
		oncompletetransfer={completeTransfer}
		{message}
		{messageTone}
		moveTargets={caller.moveTargets.map((d) => ({ id: d.id, name: d.name }))}
		canMoveToMobile={caller.hasMobile}
		onmove={caller.profile?.features.move ? (c, target) => void moveCall(c, target) : undefined}
		move={current ? caller.moveOf(current) : null}
		deviceName={(id) => caller.deviceName(id)}
	/>
{:else}
	<div class="page-head">
		<h1>{adding ? t('webcaller.call.add') : t('webcaller.nav.phone')}</h1>
	</div>
	<div class="dial">
		{#if adding}
			<Button variant="link" icon="arrow_back" onclick={() => (adding = false)}
				>{t('webcaller.back_to_call')}</Button
			>
		{/if}
		<form
			class="number"
			onsubmit={(e) => {
				e.preventDefault();
				void dial(value);
			}}
		>
			<label class="sr-only" for="dial-number">{t('webcaller.number_label')}</label>
			<input
				id="dial-number"
				class="number-input"
				bind:this={field}
				bind:value
				{onpaste}
				type="text"
				inputmode="tel"
				autocomplete="off"
				placeholder={t('webcaller.number_label')}
				aria-describedby="dial-results"
			/>
			{#if value}<IconButton
					icon="backspace"
					label={t('webcaller.delete_digit')}
					onclick={() => (value = value.slice(0, -1))}
				/>{/if}
		</form>
		{#if results.length}
			<ul id="dial-results" class="results" aria-label={t('webcaller.search.results')}>
				{#each results as r (r.key)}
					<li>
						<button type="button" class="result" disabled={!ready} onclick={() => void dial(r.number)}>
							<span class="r-name">{r.name}</span>
							<span class="r-sub"
								>{t(
									r.kind === 'colleague'
										? 'webcaller.search.colleague'
										: r.kind === 'personal'
											? 'webcaller.contacts.personal_book'
											: 'webcaller.contacts.company_book'
								)}
								<span class="mono">{r.number}</span></span
							>
						</button>
					</li>
				{/each}
			</ul>
		{/if}
		<DialPad label={t('webcaller.dial_pad')} {onkey} />
		<Button variant="primary" icon="call" block disabled={!ready} onclick={() => void dial(value)}
			>{t('webcaller.call_button')}</Button
		>
		{#if message}<FormStatus {message} tone={messageTone} />{/if}
	</div>

	{#if !adding}
		<section class="section" aria-labelledby="favs-head">
			<div class="section-head"><h2 id="favs-head">{t('webcaller.favourites.title')}</h2></div>
			{#if caller.favourites.length}
				<Favourites
					favourites={caller.favourites}
					disabled={!ready}
					oncall={(c) => void dial(c.number)}
					onpickup={(c) => void pickup(c)}
				/>
			{:else}
				<p class="muted">
					{t('webcaller.favourites.empty')}
					<a href={link('/phone/contacts')}>{t('webcaller.favourites.choose')}</a>
				</p>
			{/if}
		</section>
	{/if}
{/if}

<TransferDialog
	bind:open={transferOpen}
	who={transferCall ? nameOf(transferCall) || transferCall.remote.number : ''}
	colleagues={caller.colleagues}
	{entries}
	onblind={blind}
	onattended={(n) => void attended(n)}
/>

<style>
	.dial {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
		max-width: 360px;
		width: 100%;
		margin-inline: auto;
	}
	.number {
		display: flex;
		align-items: center;
		gap: var(--space-2);
		border-bottom: 2px solid var(--border);
	}
	.number:focus-within {
		border-bottom-color: var(--accent);
	}
	.number-input {
		flex: 1;
		min-width: 0;
		min-height: 48px;
		border: 0;
		background: none;
		color: var(--text);
		font: inherit;
		font-size: var(--text-xl);
		text-align: center;
	}
	.number-input:focus {
		outline: none;
	}
	.results {
		margin: 0;
		padding: 0;
		list-style: none;
	}
	.result {
		display: flex;
		flex-direction: column;
		align-items: flex-start;
		width: 100%;
		min-height: 48px;
		padding: var(--space-2) var(--space-1);
		border: 0;
		border-bottom: 1px solid var(--rule);
		background: none;
		color: var(--text);
		font: inherit;
		text-align: start;
		cursor: pointer;
	}
	.result:hover:not(:disabled) {
		background: var(--hover);
	}
	.result:focus-visible {
		outline: var(--focus-ring);
		outline-offset: calc(-1 * var(--focus-offset));
	}
	.r-sub,
	.muted {
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
