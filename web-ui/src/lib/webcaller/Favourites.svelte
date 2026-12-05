<!--
  The favourites: colleagues the person chose, each with a BLF lamp that
  says in a word what the extension does (free, ringing, on a call, do not
  disturb, away, offline). Call dials them; while a call rings there, Pick
  up takes it. The lamps follow the live presence; the list of favourites
  is the web device's BLF keys on the server.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import type { PresenceEntry } from '#lib/api/presence.ts';
	import Button from '#lib/ui/Button.svelte';
	import Status from '#lib/ui/Status.svelte';
	import { lamp } from './lamp.ts';

	let {
		favourites,
		disabled,
		oncall,
		onpickup
	}: {
		favourites: readonly PresenceEntry[];
		disabled: boolean;
		oncall: (c: PresenceEntry) => void;
		onpickup: (c: PresenceEntry) => void;
	} = $props();
</script>

<ul class="favs">
	{#each favourites as c (c.extension_id)}
		{@const l = lamp(c)}
		<li class="fav">
			<div class="who">
				<span class="name">{c.name}</span>
				<span class="meta"
					><span class="mono">{c.number}</span> <Status tone={l.tone} label={t(l.key)} /></span
				>
			</div>
			{#if l.pickup}
				<Button
					size="sm"
					icon="call"
					{disabled}
					onclick={() => onpickup(c)}
					aria-label={t('webcaller.favourites.pickup_name', { name: c.name })}
					>{t('webcaller.favourites.pickup')}</Button
				>
			{:else}
				<Button
					size="sm"
					icon="call"
					{disabled}
					onclick={() => oncall(c)}
					aria-label={t('webcaller.favourites.call_name', { name: c.name })}
					>{t('webcaller.call_button')}</Button
				>
			{/if}
		</li>
	{/each}
</ul>

<style>
	.favs {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
		gap: 0 var(--space-5);
		margin: 0;
		padding: 0;
		list-style: none;
	}
	.fav {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-3);
		min-height: 56px;
		padding-block: var(--space-2);
		border-bottom: 1px solid var(--rule);
	}
	.who {
		display: flex;
		flex-direction: column;
		min-width: 0;
	}
	.name {
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.meta {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
