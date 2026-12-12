<!--
  The Fax tab (decision P105): the list at the left as the Voicemail tab
  has it, the opened fax beside it with one large page and the strip of
  pages, the sender as a sheet over the page. On a phone, or beside a
  live call, the opened fax takes the list's place with Back.
-->
<script lang="ts">
	import { onMount, untrack } from 'svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import FaxDetail from './FaxDetail.svelte';
	import FaxListHead from './FaxListHead.svelte';
	import FaxReader from '#lib/fax/FaxReader.svelte';
	import FaxRow from '#lib/fax/FaxRow.svelte';
	import FaxSendSheet from './FaxSendSheet.svelte';
	import Btn from './Btn.svelte';
	import { callerFax, callerPrintouts, isLive, waitingText } from './fax.svelte.ts';
	import { faxPictures } from '#lib/fax/pictures.svelte.ts';
	import ListState from './ListState.svelte';
	import StateScreen from './StateScreen.svelte';
	import { ringingCalls, upCalls } from './ui.svelte.ts';
	import { viewport } from './viewport.svelte.ts';

	onMount(() => {
		void callerFax.load();
		// Leaving the tab lets go of the pictures
		return () => faxPictures.forget();
	});

	const snap = $derived(caller.phone?.snapshot ?? null);
	/** The tab has the list and the side column: list and fax side by side */
	const roomy = $derived(viewport.layout === 'wide' && !upCalls(snap).length && !ringingCalls(snap).length);
	const opened = $derived(callerFax.opened);
	const shown = $derived(callerFax.shown);

	// Another fax, or none: the pictures of the one before go
	$effect(() => {
		const id = callerFax.openId ?? '';
		untrack(() => faxPictures.forget(id));
	});

	// Side by side, the newest fax that is not on its way is open from the start, unread still
	$effect(() => {
		if (!roomy || callerFax.openId || callerFax.state !== 'ready') return;
		const first = shown.find((f) => !isLive(f, callerFax.progressFor(f))) ?? shown[0];
		if (first) callerFax.open(first, false);
	});
</script>

{#if callerFax.state === 'none'}
	<StateScreen glyph="fax" title={t('caller.fax.no_box_title')} text={t('caller.fax.no_box_text')} />
{:else if callerFax.state === 'loading'}
	<div class="pad"><ListState state="loading" /></div>
{:else if callerFax.state === 'error'}
	<div class="pad">
		<ListState state="error" message={callerFax.error} onretry={() => void callerFax.load()} />
	</div>
{:else}
	<div class={['np-fax-tab', roomy && 'roomy']}>
		{#if roomy || !opened}
			<section class="list" aria-label={t('caller.tabs.fax')}>
				<FaxListHead />
				{#if callerPrintouts.waiting && !callerPrintouts.held.length && !callerFax.draft}
					<p class="printouts">
						<span>{waitingText(callerPrintouts.waiting, callerPrintouts.since)}</span>
						<Btn onclick={() => void callerPrintouts.openWaiting()}>{t('caller.fax.printouts_open')}</Btn>
					</p>
				{/if}
				<div class="rows">
					{#each shown as f (f.id)}
						<FaxRow
							store={callerFax}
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
					<FaxDetail fax={opened} side={roomy}
						><FaxReader fax={opened} store={callerFax} side={roomy} /></FaxDetail
					>
				{/key}
			</div>
		{/if}
	</div>
{/if}

<FaxSendSheet />

<style>
	.pad {
		padding: 0 var(--np-space-4);
	}
	.np-fax-tab.roomy {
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
		max-width: 920px;
	}
	.rows {
		border-top: 1px solid var(--np-line);
	}
	.printouts {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--np-space-2);
		margin: 0;
		padding: var(--np-space-3) 0;
		border-top: 1px solid var(--np-line);
	}
	.quiet {
		margin: 0;
		padding: var(--np-space-4) 0;
		color: var(--np-ink-2);
	}
</style>
