<!--
  Phone-width bottom sheet holding the active area's flat entry list plus
  Help (matching design/console Rail .sheet-bottom). Trap Tab, Escape and
  scrim clicks close cleanly and restore focus.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { NavArea } from '#lib/api/console.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { focusables, trapTab } from '#lib/ui/focus.ts';
	import { openLayer } from '#lib/ui/layers.ts';
	import { portal } from '#lib/ui/portal.ts';
	import RailIcon from './RailIcon.svelte';

	interface Props {
		open?: boolean;
		id: string;
		area: NavArea | null;
		activeEntryId: string | null;
		onhelp: () => void;
	}

	let { open = $bindable(false), id, area, activeEntryId, onhelp }: Props = $props();

	let sheet = $state<HTMLElement | null>(null);

	function close() {
		open = false;
	}

	$effect(() => {
		const el = sheet;
		if (!open || !el) return;
		return untrack(() => {
			const closed = openLayer({
				kind: 'sheet',
				element: el,
				dismiss: close,
				replace: close,
				blocking: () => false
			});
			const onKey = (e: KeyboardEvent) => trapTab(el, e);
			el.addEventListener('keydown', onKey);
			const frame = requestAnimationFrame(() => focusables(el)[0]?.focus({ preventScroll: true }));
			document.body.style.overflow = 'hidden';
			return () => {
				cancelAnimationFrame(frame);
				el.removeEventListener('keydown', onKey);
				document.body.style.overflow = '';
				closed();
			};
		});
	});
</script>

{#if open && area}
	<div class="sheet-layer" {@attach portal}>
		<div class="scrim" aria-hidden="true" onclick={close}></div>
		<div
			bind:this={sheet}
			{id}
			class="sheet-bottom"
			role="dialog"
			aria-modal="true"
			aria-label={area.text}
			tabindex="-1"
		>
			<div class="sheet-grabber" aria-hidden="true"></div>
			<div class="sheet-head">
				<h2>{area.text}</h2>
				<button type="button" class="sheet-close" aria-label={t('common.close')} onclick={close}>
					<RailIcon name="close" />
				</button>
			</div>
			<nav class="sheet-list" aria-label={area.text}>
				{#each area.entries as entry (entry.id)}
					<a
						class="sheet-nav-item"
						href={link(entry.href)}
						aria-current={entry.id === activeEntryId ? 'page' : undefined}
						onclick={close}
					>
						<span>{entry.text}</span>
					</a>
				{/each}
				<div class="sheet-sep" aria-hidden="true"></div>
				<button
					type="button"
					class="sheet-nav-item sheet-action"
					onclick={() => {
						close();
						onhelp();
					}}
				>
					<span>{t('nav.help')}</span>
					<RailIcon name="help" size={18} />
				</button>
			</nav>
		</div>
	</div>
{/if}

<style>
	.sheet-layer {
		position: fixed;
		inset: 0;
		z-index: var(--layer-dialog);
	}
	.scrim {
		position: fixed;
		inset: 0;
		background: var(--np-scrim);
	}
	.sheet-bottom {
		position: fixed;
		inset-inline: 0;
		bottom: 0;
		display: flex;
		flex-direction: column;
		max-height: 84dvh;
		padding-bottom: env(safe-area-inset-bottom, 0px);
		border-radius: 18px 18px 0 0;
		background: var(--np-raised);
		box-shadow: var(--np-shadow);
		color: var(--np-ink);
	}
	.sheet-grabber {
		flex: none;
		width: 36px;
		height: 4px;
		margin: 10px auto 4px;
		border-radius: 2px;
		background: var(--np-line-strong);
	}
	.sheet-head {
		display: flex;
		flex: none;
		align-items: center;
		justify-content: space-between;
		padding: 6px 12px 12px 20px;
		border-bottom: 1px solid var(--np-line);
	}
	.sheet-head h2 {
		font-family: var(--np-font-display);
		font-size: 18px;
		font-weight: 500;
		line-height: 24px;
	}
	.sheet-close {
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
	.sheet-list {
		display: flex;
		flex-direction: column;
		gap: 2px;
		padding: 8px 12px 20px;
		overflow-y: auto;
	}
	.sheet-nav-item {
		display: flex;
		align-items: center;
		justify-content: space-between;
		width: 100%;
		min-height: 46px;
		padding: 0 12px;
		border: 0;
		border-radius: 10px;
		background: transparent;
		color: var(--np-ink-2);
		font: inherit;
		font-size: 15px;
		text-align: start;
		text-decoration: none;
		cursor: pointer;
	}
	.sheet-nav-item[aria-current='page'] {
		background: var(--np-fill);
		color: var(--np-ink);
		font-weight: 600;
	}
	.sheet-sep {
		height: 1px;
		margin: 6px 4px;
		background: var(--np-line);
	}
</style>
