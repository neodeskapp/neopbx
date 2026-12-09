<!--
  Flat entry list for the active area (196 px on desktop, hidden on phones
  where PhoneNavSheet opens from the top bar). No collapsible groups, no
  chevrons, no "show more" and no entry icons. When the account has only
  one area (no far-left rail), Help and the Account menu sit at the bottom
  of this column so single-area users keep full access to them.
-->
<script lang="ts">
	import type { NavArea } from '#lib/api/console.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { homeBadge } from '#lib/state/home-badge.svelte.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import AccountMenu from './AccountMenu.svelte';
	import RailIcon from './RailIcon.svelte';

	interface Props {
		area: NavArea | null;
		activeEntryId: string | null;
		showRail: boolean;
		helpOpen: boolean;
		helpId: string;
		helpButton?: HTMLButtonElement | null;
		onhelp: () => void;
	}

	let {
		area,
		activeEntryId,
		showRail,
		helpOpen,
		helpId,
		helpButton = $bindable(null),
		onhelp
	}: Props = $props();

	const siteName = $derived(session.serverName || session.appName);
</script>

{#if area}
	<aside class="area-nav">
		<div class="area-nav-head">
			<span class="site-name" title={siteName}>{siteName}</span>
		</div>

		<nav class="area-list" aria-label={area.text}>
			{#each area.entries as entry (entry.id)}
				<a
					class="nav-entry"
					href={link(entry.href)}
					aria-current={entry.id === activeEntryId ? 'page' : undefined}
					data-badge={area.id === 'admin' && entry.href === '/admin' && homeBadge.count > 0
						? formatNumber(homeBadge.count)
						: undefined}
				>
					<span class="nav-entry-label">{entry.text}</span>
				</a>
			{/each}
		</nav>

		{#if !showRail}
			<div class="area-nav-foot">
				<button
					bind:this={helpButton}
					type="button"
					class="foot-icon-btn"
					aria-label={t('nav.help')}
					title={t('nav.help')}
					aria-haspopup="dialog"
					aria-expanded={helpOpen}
					aria-controls={helpOpen ? helpId : undefined}
					onclick={onhelp}
				>
					<RailIcon name="help" />
				</button>
				<AccountMenu placement="side" />
			</div>
		{/if}
	</aside>
{/if}

<style>
	.area-nav {
		position: sticky;
		top: var(--viewing-banner-h, 0px);
		display: flex;
		flex: none;
		flex-direction: column;
		width: var(--nav-w);
		height: calc(100vh - var(--viewing-banner-h, 0px));
		height: calc(100dvh - var(--viewing-banner-h, 0px));
		border-inline-end: 1px solid var(--np-line);
		background: var(--np-bg);
	}
	.area-nav-head {
		display: flex;
		flex: none;
		align-items: center;
		height: var(--topbar-h);
		padding: 0 18px;
		border-bottom: 1px solid var(--np-line);
	}
	.site-name {
		overflow: hidden;
		color: var(--np-ink);
		font-size: 14px;
		font-weight: 600;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.area-list {
		display: flex;
		flex: 1;
		flex-direction: column;
		gap: 2px;
		min-height: 0;
		padding: 14px 10px;
		overflow-y: auto;
	}
	.nav-entry {
		display: flex;
		align-items: center;
		justify-content: space-between;
		min-height: 38px;
		padding: 0 10px;
		border-radius: var(--np-radius-s);
		color: var(--np-ink-2);
		font-size: 14px;
		font-weight: 450;
		text-decoration: none;
		transition:
			background-color var(--np-motion-fill),
			color var(--np-motion-fill);
	}
	.nav-entry-label {
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.nav-entry[data-badge]::after {
		content: attr(data-badge);
		content: attr(data-badge) / '';
		flex: none;
		min-width: 18px;
		font-size: 12px;
		font-weight: 600;
		font-variant-numeric: var(--np-numbers);
		text-align: end;
		color: var(--np-amber);
	}
	.nav-entry[aria-current='page'] {
		background: var(--np-fill);
		color: var(--np-ink);
		font-weight: 600;
	}
	@media (forced-colors: active) {
		.nav-entry[aria-current='page'] {
			outline: 2px solid Highlight;
			outline-offset: -2px;
		}
	}
	.area-nav-foot {
		display: flex;
		flex: none;
		align-items: center;
		justify-content: space-between;
		gap: 8px;
		padding: 10px 12px;
		border-top: 1px solid var(--np-line);
	}
	.foot-icon-btn {
		display: grid;
		place-items: center;
		width: 38px;
		height: 38px;
		padding: 0;
		border: 0;
		border-radius: 10px;
		background: transparent;
		color: var(--np-ink-2);
		cursor: pointer;
	}
	@media (hover: hover) {
		.nav-entry:not([aria-current='page']):hover,
		.foot-icon-btn:hover {
			background: var(--np-hover);
			color: var(--np-ink);
		}
	}
	@media (max-width: 767px) {
		.area-nav {
			display: none;
		}
	}
</style>
