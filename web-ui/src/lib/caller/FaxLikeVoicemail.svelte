<!--
  Concept A, "Like voicemail": the list as the Voicemail tab has it, the
  opened fax beside it with its pages one under the other, and the sender
  as a sheet over the page. On a phone, or beside a call, the opened fax
  takes the list's place with Back.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import FaxDetail from './FaxDetail.svelte';
	import FaxListHead from './FaxListHead.svelte';
	import FaxRow from './FaxRow.svelte';
	import FaxSendSheet from './FaxSendSheet.svelte';
	import { callerFax, isLive } from './fax.svelte.ts';
	import { exampleSource } from './fax-source.ts';
	import PagePicture from './PagePicture.svelte';
	import { ringingCalls, upCalls } from './ui.svelte.ts';
	import { viewport } from './viewport.svelte.ts';

	const snap = $derived(caller.phone?.snapshot ?? null);
	/** The tab has the list and the side column: list and fax side by side */
	const roomy = $derived(viewport.layout === 'wide' && !upCalls(snap).length && !ringingCalls(snap).length);
	const opened = $derived(callerFax.opened);
	const shown = $derived(callerFax.shown);

	// Side by side, the newest fax is open from the start
	$effect(() => {
		if (!roomy || callerFax.openId || callerFax.draft) return;
		const first = shown.find((f) => !isLive(f, callerFax.progress[f.id])) ?? shown[0];
		if (first) callerFax.open(first, false);
	});
</script>

{#snippet pages(f: NonNullable<typeof opened>)}
	{#each Array.from({ length: f.pages }, (_, i) => i + 1) as n (n)}
		<PagePicture
			id={exampleSource(f.id)}
			page={n}
			eager={n === 1}
			alt={t('caller.fax.page_of', { page: n, pages: f.pages })}
			sizes={roomy ? 'min(720px, 50vw)' : '100vw'}
		/>
	{/each}
{/snippet}

<div class={['np-fax-a', roomy && 'roomy']}>
	{#if roomy || !opened}
		<section class="list" aria-label={t('caller.tabs.fax')}>
			<FaxListHead />
			<div class="rows">
				{#each shown as f (f.id)}
					<FaxRow
						fax={f}
						showBox={callerFax.boxes.length > 1 && !callerFax.box}
						selected={roomy && callerFax.openId === f.id}
						onclick={() => callerFax.open(f)}
					/>
				{:else}
					<p class="quiet">{t(callerFax.query ? 'caller.fax.none_found' : 'caller.fax.none')}</p>
				{/each}
			</div>
		</section>
	{/if}
	{#if opened}
		<div class="reader">
			{#key opened.id}
				<FaxDetail fax={opened} side={roomy}>{@render pages(opened)}</FaxDetail>
			{/key}
		</div>
	{/if}
</div>

<FaxSendSheet />

<style>
	.np-fax-a.roomy {
		display: grid;
		grid-template-columns: minmax(320px, 400px) minmax(0, 1fr);
		height: 100%;
	}
	.list {
		padding: 0 var(--np-space-4) var(--np-space-5);
	}
	.roomy .list,
	.roomy .reader {
		min-height: 0;
		overflow: auto;
		scrollbar-width: thin;
	}
	.roomy .reader {
		border-inline-start: 1px solid var(--np-line);
	}
	.roomy .reader :global(.np-fax-detail) {
		max-width: 800px;
	}
	.rows {
		border-top: 1px solid var(--np-line);
	}
	.quiet {
		margin: 0;
		padding: var(--np-space-4) 0;
		color: var(--np-ink-2);
	}
</style>
