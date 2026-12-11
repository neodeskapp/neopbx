<!--
  Concept C, "Pages first": rows with the first page as a small picture;
  an opened fax takes the whole area, one page large with the strip of
  pages beside it (under it on a phone); the sender is a page of its own
  with the few fields beside the pages as the recipient gets them.
  Arrow keys and Page Up, Page Down move through the pages.
-->
<script lang="ts">
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import Btn from './Btn.svelte';
	import FaxDetail from './FaxDetail.svelte';
	import FaxListHead from './FaxListHead.svelte';
	import FaxPreviewPages from './FaxPreviewPages.svelte';
	import FaxRow from './FaxRow.svelte';
	import FaxSenderForm from './FaxSenderForm.svelte';
	import { callerFax } from './fax.svelte.ts';
	import { dropFiles } from './fax-drop.ts';
	import { FaxSend } from './fax-send.svelte.ts';
	import { exampleSource } from './fax-source.ts';
	import Glyph from './Glyph.svelte';
	import PagePicture from './PagePicture.svelte';
	import { ringingCalls, ui, upCalls } from './ui.svelte.ts';
	import { viewport } from './viewport.svelte.ts';

	// Another concept may have left a fax open
	callerFax.openId = null;
	const snap = $derived(caller.phone?.snapshot ?? null);
	const roomy = $derived(viewport.layout === 'wide' && !upCalls(snap).length && !ringingCalls(snap).length);
	const opened = $derived(callerFax.opened);
	const send = $derived(callerFax.draft ? new FaxSend(callerFax.draft) : null);
	let current = $state(1);

	$effect(() => {
		void callerFax.openId;
		current = 1;
	});
	$effect(() => {
		const s = send;
		return () => s?.stop();
	});

	function onkeydown(e: KeyboardEvent) {
		if (!opened || (e.target as HTMLElement).closest('input, textarea, select')) return;
		const next = { ArrowDown: 1, PageDown: 1, ArrowRight: 1, ArrowUp: -1, PageUp: -1, ArrowLeft: -1 }[e.key];
		if (!next) return;
		const to = Math.min(Math.max(current + next, 1), opened.pages);
		if (to === current) return;
		e.preventDefault();
		current = to;
		document.getElementById(`np-fax-strip-${to}`)?.scrollIntoView({ block: 'nearest', inline: 'nearest' });
	}

	async function go() {
		if (!send) return;
		const pages = send.pages;
		if (await send.send()) {
			callerFax.draft = null;
			ui.say(tn('caller.fax.queued_one', 'caller.fax.queued_other', pages));
		}
	}
</script>

<div class={['np-fax-c', roomy && 'roomy']}>
	{#if send}
		<section class="sender" aria-labelledby="np-fax-c-new" use:dropFiles={send}>
			<header class="top">
				<button
					type="button"
					class="icon"
					aria-label={t('caller.fax.back')}
					onclick={() => (callerFax.draft = null)}><Glyph name="back" /></button
				>
				<h2 id="np-fax-c-new">{t('caller.fax.new')}</h2>
			</header>
			<div class="sender-body">
				<div class="fields">
					<FaxSenderForm {send} autofocus />
					<Btn variant="primary" glyph="send" wide={!roomy} disabled={!send.ready} onclick={() => void go()}
						>{send.pages
							? tn('caller.fax.send_pages_one', 'caller.fax.send_pages_other', send.pages)
							: t('caller.fax.send_now')}</Btn
					>
				</div>
				<div class="preview"><FaxPreviewPages {send} layout={roomy ? 'grid' : 'strip'} /></div>
			</div>
			<p class="drop" aria-hidden="true">{t('caller.fax.drop')}</p>
		</section>
	{:else if opened}
		<section class="open" aria-label={t('caller.fax.pages_strip')}>
			{#key opened.id}<FaxDetail fax={opened} side={false} />{/key}
			{#if opened.pages > 0}
				<!-- svelte-ignore a11y_no_noninteractive_tabindex, a11y_no_noninteractive_element_interactions -->
				<div
					class="view"
					tabindex="0"
					role="region"
					aria-label={t('caller.fax.page_of', { page: current, pages: opened.pages })}
					{onkeydown}
				>
					<ol class="strip" aria-label={t('caller.fax.pages_strip')}>
						{#each Array.from({ length: opened.pages }, (_, i) => i + 1) as n (n)}
							<li>
								<button
									type="button"
									id={`np-fax-strip-${n}`}
									aria-current={n === current ? 'true' : undefined}
									aria-label={t('caller.fax.page', { page: n })}
									onclick={() => (current = n)}
								>
									<PagePicture id={exampleSource(opened.id)} page={n} alt="" sizes="80px" eager={n < 8} />
									<span class="n">{n}</span>
								</button>
							</li>
						{/each}
					</ol>
					<div class="big">
						{#key current}
							<PagePicture
								id={exampleSource(opened.id)}
								page={current}
								eager
								alt={t('caller.fax.page_of', { page: current, pages: opened.pages })}
								sizes={roomy ? 'min(860px, 60vw)' : '100vw'}
							/>
						{/key}
					</div>
				</div>
			{/if}
		</section>
	{:else}
		<section class="list" aria-label={t('caller.tabs.fax')}>
			<FaxListHead />
			<div class="rows">
				{#each callerFax.shown as f (f.id)}
					<FaxRow
						fax={f}
						thumb
						showBox={callerFax.boxes.length > 1 && !callerFax.box}
						onclick={() => callerFax.open(f)}
					/>
				{:else}
					<p class="quiet">{t(callerFax.query ? 'caller.fax.none_found' : 'caller.fax.none')}</p>
				{/each}
			</div>
		</section>
	{/if}
</div>

<style>
	.np-fax-c {
		height: 100%;
	}
	.list {
		max-width: 960px;
		padding: 0 var(--np-space-4) var(--np-space-5);
	}
	.roomy .list {
		padding-inline: var(--np-space-5);
	}
	.rows {
		border-top: 1px solid var(--np-line);
	}
	.open {
		display: grid;
		align-content: start;
	}
	.roomy .open {
		grid-template-columns: minmax(0, 1fr);
		height: 100%;
		grid-template-rows: auto minmax(0, 1fr);
	}
	.view {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: var(--np-space-4);
		padding: 0 var(--np-space-5) var(--np-space-5);
		outline: none;
	}
	.view:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: -2px;
	}
	.roomy .view {
		grid-template-columns: 96px minmax(0, 860px);
		min-height: 0;
	}
	.strip {
		display: flex;
		gap: var(--np-space-3);
		margin: 0;
		padding: 0;
		overflow: auto;
		list-style: none;
		scrollbar-width: thin;
	}
	.roomy .strip {
		flex-direction: column;
		padding-inline-end: var(--np-space-2);
	}
	.strip button {
		display: grid;
		justify-items: center;
		gap: var(--np-space-1);
		width: 72px;
		padding: 4px;
		border: 0;
		border-radius: var(--np-radius-s);
		background: none;
		color: var(--np-ink-2);
		font: inherit;
		font-size: var(--np-size-1);
		cursor: pointer;
	}
	.roomy .strip button {
		width: 88px;
	}
	.strip button[aria-current='true'] {
		background: var(--np-fill);
		color: var(--np-ink);
		font-weight: 600;
	}
	.strip button:focus-visible,
	.icon:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	.roomy .big {
		min-height: 0;
		overflow: auto;
		scrollbar-width: thin;
	}
	.sender {
		position: relative;
		min-height: 100%;
	}
	.top {
		display: flex;
		align-items: center;
		gap: var(--np-space-2);
		min-height: 64px;
		padding: 0 var(--np-space-5) 0 var(--np-space-3);
	}
	.top h2 {
		margin: 0;
		font: 500 var(--np-size-4) / var(--np-line-4) var(--np-font-display);
		letter-spacing: -0.015em;
	}
	.sender-body {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: var(--np-space-5);
		padding: 0 var(--np-space-5) var(--np-space-6);
	}
	.roomy .sender-body {
		grid-template-columns: minmax(300px, 380px) minmax(0, 1fr);
		align-items: start;
		gap: var(--np-space-7);
	}
	:not(.roomy) > .sender .preview {
		order: -1;
		min-width: 0;
	}
	.fields {
		display: grid;
		gap: var(--np-space-5);
	}
	.fields > :global(.np-btn) {
		justify-self: start;
	}
	.icon {
		display: inline-grid;
		place-items: center;
		width: var(--np-touch);
		height: var(--np-touch);
		padding: 0;
		border: 0;
		border-radius: var(--np-radius-m);
		background: none;
		color: var(--np-ink);
		cursor: pointer;
	}
	.drop {
		position: absolute;
		inset: 0;
		display: none;
		place-items: center;
		margin: 0;
		border: 2px dashed var(--np-ink-2);
		background: color-mix(in srgb, var(--np-bg) 92%, transparent);
		font-weight: 600;
	}
	.sender:global(.dropping) > .drop {
		display: grid;
	}
	.quiet {
		margin: 0;
		padding: var(--np-space-4) 0;
		color: var(--np-ink-2);
	}
	@media (hover: hover) {
		.icon:hover,
		.strip button:hover {
			background: var(--np-hover);
		}
	}
</style>
