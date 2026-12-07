<!--
  The team: a search field and a switch for favourites only, then the
  favourites and everyone else, each a row with the initials, the name,
  the extension and the presence. A row opens the person. The phonebook
  sits under the search as one quiet row.
-->
<script lang="ts">
	import type { PresenceEntry } from '#lib/api/presence.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import Avatar from './Avatar.svelte';
	import Glyph from './Glyph.svelte';
	import LineRow from './LineRow.svelte';
	import ListState from './ListState.svelte';
	import { presenceOf } from './people.ts';
	import PersonDetail from './PersonDetail.svelte';
	import PresenceMark from './PresenceMark.svelte';
	import Row from './Row.svelte';
	import Rows from './Rows.svelte';
	import SearchField from './SearchField.svelte';
	import { ui, upCalls } from './ui.svelte.ts';
	import { viewport } from './viewport.svelte.ts';

	let query = $state('');
	let favouritesOnly = $state(false);

	const q = $derived(query.trim().toLowerCase());
	const matches = (c: PresenceEntry) => `${c.name} ${c.number}`.toLowerCase().includes(q);
	const ownId = $derived(caller.profile?.extension?.id ?? '');
	// Favourites keep the same key order as Favourites.svelte.
	const favourites = $derived(caller.favourites.filter((c) => c.extension_id !== ownId && matches(c)));
	const others = $derived(
		favouritesOnly ? [] : caller.others.filter((c) => !caller.isFavourite(c.extension_id) && matches(c))
	);
	const selectedId = $derived(ui.selected?.kind === 'person' ? ui.selected.extensionId : null);
	const person = $derived(
		selectedId ? (caller.colleagues.find((c) => c.extension_id === selectedId) ?? null) : null
	);
	/** True when the desktop side column is currently showing Favourites */
	const sideHasFavourites = $derived(
		viewport.layout === 'wide' &&
			!ui.micPrompt &&
			upCalls(caller.phone?.snapshot ?? null).length === 0 &&
			ui.selected === null
	);
	const showFavourites = $derived(!sideHasFavourites || favouritesOnly || q !== '');
	const hasAnyMatch = $derived(favourites.length > 0 || others.length > 0);
</script>

{#snippet row(c: PresenceEntry)}
	{@const p = presenceOf(c)}
	<Row
		title={c.name}
		detail={t('caller.dial.extension', { number: c.number })}
		selected={viewport.layout === 'wide' && selectedId === c.extension_id}
		onclick={() => (ui.selected = { kind: 'person', extensionId: c.extension_id })}
	>
		{#snippet start()}<Avatar name={c.name} />{/snippet}
		{#snippet end()}<PresenceMark mark={p.mark} label={t(p.key)} />{/snippet}
	</Row>
{/snippet}

{#if viewport.layout !== 'wide' && person}
	<PersonDetail {person} side={false} />
{:else}
	<section class="np-list" aria-label={t('caller.tabs.team')}>
		<div class="tools">
			<SearchField bind:value={query} label={t('caller.team.search')} placeholder={t('caller.team.search')} />
			<button
				type="button"
				class="toggle"
				aria-pressed={favouritesOnly}
				aria-label={t('caller.team.favourites_only')}
				onclick={() => (favouritesOnly = !favouritesOnly)}><Glyph name="star" /></button
			>
		</div>
		<div class="book">
			<LineRow label={t('caller.team.phonebook')} glyph="contacts" href={link('/phone/contacts')} />
		</div>
		{#if caller.colleaguesState === 'loading'}
			<ListState state="loading" />
		{:else if caller.colleaguesState === 'error'}
			<ListState
				state="error"
				message={t('webcaller.contacts.colleagues_failed')}
				onretry={() => void caller.loadColleagues()}
			/>
		{:else if !caller.colleagues.length}
			<p class="quiet">{t('webcaller.contacts.no_colleagues')}</p>
		{:else}
			{#if showFavourites && favourites.length}
				<Rows label={t('webcaller.favourites.title')}>
					{#each favourites as c (c.extension_id)}{@render row(c)}{/each}
				</Rows>
			{/if}
			{#if others.length}
				<Rows label={t('caller.team.everyone')}>
					{#each others as c (c.extension_id)}{@render row(c)}{/each}
				</Rows>
			{/if}
			{#if !hasAnyMatch}<p class="quiet">{t('caller.team.nobody')}</p>{/if}
		{/if}
	</section>
{/if}

<style>
	.np-list {
		padding: 0 var(--np-space-4) var(--np-space-5);
	}
	.tools {
		display: flex;
		gap: var(--np-space-2);
		padding-top: var(--np-space-3);
	}
	.book {
		margin-top: var(--np-space-2);
	}
	.toggle {
		display: inline-grid;
		flex: none;
		place-items: center;
		width: var(--np-touch);
		height: var(--np-touch);
		padding: 0;
		border: 1px solid var(--np-line-strong);
		border-radius: var(--np-radius-round);
		background: none;
		color: var(--np-ink);
		cursor: pointer;
	}
	.toggle[aria-pressed='true'] {
		border-color: var(--np-ink);
		background: var(--np-ink);
		color: var(--np-inverse);
	}
	.toggle:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	.quiet {
		margin: 0;
		padding: var(--np-space-4) 0;
		color: var(--np-ink-2);
	}
</style>
