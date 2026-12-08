<!--
  Phone-width top bar (<= 767 px): entry-sheet trigger on the start edge
  (with 44 px minimum touch target), search, notifications and account on
  the end edge.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import AccountMenu from './AccountMenu.svelte';
	import NotificationsMenu from './NotificationsMenu.svelte';
	import RailIcon from './RailIcon.svelte';

	interface Props {
		currentLabel: string;
		hasSheet: boolean;
		sheetOpen: boolean;
		sheetId: string;
		onopenSheet: () => void;
		onsearch: () => void;
	}

	let { currentLabel, hasSheet, sheetOpen, sheetId, onopenSheet, onsearch }: Props = $props();

	const displayLabel = $derived(currentLabel || session.serverName || session.appName);
</script>

<header class="phone-topbar">
	{#if hasSheet}
		<button
			type="button"
			class="phone-menu-trigger"
			aria-expanded={sheetOpen}
			aria-controls={sheetOpen ? sheetId : undefined}
			onclick={onopenSheet}
		>
			<RailIcon name="menu" />
			<span class="trigger-text">{displayLabel}</span>
			<span class="sr-only">, {t('ux35.open_menu')}</span>
			<RailIcon name="chevDown" size={16} />
		</button>
	{:else}
		<div class="phone-menu-static">
			<span class="trigger-text">{displayLabel}</span>
		</div>
	{/if}

	<div class="phone-topbar-actions">
		<button type="button" class="phone-icon-btn" aria-label={t('search.title')} onclick={onsearch}>
			<RailIcon name="search" />
		</button>
		<NotificationsMenu />
		<AccountMenu align="end" compact />
	</div>
</header>

<style>
	.phone-topbar {
		display: none;
	}
	@media (max-width: 767px) {
		.phone-topbar {
			--icon-btn-size: 44px;
			position: sticky;
			top: var(--viewing-banner-h, 0px);
			z-index: var(--layer-topbar);
			display: flex;
			align-items: center;
			justify-content: space-between;
			gap: 8px;
			height: var(--topbar-h);
			padding: 0 12px 0 8px;
			border-bottom: 1px solid var(--np-line);
			background: var(--np-bg);
		}
		.phone-menu-trigger,
		.phone-menu-static {
			display: inline-flex;
			align-items: center;
			gap: 8px;
			min-width: 0;
			min-height: 44px;
			padding: 0 10px 0 8px;
			border: 0;
			border-radius: 10px;
			background: transparent;
			color: var(--np-ink);
			font: inherit;
			font-size: 15px;
			font-weight: 600;
			text-align: start;
		}
		.phone-menu-trigger {
			cursor: pointer;
		}
		.trigger-text {
			overflow: hidden;
			text-overflow: ellipsis;
			white-space: nowrap;
		}
		.phone-topbar-actions {
			display: flex;
			flex: none;
			align-items: center;
			gap: 2px;
		}
		.phone-icon-btn {
			display: grid;
			place-items: center;
			width: 44px;
			height: 44px;
			padding: 0;
			border: 0;
			border-radius: 10px;
			background: transparent;
			color: var(--np-ink);
			cursor: pointer;
		}
	}
</style>
