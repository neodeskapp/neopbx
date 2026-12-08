<!--
  The Rail console shell around every console page: skip link, optional Sign
  in as banner (ViewingAsBanner), far-left area rail (hidden when only one
  area), flat entry list beside it, workspace top bar with global search,
  page content in <main>, Help drawer, phone top bar + bottom entry sheet +
  bottom area rail on narrow screens, plus once each: SearchDialog,
  IdleWarning, DialogHost and ToastHost. Inside ?embed=1 only the page.

  On every navigation: dialogs from code, menus and the mobile sheet close.
  When the page itself changes (not just its query), focus moves to the
  page's h1 so keyboard and screen reader users start there.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import { onMount, tick, untrack } from 'svelte';
	import { afterNavigate, beforeNavigate } from '$app/navigation';
	import { page } from '$app/state';
	import { onImpersonationChange } from '#lib/api/impersonation.ts';
	import { changesHomeAttention } from '#lib/home/home.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { appPath } from '#lib/nav.ts';
	import { homeBadge, refreshHomeBadge } from '#lib/state/home-badge.svelte.ts';
	import { liveUpdates } from '#lib/state/live-updates.svelte.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import DialogHost from '#lib/ui/DialogHost.svelte';
	import LiveStatus from '#lib/ui/LiveStatus.svelte';
	import SkipLink from '#lib/ui/SkipLink.svelte';
	import ToastHost from '#lib/ui/ToastHost.svelte';
	import { closeDialogs } from '#lib/ui/dialogs.svelte.ts';
	import { openLayers } from '#lib/ui/layers.ts';
	import { closePopups } from '#lib/ui/popups.svelte.ts';
	import AreaNav from './AreaNav.svelte';
	import HelpPanel from './HelpPanel.svelte';
	import IdleWarning from './IdleWarning.svelte';
	import PhoneBottomRail from './PhoneBottomRail.svelte';
	import PhoneNavSheet from './PhoneNavSheet.svelte';
	import PhoneTopbar from './PhoneTopbar.svelte';
	import Rail from './Rail.svelte';
	import SearchDialog from './SearchDialog.svelte';
	import Topbar from './Topbar.svelte';
	import ViewingAsBanner from './ViewingAsBanner.svelte';
	import { onConsoleEvents, startLiveEvents, stopLiveEvents } from './live-events.svelte.ts';
	import { activeAreaFor, findNavMatch, hasRail } from './nav-model.ts';
	import { onConsoleEvent, startNotifications, stopNotifications } from './notifications.svelte.ts';
	import { embedded, pageInfo } from './page.svelte.ts';
	import { isSearchShortcut } from './search.ts';
	import { startGuard, stopGuard } from './session-guard.svelte.ts';
	import { viewedName, viewingTitle } from './viewing-as.ts';

	let { children }: { children: Snippet } = $props();

	const uid = $props.id();
	const sheetId = `${uid}-sheet`;
	const helpId = `${uid}-help`;
	const PHONE_QUERY = '(max-width: 767px)';
	const COMPACT_QUERY = '(max-width: 1099px)';

	let phone = $state(typeof window !== 'undefined' && window.matchMedia(PHONE_QUERY).matches);
	let compact = $state(typeof window !== 'undefined' && window.matchMedia(COMPACT_QUERY).matches);
	let sheetOpen = $state(false);
	let helpOpen = $state(false);
	let searchOpen = $state(false);
	let main = $state<HTMLElement | null>(null);
	let railHelpBtn = $state<HTMLButtonElement | null>(null);
	let areaHelpBtn = $state<HTMLButtonElement | null>(null);

	const match = $derived(findNavMatch(session.nav, appPath(page.url.pathname), page.url.searchParams));
	const showRail = $derived(hasRail(session.nav));
	const helpButton = $derived(showRail ? railHelpBtn : areaHelpBtn);
	const shownArea = $derived(activeAreaFor(session.nav, match));
	const currentLabel = $derived(match.entry?.text || pageInfo.title || shownArea?.text || '');
	const pageName = $derived(pageInfo.title || match.tab?.text || match.entry?.text || '');
	const baseTitle = $derived(pageName ? `${pageName} - ${session.appName}` : session.appName);
	// Sign in as: the tab says whose console it is, first
	const docTitle = $derived(
		session.impersonation
			? viewingTitle(t('impersonation.tab_title', { username: viewedName(session.user) }), baseTitle)
			: baseTitle
	);

	$effect(() => {
		if (!phone) sheetOpen = false;
	});

	const inAdminArea = $derived(!embedded && shownArea?.id === 'admin');
	const onAdminHome = $derived(appPath(page.url.pathname) === '/admin');

	$effect(() => {
		if (!inAdminArea || onAdminHome) return;
		let badgeTimer: ReturnType<typeof setTimeout> | undefined;
		if (!homeBadge.loaded) {
			untrack(() => void refreshHomeBadge());
		}
		const off = onConsoleEvents((e) => {
			if (liveUpdates.paused || !changesHomeAttention(e.type) || badgeTimer !== undefined) return;
			badgeTimer = setTimeout(() => {
				badgeTimer = undefined;
				void refreshHomeBadge();
			}, 500);
		});
		return () => {
			off();
			clearTimeout(badgeTimer);
		};
	});

	beforeNavigate(({ from, to }) => {
		if (to && from && to.url.pathname !== from.url.pathname) pageInfo.title = null;
	});

	afterNavigate(({ from, to, type }) => {
		closeDialogs();
		closePopups();
		sheetOpen = false;
		if (type === 'enter' || !from || !to || from.url.pathname === to.url.pathname) return;
		void tick().then(() => {
			// A sheet or dialog the new page opened keeps the focus
			if (openLayers() > 0) return;
			const heading = main?.querySelector<HTMLElement>('h1');
			const target = heading ?? main;
			if (!target) return;
			if (target === heading && !heading.hasAttribute('tabindex')) heading.setAttribute('tabindex', '-1');
			target.focus({ preventScroll: true });
		});
	});

	onMount(() => {
		const mqPhone = window.matchMedia(PHONE_QUERY);
		const mqCompact = window.matchMedia(COMPACT_QUERY);
		const onPhone = () => (phone = mqPhone.matches);
		const onCompact = () => (compact = mqCompact.matches);
		mqPhone.addEventListener('change', onPhone);
		mqCompact.addEventListener('change', onCompact);

		startGuard(session.raw?.session_policy);
		const cleanups: (() => void)[] = [
			() => mqPhone.removeEventListener('change', onPhone),
			() => mqCompact.removeEventListener('change', onCompact),
			stopGuard
		];
		cleanups.push(onImpersonationChange(() => location.reload()));
		if (!embedded) {
			startNotifications();
			startLiveEvents();
			cleanups.push(stopNotifications, stopLiveEvents, onConsoleEvents(onConsoleEvent));
		}
		return () => cleanups.forEach((fn) => fn());
	});

	function onkeydown(e: KeyboardEvent) {
		if (embedded || !isSearchShortcut(e)) return;
		e.preventDefault();
		searchOpen = true;
	}
</script>

<svelte:head
	><title>{docTitle}</title>{#if session.raw?.branding.app_description}<meta
			name="description"
			content={session.raw.branding.app_description}
		/>{/if}</svelte:head
>
<svelte:document {onkeydown} />

{#if embedded}
	<main bind:this={main} id="main-content" class="main-content is-embedded" tabindex="-1">
		{@render children()}
	</main>
{:else}
	<SkipLink />
	{#if session.impersonation}<ViewingAsBanner />{/if}
	<div class={['shell', !showRail && 'single-area']}>
		{#if showRail}
			<Rail
				areas={session.nav}
				activeAreaId={match.area?.id ?? null}
				{helpOpen}
				{helpId}
				bind:helpButton={railHelpBtn}
				onhelp={() => (helpOpen = !helpOpen)}
			/>
		{/if}
		<AreaNav
			area={shownArea}
			activeEntryId={match.entry?.id ?? null}
			{showRail}
			{helpOpen}
			{helpId}
			bind:helpButton={areaHelpBtn}
			onhelp={() => (helpOpen = !helpOpen)}
		/>
		<div class="shell-main">
			<Topbar onsearch={() => (searchOpen = true)} />
			<PhoneTopbar
				{currentLabel}
				hasSheet={!!shownArea && shownArea.entries.length > 0}
				{sheetOpen}
				{sheetId}
				onopenSheet={() => (sheetOpen = true)}
				onsearch={() => (searchOpen = true)}
			/>
			<div class="shell-body">
				<main bind:this={main} id="main-content" class="main-content" tabindex="-1">
					{#if liveUpdates.paused && liveUpdates.active > 0 && liveUpdates.lines === 0}<LiveStatus
							fallback
						/>{/if}
					{@render children()}
				</main>
				<HelpPanel bind:open={helpOpen} docked={!compact} id={helpId} opener={helpButton} />
			</div>
		</div>
		<PhoneBottomRail areas={session.nav} activeAreaId={match.area?.id ?? null} />
	</div>
	<PhoneNavSheet
		bind:open={sheetOpen}
		id={sheetId}
		area={shownArea}
		activeEntryId={match.entry?.id ?? null}
		onhelp={() => (helpOpen = true)}
	/>
	<SearchDialog bind:open={searchOpen} />
{/if}
<IdleWarning />
<DialogHost />
<ToastHost />

<style>
	.shell {
		display: flex;
		min-height: 100vh;
		min-height: 100dvh;
		background: var(--bg);
		color: var(--text);
	}
	.shell-main {
		display: flex;
		flex: 1;
		flex-direction: column;
		min-width: 0;
	}
	.shell-body {
		display: flex;
		flex: 1;
		min-height: 0;
	}
	.main-content {
		flex: 1;
		min-width: 0;
		padding: 24px 44px 48px;
	}
	.main-content:focus {
		outline: none;
	}
	.main-content :global(h1[tabindex='-1']:focus) {
		outline: none;
	}
	.main-content.is-embedded {
		display: block;
		padding: var(--space-4);
	}
	@media (max-width: 1099px) {
		.main-content {
			padding: 20px 24px 48px;
		}
	}
	@media (max-width: 767px) {
		.main-content {
			padding: 18px 16px calc(var(--bottom-nav-h) + 32px + env(safe-area-inset-bottom, 0px));
		}
		.shell.single-area .main-content {
			padding-bottom: 32px;
		}
	}
</style>
