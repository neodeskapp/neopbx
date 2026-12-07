<!--
  The web caller app (/phone and below): a layout made for calling, phone
  screens first. It starts the session like the console does, then the
  softphone (lib/webcaller/caller.svelte.ts), and draws the bar with the
  connection's state, the app's five places (Phone, History, Contacts,
  Chat, Settings: tabs at the bottom on a phone, a column on the side from
  900 px) and a calls that rings, above every page, with a line for each
  call of the person on another device and Take it here. An incoming call is
  announced to screen readers and, while the tab is hidden, shown as a
  notification when the person allowed them.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import { onMount } from 'svelte';
	import { afterNavigate, goto } from '$app/navigation';
	import { page } from '$app/state';
	import { ApiError } from '#lib/api/client.ts';
	import { t, tf } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import BrandLogo from '#lib/shell/BrandLogo.svelte';
	import IdleWarning from '#lib/shell/IdleWarning.svelte';
	import { goLogin, startGuard, stopGuard } from '#lib/shell/session-guard.svelte.ts';
	import { ERROR_KEY, REGISTRATION_LABEL } from '#lib/softphone/labels.ts';
	import type { CallSnapshot } from '#lib/softphone/types.ts';
	import { session, startSession } from '#lib/state/session.svelte.ts';
	import { initTheme } from '#lib/state/theme.svelte.ts';
	import { announce } from '#lib/ui/announce.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import DialogHost from '#lib/ui/DialogHost.svelte';
	import Icon from '#lib/ui/Icon.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import SkipLink from '#lib/ui/SkipLink.svelte';
	import Status from '#lib/ui/Status.svelte';
	import ToastHost from '#lib/ui/ToastHost.svelte';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import IncomingCall from '#lib/webcaller/IncomingCall.svelte';
	import ElsewhereBanner from '#lib/webcaller/ElsewhereBanner.svelte';
	import { closeIncoming, notifyIncoming } from '#lib/webcaller/notify.ts';
	import { cleanNumber } from '#lib/webcaller/dial.ts';
	import { connectDesktop, desktopBridge } from '#lib/desktop/bridge.ts';
	import { onAnswerRequest, sendTexts, startInstall } from '#lib/webcaller/install.svelte.ts';
	import StatusMenu from '#lib/webcaller/StatusMenu.svelte';

	let { children }: { children: Snippet } = $props();

	let starting = $state(false);
	let main = $state<HTMLElement | null>(null);

	async function start() {
		starting = true;
		session.error = null;
		try {
			await startSession();
			const boot = session.raw;
			if (boot) initTheme(boot.branding.theme_mode, boot.palettes, boot.user.theme);
		} catch (err) {
			if (err instanceof ApiError && err.status === 401) {
				goLogin(err.code);
				return;
			}
			session.error = tf('shell.start_failed', 'The console could not start.');
		} finally {
			starting = false;
		}
	}

	function onIncoming(call: CallSnapshot) {
		const name = caller.nameOf(call.remote.number, call.remote.name) || call.remote.number;
		announce(t('webcaller.incoming.announce', { name }), { assertive: true });
		void notifyIncoming(call, name, t('webcaller.incoming.title'));
	}

	/** Connects the desktop app's bridge, when the page runs in the app (docs/apps.md) */
	function startDesktop(): () => void {
		const bridge = desktopBridge();
		const phone = caller.phone;
		if (!bridge || !phone) return () => undefined;
		return connectDesktop(bridge, {
			subscribe: (l) => phone.phone.subscribe(l),
			answer: (id) => answer(id),
			decline: (id) => phone.phone.hangup(id),
			dial: (n) => caller.dial(n),
			prefill: (n) => {
				caller.prefill = n;
				// eslint-disable-next-line svelte/no-navigation-without-resolve
				void goto(link('/phone'));
			},
			nameOf: (n, f) => caller.nameOf(n, f),
			failed: () => (answerError = t('webcaller.call_failed'))
		});
	}

	onMount(() => {
		let offDesktop: () => void = () => undefined;
		void start().then(() => {
			if (!session.ready) return;
			startGuard(session.raw?.session_policy);
			// A push notification opens /phone?answer=<call id>; a link may
			// bring a number to dial with /phone?dial=<number>
			caller.answerCall = page.url.searchParams.get('answer');
			caller.prefill = cleanNumber(page.url.searchParams.get('dial') ?? '');
			caller.start(undefined, { onIncoming });
			offDesktop = startDesktop();
			// The browser call tests (e2e/calls) read the softphone of the app as
			// they read the test page's; only builds with the component kit have it
			if (__NEOPBX_KIT__) (window as unknown as { neopbxWebCaller?: unknown }).neopbxWebCaller = caller.phone;
			startInstall();
			sendTexts({
				incoming: t('webcaller.incoming.title'),
				open_to_answer: t('webcaller.push.open_to_answer'),
				missed: t('webcaller.push.missed'),
				test: t('webcaller.push.test_title'),
				test_body: t('webcaller.push.test_body'),
				chat: t('webcaller.push.chat_title'),
				chat_body: t('webcaller.push.chat_body')
			});
		});
		// A click on a push notification while this tab is open: take that call
		const offAnswer = onAnswerRequest((id) => {
			caller.answerCall = id;
			// eslint-disable-next-line svelte/no-navigation-without-resolve
			void goto(link('/phone'));
		});
		return () => {
			offDesktop();
			offAnswer();
			stopGuard();
			caller.stop();
		};
	});

	afterNavigate(({ from, to, type }) => {
		if (type === 'enter' || !from || !to || from.url.pathname === to.url.pathname) return;
		main?.querySelector<HTMLElement>('h1')?.focus({ preventScroll: true });
	});

	const PLACES = [
		{ href: '/phone', key: 'webcaller.nav.phone', icon: 'dialpad' },
		{ href: '/phone/history', key: 'webcaller.nav.history', icon: 'history' },
		{ href: '/phone/contacts', key: 'webcaller.nav.contacts', icon: 'contacts' },
		{ href: '/phone/chat', key: 'webcaller.nav.chat', icon: 'chat' },
		{ href: '/phone/settings', key: 'webcaller.nav.settings', icon: 'settings' }
	] as const;

	const phone = $derived(caller.phone);
	const snap = $derived(phone?.snapshot ?? null);
	const reg = $derived(snap ? REGISTRATION_LABEL[snap.registration] : null);
	const ringing = $derived(snap?.calls.filter((c) => c.state === 'ringing_in') ?? []);
	const othersUp = $derived(
		snap?.calls.some((c) => c.state !== 'ringing_in' && c.state !== 'ended') ?? false
	);
	const here = $derived(page.url.pathname.replace(/\/$/, ''));

	// The notification of a call that stopped ringing goes away
	let shownRinging: string[] = [];
	$effect(() => {
		const now = ringing.map((c) => c.id);
		for (const id of shownRinging) if (!now.includes(id)) void closeIncoming(id);
		shownRinging = now;
	});

	let answerError = $state('');
	async function answer(id: string) {
		answerError = '';
		try {
			await caller.phone?.phone.answer(id);
		} catch {
			answerError = t(ERROR_KEY.microphone_unavailable);
		}
	}
</script>

<svelte:head>
	<title>{t('webcaller.title')} - {session.appName}</title>
	<link rel="manifest" href={link('/manifest.webmanifest')} />
	<link rel="apple-touch-icon" href={link('/img/brand/app-icon-180.png')} />
	<meta name="theme-color" content="#141616" />
</svelte:head>

{#if session.ready}
	<SkipLink />
	<div class="caller">
		<header class="bar">
			<a class="brand" href={link('/phone')}
				><BrandLogo name={session.appName} mark /><span>{t('webcaller.title')}</span></a
			>
			{#if reg}<span class="reg"><Status tone={reg.tone} label={t(reg.key)} /></span>{/if}
			<div class="bar-end">
				{#if caller.profile?.features.status && caller.profile.extension}<StatusMenu
						extensionId={caller.profile.extension.id}
					/>{/if}
				<Button variant="ghost" size="sm" icon="dns" href={link('/')}>{t('webcaller.open_console')}</Button>
			</div>
		</header>
		<nav class="places" aria-label={t('webcaller.title')}>
			{#each PLACES as p (p.href)}
				<a href={link(p.href)} class="place" aria-current={here === p.href ? 'page' : undefined}>
					<Icon name={p.icon} />
					<span>{t(p.key)}</span>
				</a>
			{/each}
		</nav>
		<main bind:this={main} id="main-content" class="content" tabindex="-1">
			{#if snap?.registration === 'other_tab'}
				<Notice tone="info" message={t('webcaller.other_tab')}>
					<Button size="sm" onclick={() => phone?.phone.takeOver()}>{t('webcaller.take_over')}</Button>
				</Notice>
			{:else if snap?.registration === 'failed' && snap.error}
				<Notice tone="danger" message={t(ERROR_KEY[snap.error])}>
					{#if snap.error !== 'no_extension' && snap.error !== 'unsupported_browser'}
						<Button size="sm" onclick={() => phone?.start()}>{t('errors.try_again')}</Button>
					{/if}
				</Notice>
			{/if}
			{#each ringing as call (call.id)}
				<IncomingCall
					{call}
					name={caller.nameOf(call.remote.number, call.remote.name)}
					{othersUp}
					onanswer={() => void answer(call.id)}
					ondecline={() => phone?.phone.hangup(call.id)}
				/>
			{/each}
			{#if answerError}<Notice tone="danger" message={answerError} />{/if}
			{#if caller.profile?.features.move}
				{#each caller.own.elsewhere as oc (oc.id)}
					<ElsewhereBanner
						call={oc}
						name={caller.nameOf(oc.remote.extension || oc.remote.number, oc.remote.name) ||
							oc.remote.extension ||
							oc.remote.number}
						move={caller.own.moves[oc.id] ?? null}
						canTake={snap?.registration === 'registered'}
						ontake={() => caller.takeHere(oc.id)}
					/>
				{/each}
			{/if}
			{@render children()}
		</main>
	</div>
	<IdleWarning />
	<DialogHost />
	<ToastHost />
{:else if session.error}
	<div class="start-error" role="alert">
		<p>{session.error}</p>
		<Button onclick={() => void start()} busy={starting}>{tf('errors.try_again', 'Try again')}</Button>
	</div>
{:else}
	<div class="start-frame" aria-busy="true"></div>
{/if}

<style>
	.caller {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		grid-template-rows: auto 1fr auto;
		grid-template-areas: 'bar' 'content' 'places';
		min-height: 100vh;
		min-height: 100dvh;
		background: var(--bg);
		color: var(--text);
	}
	.bar {
		grid-area: bar;
		position: sticky;
		top: 0;
		z-index: var(--layer-topbar);
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-2) var(--space-4);
		min-height: var(--topbar-h);
		padding: var(--space-2) var(--page-pad);
		border-bottom: 1px solid var(--rule);
		background: var(--bg);
	}
	.brand {
		display: inline-flex;
		align-items: center;
		gap: var(--space-2);
		color: var(--text);
		font-weight: 600;
		text-decoration: none;
	}
	.brand :global(.brand-logo-mark) {
		height: 24px;
	}
	.bar-end {
		display: flex;
		align-items: center;
		gap: var(--space-2);
		margin-inline-start: auto;
	}
	.content {
		grid-area: content;
		display: flex;
		flex-direction: column;
		gap: var(--space-5);
		width: 100%;
		max-width: 720px;
		margin-inline: auto;
		padding: var(--space-5) var(--page-pad) var(--space-7);
		outline: none;
	}
	.places {
		grid-area: places;
		position: sticky;
		bottom: 0;
		z-index: var(--layer-sticky);
		display: grid;
		grid-template-columns: repeat(5, 1fr);
		border-top: 1px solid var(--rule);
		background: var(--bg);
		padding-bottom: env(safe-area-inset-bottom);
	}
	.place {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: 2px;
		min-height: 56px;
		color: var(--text-muted);
		font-size: var(--text-xs);
		text-decoration: none;
	}
	.place[aria-current='page'] {
		color: var(--accent);
		font-weight: 600;
	}
	.place:hover {
		background: var(--hover);
	}
	@media (min-width: 900px) {
		.caller {
			grid-template-columns: 200px minmax(0, 1fr);
			grid-template-rows: auto 1fr;
			grid-template-areas: 'bar bar' 'places content';
		}
		.places {
			position: sticky;
			top: var(--topbar-h);
			align-self: start;
			display: flex;
			flex-direction: column;
			border-top: 0;
			border-inline-end: 1px solid var(--rule);
			min-height: calc(100dvh - var(--topbar-h));
			padding: var(--space-3) 0;
		}
		.place {
			flex-direction: row;
			justify-content: flex-start;
			gap: var(--space-3);
			min-height: 44px;
			padding-inline: var(--space-4);
			font-size: var(--text-base);
		}
		.place[aria-current='page'] {
			background: var(--accent-tint);
		}
	}
	.start-frame {
		min-height: 100vh;
	}
	.start-error {
		display: flex;
		flex-direction: column;
		align-items: flex-start;
		gap: var(--space-3);
		max-width: var(--measure);
		padding: var(--space-7) var(--page-pad);
	}
	.start-error p {
		color: var(--danger);
	}
</style>
