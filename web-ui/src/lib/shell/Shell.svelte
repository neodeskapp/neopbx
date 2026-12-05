<!--
  The console around every page: skip link, the Sign in as bar while an
  admin views the console as another account (ViewingAsBanner), sidebar (a
  drawer below 1100 px), top bar, the page in <main>, the Help panel, the
  bottom bar on phones, and once each: the search dialog, the
  accessibility panel, the idle warning, the dialog and toast hosts.
  Inside an embedded window (?embed=1) only the page.

  On every navigation: dialogs from code, menus and the drawer close. When
  the page itself changes (not just its query), focus moves to the page's
  heading, so keyboard and screen reader users start there.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import { onMount, tick } from 'svelte';
	import { afterNavigate, beforeNavigate } from '$app/navigation';
	import { page } from '$app/state';
	import { onImpersonationChange } from '#lib/api/impersonation.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { appPath } from '#lib/nav.ts';
	import { liveUpdates } from '#lib/state/live-updates.svelte.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import DialogHost from '#lib/ui/DialogHost.svelte';
	import LiveStatus from '#lib/ui/LiveStatus.svelte';
	import SkipLink from '#lib/ui/SkipLink.svelte';
	import ToastHost from '#lib/ui/ToastHost.svelte';
	import { closeDialogs } from '#lib/ui/dialogs.svelte.ts';
	import { focusables, trapTab } from '#lib/ui/focus.ts';
	import { openLayer, openLayers } from '#lib/ui/layers.ts';
	import { closePopups } from '#lib/ui/popups.svelte.ts';
	import BottomNav from './BottomNav.svelte';
	import HelpPanel from './HelpPanel.svelte';
	import IdleWarning from './IdleWarning.svelte';
	import SearchDialog from './SearchDialog.svelte';
	import Sidebar from './Sidebar.svelte';
	import Topbar from './Topbar.svelte';
	import ViewingAsBanner from './ViewingAsBanner.svelte';
	import { brandingExtras } from './api.ts';
	import { onConsoleEvents, startLiveEvents, stopLiveEvents } from './live-events.svelte.ts';
	import { bottomItems, breadcrumb, buildNavModel, pageKey } from './nav-model.ts';
	import { onConsoleEvent, startNotifications, stopNotifications } from './notifications.svelte.ts';
	import { embedded, pageInfo } from './page.svelte.ts';
	import { isSearchShortcut } from './search.ts';
	import { startGuard, stopGuard } from './session-guard.svelte.ts';
	import { viewedName, viewingTitle } from './viewing-as.ts';

	let { children }: { children: Snippet } = $props();

	const uid = $props.id();
	const sidebarId = `${uid}-sidebar`;
	const helpId = `${uid}-help`;
	const DRAWER_QUERY = '(max-width: 1099px)';

	/** Below 1100 px the sidebar is a drawer */
	let drawer = $state(typeof window !== 'undefined' && window.matchMedia(DRAWER_QUERY).matches);
	let drawerOpen = $state(false);
	let helpOpen = $state(false);
	let searchOpen = $state(false);
	let navigation = $state(0);
	const branding = $derived(session.raw ? brandingExtras(session.raw.branding) : null);
	let sidebar = $state<HTMLElement | null>(null);
	let main = $state<HTMLElement | null>(null);
	let helpButton = $state<HTMLButtonElement | null>(null);

	const key = $derived(pageKey(session.nav, appPath(page.url.pathname), page.url.searchParams));
	const model = $derived(buildNavModel(session.nav, key));
	const crumbs = $derived(breadcrumb(model, pageInfo.title));
	const bottom = $derived(bottomItems(session.nav, key));
	const pageName = $derived(pageInfo.title || model.activePage?.text || '');
	const baseTitle = $derived(pageName ? `${pageName} - ${session.appName}` : session.appName);
	// Sign in as: the tab says whose console it is, first
	const docTitle = $derived(
		session.impersonation
			? viewingTitle(t('impersonation.tab_title', { username: viewedName(session.user) }), baseTitle)
			: baseTitle
	);

	/* ── Drawer ── */

	function openDrawer() {
		if (drawer) drawerOpen = true;
	}

	function closeDrawer() {
		drawerOpen = false;
	}

	$effect(() => {
		const el = sidebar;
		if (!drawer || !drawerOpen || !el) return;
		const closed = openLayer({
			kind: 'sheet',
			element: el,
			dismiss: closeDrawer,
			replace: closeDrawer,
			blocking: () => false
		});
		const onKey = (e: KeyboardEvent) => trapTab(el, e);
		el.addEventListener('keydown', onKey);
		// The drawer slides in; focus its first stop on the next frame
		const frame = requestAnimationFrame(() => focusables(el)[0]?.focus({ preventScroll: true }));
		document.body.style.overflow = 'hidden';
		return () => {
			cancelAnimationFrame(frame);
			el.removeEventListener('keydown', onKey);
			document.body.style.overflow = '';
			closed();
		};
	});

	$effect(() => {
		if (!drawer) drawerOpen = false;
	});

	/* ── Navigation ── */

	beforeNavigate(({ from, to }) => {
		if (to && from && to.url.pathname !== from.url.pathname) pageInfo.title = null;
	});

	afterNavigate(({ from, to, type }) => {
		closeDialogs();
		closePopups();
		drawerOpen = false;
		navigation++;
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

	/* ── Start: real-time data, session watch ── */

	onMount(() => {
		const mq = window.matchMedia(DRAWER_QUERY);
		const onMq = () => {
			drawer = mq.matches;
		};
		mq.addEventListener('change', onMq);

		startGuard(session.raw?.session_policy);
		const cleanups: (() => void)[] = [() => mq.removeEventListener('change', onMq), stopGuard];
		// Another tab started or stopped Sign in as: the cookies changed for this one too
		cleanups.push(onImpersonationChange(() => location.reload()));
		if (!embedded) {
			startNotifications();
			startLiveEvents();
			cleanups.push(stopNotifications, stopLiveEvents, onConsoleEvents(onConsoleEvent));
		}
		return () => cleanups.forEach((fn) => fn());
	});

	/* ── Keys and gestures ── */

	function onkeydown(e: KeyboardEvent) {
		if (embedded || !isSearchShortcut(e)) return;
		e.preventDefault();
		searchOpen = true;
	}

	let touchX = 0;
	let touchFromEdge = false;
	function ontouchstart(e: TouchEvent) {
		const x = e.touches[0]?.clientX ?? 0;
		touchX = x;
		const rtl = document.documentElement.dir === 'rtl';
		touchFromEdge = rtl ? window.innerWidth - x < 40 : x < 40;
	}
	function ontouchend(e: TouchEvent) {
		if (!drawer || !window.matchMedia('(pointer: coarse)').matches) return;
		const rtl = document.documentElement.dir === 'rtl';
		const raw = (e.changedTouches[0]?.clientX ?? touchX) - touchX;
		const dx = rtl ? -raw : raw;
		if (dx > 80 && touchFromEdge && !drawerOpen) openDrawer();
		else if (dx < -80 && drawerOpen) closeDrawer();
	}
</script>

<svelte:head
	><title>{docTitle}</title>{#if session.raw?.branding.app_description}<meta
			name="description"
			content={session.raw.branding.app_description}
		/>{/if}</svelte:head
>
<svelte:document {onkeydown} {ontouchstart} {ontouchend} />

{#if embedded}
	<main bind:this={main} id="main-content" class="main-content is-embedded" tabindex="-1">
		{@render children()}
	</main>
{:else}
	<SkipLink />
	{#if session.impersonation}<ViewingAsBanner />{/if}
	<div class="shell">
		<Sidebar
			bind:element={sidebar}
			id={sidebarId}
			{model}
			{drawer}
			open={drawerOpen}
			onlinkclick={closeDrawer}
			onhelp={() => {
				closeDrawer();
				helpOpen = true;
			}}
			{branding}
			{navigation}
		/>
		{#if drawer && drawerOpen}
			<!-- A click on the dimmed page closes the drawer; Escape does it for the keyboard -->
			<div class="drawer-overlay" aria-hidden="true" onclick={closeDrawer}></div>
		{/if}
		<div class="shell-main" inert={drawer && drawerOpen}>
			<Topbar
				{crumbs}
				{drawer}
				{drawerOpen}
				{sidebarId}
				{helpOpen}
				{helpId}
				bind:helpButton
				ondrawer={() => (drawerOpen ? closeDrawer() : openDrawer())}
				onsearch={() => (searchOpen = true)}
				onhelp={() => (helpOpen = !helpOpen)}
			/>
			<div class="shell-body">
				<main bind:this={main} id="main-content" class="main-content" tabindex="-1">
					<!-- Live updates paused on a page without its own "Last updated" line: Refresh here -->
					{#if liveUpdates.paused && liveUpdates.active > 0 && liveUpdates.lines === 0}<LiveStatus
							fallback
						/>{/if}
					{@render children()}
				</main>
				<HelpPanel bind:open={helpOpen} docked={!drawer} id={helpId} opener={helpButton} />
			</div>
		</div>
		<BottomNav items={bottom} drawerId={sidebarId} {drawerOpen} onmore={openDrawer} />
	</div>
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
		padding: var(--page-pad);
		padding-bottom: var(--space-7);
	}
	.main-content:focus {
		outline: none;
	}
	/* The heading takes focus after a page change only to start reading there; it is not a control */
	.main-content :global(h1[tabindex='-1']:focus) {
		outline: none;
	}
	.main-content.is-embedded {
		display: block;
		padding: var(--space-4);
	}
	.drawer-overlay {
		position: fixed;
		inset: 0;
		z-index: 55;
		background: rgba(0, 0, 0, 0.35);
	}
	@media (max-width: 767px) {
		.main-content {
			padding-bottom: calc(72px + env(safe-area-inset-bottom, 0px));
		}
	}
</style>
