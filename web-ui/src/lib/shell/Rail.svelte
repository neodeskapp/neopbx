<!--
  Far-left vertical area rail (76 px on desktop, hidden when the signed-in
  account has only one area or on phone widths where PhoneBottomRail takes
  its place). Holds the brand mark, up to three area links (Phone,
  Supervisor, Admin), Help and the account menu at the bottom.
-->
<script lang="ts">
	import type { NavArea } from '#lib/api/console.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import { theme } from '#lib/state/theme.svelte.ts';
	import AccountMenu from './AccountMenu.svelte';
	import BrandLogo from './BrandLogo.svelte';
	import RailIcon from './RailIcon.svelte';
	import { defaultHref } from './nav-model.ts';
	import { logoAddress, logoPicture } from './logo.ts';

	interface Props {
		areas: readonly NavArea[];
		activeAreaId: string | null;
		helpOpen: boolean;
		helpId: string;
		helpButton?: HTMLButtonElement | null;
		onhelp: () => void;
	}

	let {
		areas,
		activeAreaId,
		helpOpen,
		helpId,
		helpButton = $bindable(null),
		onhelp
	}: Props = $props();

	const homeHref = $derived(defaultHref(areas));
	const customLogo = $derived.by(() => {
		const b = session.raw?.branding;
		if (!b) return '';
		const own = logoAddress(b.logo_url);
		return own ? logoPicture(own, b.logo_dark_url, theme.shown === 'dark') : '';
	});
</script>

{#if areas.length > 1}
	<aside class="rail">
		<a class="rail-brand" href={link(homeHref)} title={session.appName} aria-label={session.appName}>
			{#if customLogo}
				<img class="rail-custom-logo" src={customLogo} alt="" />
			{:else}
				<BrandLogo mark name={session.appName} />
			{/if}
		</a>

		<nav class="rail-areas" aria-label={t('shell.areas')}>
			{#each areas as area (area.id)}
				<a
					class="rail-item"
					href={link(area.href)}
					aria-current={area.id === activeAreaId ? 'true' : undefined}
				>
					<RailIcon name={area.icon} />
					<span class="rail-label">{area.text}</span>
				</a>
			{/each}
		</nav>

		<div class="rail-foot">
			<button
				bind:this={helpButton}
				type="button"
				class="rail-icon-btn"
				aria-label={t('nav.help')}
				title={t('nav.help')}
				aria-haspopup="dialog"
				aria-expanded={helpOpen}
				aria-controls={helpOpen ? helpId : undefined}
				onclick={onhelp}
			>
				<RailIcon name="help" />
			</button>
			<AccountMenu placement="side" rail />
		</div>
	</aside>
{/if}

<style>
	.rail {
		position: sticky;
		top: var(--viewing-banner-h, 0px);
		z-index: 2;
		display: flex;
		flex: none;
		flex-direction: column;
		align-items: center;
		width: var(--rail-w);
		height: calc(100vh - var(--viewing-banner-h, 0px));
		height: calc(100dvh - var(--viewing-banner-h, 0px));
		padding: 0 6px 14px;
		border-inline-end: 1px solid var(--np-line);
		background: var(--np-rail);
	}
	.rail-brand {
		display: grid;
		flex: none;
		place-items: center;
		width: 100%;
		height: var(--topbar-h);
		color: var(--np-ink);
		text-decoration: none;
	}
	.rail-brand :global(.brand-logo-mark),
	.rail-custom-logo {
		width: 28px;
		height: 28px;
		object-fit: contain;
	}
	.rail-areas {
		display: flex;
		flex-direction: column;
		gap: 6px;
		width: 100%;
		padding-top: 8px;
	}
	.rail-item {
		position: relative;
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: 4px;
		width: 100%;
		min-height: 54px;
		padding: 6px 2px;
		border-radius: 10px;
		color: var(--np-ink-2);
		font-size: 11px;
		font-weight: 500;
		line-height: 14px;
		text-align: center;
		text-decoration: none;
		transition:
			background-color var(--np-motion-fill),
			color var(--np-motion-fill);
	}
	.rail-label {
		max-width: 100%;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.rail-item[aria-current='true'] {
		background: var(--np-bg);
		box-shadow: inset 0 0 0 1px var(--np-line);
		color: var(--np-ink);
		font-weight: 600;
	}
	.rail-item[aria-current='true']::before {
		position: absolute;
		inset-inline-start: -6px;
		top: 13px;
		bottom: 13px;
		width: 3px;
		border-start-end-radius: 2px;
		border-end-end-radius: 2px;
		background: var(--np-ink);
		content: '';
	}
	.rail-foot {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 8px;
		width: 100%;
		margin-top: auto;
	}
	.rail-icon-btn {
		display: grid;
		place-items: center;
		width: 40px;
		height: 40px;
		padding: 0;
		border: 0;
		border-radius: 10px;
		background: transparent;
		color: var(--np-ink-2);
		cursor: pointer;
		transition:
			background-color var(--np-motion-fill),
			color var(--np-motion-fill);
	}
	.rail-icon-btn[aria-expanded='true'] {
		background: var(--np-bg);
		box-shadow: inset 0 0 0 1px var(--np-line);
		color: var(--np-ink);
	}
	@media (hover: hover) {
		.rail-item:not([aria-current='true']):hover,
		.rail-icon-btn:hover {
			background: var(--np-hover);
			color: var(--np-ink);
		}
	}
	@media (max-width: 767px) {
		.rail {
			display: none;
		}
	}
</style>
