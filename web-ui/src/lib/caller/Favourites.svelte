<!--
  The favourites of the team with their presence and a call button each:
  the desktop's side column when no call is up and nothing is chosen. The
  call buttons are outlined, because the dial pad's Call is the lime one.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import Avatar from './Avatar.svelte';
	import Glyph from './Glyph.svelte';
	import { presenceOf } from './people.ts';
	import PresenceMark from './PresenceMark.svelte';
	import { ui, upCalls } from './ui.svelte.ts';

	const busy = $derived(
		caller.phone?.snapshot.registration !== 'registered' || upCalls(caller.phone?.snapshot ?? null).length > 0
	);
</script>

<section class="np-favourites" aria-labelledby="np-favs-title">
	<h2 class="label" id="np-favs-title">{t('webcaller.favourites.title')}</h2>
	{#if caller.favourites.length}
		<div class="rows">
			{#each caller.favourites as c (c.extension_id)}
				{@const p = presenceOf(c)}
				<div class="fav">
					<button
						type="button"
						class="who"
						onclick={() => (ui.selected = { kind: 'person', extensionId: c.extension_id })}
					>
						<Avatar name={c.name} number={c.number} />
						<span class="copy"
							><strong>{c.name}</strong><span><PresenceMark mark={p.mark} label={t(p.key)} /></span></span
						>
					</button>
					<button
						type="button"
						class="call"
						aria-label={t('webcaller.favourites.call_name', { name: c.name })}
						disabled={busy}
						onclick={() => void ui.dial(c.number)}><Glyph name="call" /></button
					>
				</div>
			{/each}
		</div>
	{:else}
		<p class="quiet">
			{t('webcaller.favourites.empty')} <a href={link('/phone/team')}>{t('caller.team.choose_favourites')}</a>
		</p>
	{/if}
</section>

<style>
	.np-favourites {
		padding: 0 var(--np-space-5) var(--np-space-5);
	}
	.label {
		margin: 0;
		padding: var(--np-space-6) var(--np-space-1) var(--np-space-2);
		color: var(--np-ink-2);
		font-size: var(--np-size-1);
		font-weight: 500;
		line-height: var(--np-line-1);
	}
	.rows {
		border-top: 1px solid var(--np-line);
	}
	.fav {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto;
		align-items: center;
		gap: var(--np-space-2);
		border-bottom: 1px solid var(--np-line);
	}
	.who {
		display: grid;
		grid-template-columns: var(--np-avatar-row) minmax(0, 1fr);
		align-items: center;
		gap: var(--np-space-3);
		min-height: var(--np-row);
		padding: var(--np-space-2) var(--np-space-1);
		border: 0;
		background: none;
		color: var(--np-ink);
		font: inherit;
		text-align: start;
		cursor: pointer;
	}
	.copy {
		display: grid;
		min-width: 0;
	}
	.copy strong {
		overflow: hidden;
		font-size: var(--np-size-3);
		font-weight: 500;
		line-height: var(--np-line-3);
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.copy span {
		color: var(--np-ink-2);
	}
	.call {
		display: inline-grid;
		place-items: center;
		width: var(--np-touch);
		height: var(--np-touch);
		padding: 0;
		border: 0;
		border-radius: 50%;
		/* A filled disc without a frame: it starts a call */
		background: color-mix(in srgb, var(--np-ink) 8%, var(--np-bg));
		color: var(--np-ink);
		cursor: pointer;
	}
	.call:disabled {
		color: var(--np-ink-3);
		cursor: default;
	}
	.who:focus-visible,
	.call:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	.quiet {
		margin: 0;
		padding: var(--np-space-4) 0;
		color: var(--np-ink-2);
	}
	.quiet a {
		color: var(--np-ink);
	}
	@media (hover: hover) {
		.who:hover {
			background: var(--np-hover);
		}
		.call:not(:disabled):hover {
			background: color-mix(in srgb, var(--np-ink) 14%, var(--np-bg));
		}
	}
</style>
