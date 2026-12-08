<!--
  Desktop workspace top bar (56 px, hidden on phone widths where PhoneTopbar
  renders instead): global search trigger (Ctrl+K / Cmd+K / /) on the start
  edge and Notifications on the end edge. Help and Account live on the rail
  bottom so this strip stays calm and uncluttered.
-->
<script lang="ts">
	import { i18n, t, tf } from '#lib/i18n/i18n.svelte.ts';
	import NotificationsMenu from './NotificationsMenu.svelte';
	import RailIcon from './RailIcon.svelte';
	import { shortcutHint } from './search.ts';

	interface Props {
		onsearch: () => void;
	}

	let { onsearch }: Props = $props();

	const isMac =
		typeof navigator !== 'undefined' && /Mac|iP(hone|ad|od)/.test(navigator.platform || navigator.userAgent);
	const kbdParts = $derived(shortcutHint(i18n.lang, isMac).split(' '));
</script>

<header class="topbar">
	<button
		type="button"
		class="search-trigger"
		aria-haspopup="dialog"
		aria-keyshortcuts="Control+K Meta+K /"
		onclick={onsearch}
	>
		<RailIcon name="search" size={16} />
		<span class="search-label">{tf('search.placeholder', t('search.title'))}</span>
		<span class="search-keys" aria-hidden="true">
			{#each kbdParts as part (part)}
				<kbd>{part}</kbd>
			{/each}
		</span>
	</button>

	<div class="topbar-right">
		<NotificationsMenu />
	</div>
</header>

<style>
	.topbar {
		--icon-btn-size: var(--control-h);
		position: sticky;
		top: var(--viewing-banner-h, 0px);
		z-index: var(--layer-topbar);
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 16px;
		height: var(--topbar-h);
		min-width: 0;
		padding-inline: 44px;
		border-bottom: 1px solid var(--np-line);
		background: var(--np-bg);
	}
	.search-trigger {
		display: flex;
		align-items: center;
		gap: 10px;
		width: 360px;
		max-width: 100%;
		height: 36px;
		padding: 0 10px 0 12px;
		border: 1px solid var(--np-line-strong);
		border-radius: 10px;
		background: var(--np-bg);
		color: var(--np-ink-2);
		font: inherit;
		font-size: 13px;
		text-align: start;
		cursor: pointer;
		transition: background-color var(--np-motion-fill);
	}
	.search-label {
		flex: 1;
		min-width: 0;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.search-keys {
		display: inline-flex;
		flex: none;
		gap: 4px;
	}
	.search-keys kbd {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 20px;
		height: 20px;
		padding: 0 5px;
		border: 1px solid var(--np-line-strong);
		border-bottom-width: 2px;
		border-radius: 5px;
		background: var(--np-bg);
		color: var(--np-ink-2);
		font-family: var(--np-font-text);
		font-size: 11px;
		font-weight: 500;
		line-height: 1;
	}
	.topbar-right {
		display: flex;
		flex: none;
		align-items: center;
		gap: 8px;
	}
	@media (hover: hover) {
		.search-trigger:hover {
			background: var(--np-hover);
		}
	}
	@media (pointer: coarse) {
		.search-keys {
			display: none;
		}
	}
	@media (max-width: 1099px) {
		.topbar {
			padding-inline: 24px;
		}
	}
	@media (max-width: 767px) {
		.topbar {
			display: none;
		}
	}
</style>
