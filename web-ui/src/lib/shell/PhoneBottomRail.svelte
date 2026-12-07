<!--
  Phone-width bottom area bar (<= 767 px): Phone, Supervisor, Admin.
  Hidden altogether when the account has only one area.
-->
<script lang="ts">
	import type { NavArea } from '#lib/api/console.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import RailIcon from './RailIcon.svelte';

	interface Props {
		areas: readonly NavArea[];
		activeAreaId: string | null;
		/** Inline mode lets the caller layout place the bar in its own grid row instead of position: fixed */
		inline?: boolean;
	}

	let { areas, activeAreaId, inline = false }: Props = $props();
</script>

{#if areas.length > 1}
	<nav
		class={['phone-bottom-rail', inline && 'is-inline']}
		style="--cols: {areas.length}"
		aria-label={t('shell.areas')}
	>
		{#each areas as area (area.id)}
			<a
				class="bottom-rail-btn"
				href={link(area.href)}
				aria-current={area.id === activeAreaId ? 'true' : undefined}
			>
				<RailIcon name={area.icon} />
				<span>{area.text}</span>
			</a>
		{/each}
	</nav>
{/if}

<style>
	.phone-bottom-rail {
		display: none;
	}
	@media (max-width: 767px) {
		.phone-bottom-rail {
			position: fixed;
			inset-inline: 0;
			bottom: 0;
			z-index: var(--layer-topbar);
			display: grid;
			grid-template-columns: repeat(var(--cols, 3), minmax(0, 1fr));
			min-height: calc(var(--bottom-nav-h) + env(safe-area-inset-bottom, 0px));
			padding: 0 8px calc(4px + env(safe-area-inset-bottom, 0px));
			border-top: 1px solid var(--np-line);
			background: var(--np-rail);
		}
		.phone-bottom-rail.is-inline {
			position: relative;
			inset-inline: auto;
			bottom: auto;
		}
		.bottom-rail-btn {
			position: relative;
			display: flex;
			flex-direction: column;
			align-items: center;
			justify-content: center;
			gap: 2px;
			min-height: 44px;
			color: var(--np-ink-2);
			font-size: 11px;
			font-weight: 500;
			line-height: 14px;
			text-decoration: none;
		}
		.bottom-rail-btn[aria-current='true'] {
			color: var(--np-ink);
			font-weight: 600;
		}
		.bottom-rail-btn[aria-current='true']::before {
			position: absolute;
			top: 0;
			width: 28px;
			height: 2px;
			background: var(--np-ink);
			content: '';
		}
	}
</style>
