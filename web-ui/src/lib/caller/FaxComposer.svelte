<!--
  Concept B's sender: the line at the bottom of a number's timeline. Add
  files (or drop them on the line), a cover page with a note, the box it
  goes from when there are several, Send with the page count. Once there
  is something to send, the pages as the recipient gets them show above
  the line. `askTo` adds the To field for a number without a timeline.
-->
<script lang="ts">
	import { formatPhone } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import Btn from './Btn.svelte';
	import { boxName, callerFax } from './fax.svelte.ts';
	import { dropFiles } from './fax-drop.ts';
	import { FaxSend } from './fax-send.svelte.ts';
	import FaxPreviewPages from './FaxPreviewPages.svelte';
	import FaxSenderForm from './FaxSenderForm.svelte';
	import Glyph from './Glyph.svelte';
	import { ui } from './ui.svelte.ts';

	interface Props {
		number: string;
		name: string;
		boxId: string;
		askTo?: boolean;
		disabled?: boolean;
	}

	let { number, name, boxId, askTo = false, disabled = false }: Props = $props();

	const uid = $props.id();
	// The composer belongs to one timeline: its props are read once
	const send = new FaxSend({ number: '', name: '', boxId: '' });
	$effect.pre(() => {
		send.boxId = boxId || callerFax.boxes[0]?.id || '';
		if (number) send.pick({ name: name || formatPhone(number), number });
	});
	$effect(() => () => send.stop());

	let picker = $state<HTMLInputElement | null>(null);
	const started = $derived(send.files.length > 0 || send.cover);

	async function go() {
		const pages = send.pages;
		if (await send.send()) {
			ui.say(tn('caller.fax.queued_one', 'caller.fax.queued_other', pages));
			send.files = [];
			send.cover = false;
			send.note = '';
			send.preview = null;
			callerFax.draft = null;
		}
	}
</script>

<div class={['np-fax-composer', askTo && 'ask']} use:dropFiles={send}>
	{#if askTo}
		<div class="form"><FaxSenderForm {send} autofocus /></div>
		<FaxPreviewPages {send} layout="strip" />
	{:else}
		{#if started}
			<FaxPreviewPages {send} layout="strip" />
			{#if send.files.length}
				<ul class="files">
					{#each send.files as f, i (f.name + i)}
						<li>
							<span>{f.name}</span>
							<button
								type="button"
								class="icon small"
								aria-label={t('caller.fax.file_remove', { name: f.name })}
								onclick={() => send.removeFile(i)}><Glyph name="close" size={18} /></button
							>
						</li>
					{/each}
				</ul>
			{/if}
		{/if}
		{#if send.cover}
			<label class="sr-only" for={`${uid}-note`}>{t('caller.fax.note')}</label>
			<input
				id={`${uid}-note`}
				class="note"
				type="text"
				maxlength="2000"
				placeholder={t('caller.fax.note_placeholder')}
				bind:value={send.note}
				oninput={() => send.schedule()}
			/>
		{/if}
		{#if send.problem}
			<p class="problem" role="alert">
				<span class="mark" aria-hidden="true">!</span><span>{send.problem}</span>
			</p>
		{/if}
	{/if}
	<div class="line">
		{#if !askTo}
			<button
				type="button"
				class="icon"
				aria-label={t('caller.fax.add_files')}
				{disabled}
				onclick={() => picker?.click()}><Glyph name="attach" /></button
			>
			<button
				type="button"
				class="toggle"
				aria-pressed={send.cover}
				{disabled}
				onclick={() => {
					send.cover = !send.cover;
					send.schedule(0);
				}}>{t('caller.fax.cover')}</button
			>
			{#if callerFax.boxes.length > 1}
				<label class="sr-only" for={`${uid}-from`}>{t('caller.fax.from')}</label>
				<select id={`${uid}-from`} bind:value={send.boxId} onchange={() => send.schedule(0)}>
					{#each callerFax.boxes as b (b.id)}<option value={b.id}>{boxName(b)}</option>{/each}
				</select>
			{/if}
			{#if !started}<span class="hint">{t('caller.fax.drop_hint')}</span>{/if}
		{/if}
		<span class="end">
			<Btn variant="primary" glyph="send" disabled={!send.ready || disabled} onclick={() => void go()}
				>{send.pages
					? tn('caller.fax.send_pages_one', 'caller.fax.send_pages_other', send.pages)
					: t('caller.fax.send_now')}</Btn
			>
		</span>
	</div>
	<input
		bind:this={picker}
		class="sr-only"
		type="file"
		multiple
		tabindex="-1"
		accept=".pdf,.png,.jpg,.jpeg,.gif,.webp,.bmp,.tif,.tiff,application/pdf,image/*"
		onchange={(e) => {
			send.addFiles(e.currentTarget.files);
			e.currentTarget.value = '';
		}}
	/>
	<p class="drop" aria-hidden="true">{t('caller.fax.drop')}</p>
</div>

<style>
	.np-fax-composer {
		position: relative;
		display: grid;
		gap: var(--np-space-3);
		padding: var(--np-space-3) var(--np-space-4) var(--np-space-3) var(--np-space-5);
		border-top: 1px solid var(--np-line);
		background: var(--np-bg);
	}
	.np-fax-composer.ask {
		align-content: start;
		max-height: 100%;
		overflow: auto;
	}
	.form {
		max-width: 520px;
	}
	.line {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--np-space-2);
	}
	.end {
		margin-inline-start: auto;
	}
	.hint {
		color: var(--np-ink-2);
	}
	/* Phones have nothing to drag */
	@media (max-width: 719px), (pointer: coarse) {
		.hint {
			display: none;
		}
	}
	.icon {
		display: inline-grid;
		flex: none;
		place-items: center;
		width: var(--np-touch);
		height: var(--np-touch);
		margin-inline-start: calc(var(--np-space-3) * -1);
		padding: 0;
		border: 0;
		border-radius: var(--np-radius-m);
		background: none;
		color: var(--np-ink);
		cursor: pointer;
	}
	.icon.small {
		width: 32px;
		height: 32px;
		margin: 0;
		color: var(--np-ink-2);
	}
	.toggle {
		min-height: var(--np-touch);
		padding: 0 var(--np-space-3);
		border: 0;
		border-radius: var(--np-radius-m);
		background: none;
		color: var(--np-ink-2);
		font: inherit;
		font-weight: 500;
		cursor: pointer;
	}
	.toggle[aria-pressed='true'] {
		color: var(--np-ink);
		font-weight: 600;
		text-decoration: underline;
		text-decoration-thickness: 2px;
		text-underline-offset: 8px;
	}
	select,
	.note {
		min-height: 40px;
		padding: 0 var(--np-space-3);
		border: 1px solid var(--np-line-strong);
		border-radius: var(--np-radius-s);
		background-color: var(--np-bg);
		color: var(--np-ink);
		font: inherit;
	}
	.files {
		display: flex;
		flex-wrap: wrap;
		gap: var(--np-space-1) var(--np-space-4);
		margin: 0;
		padding: 0;
		list-style: none;
	}
	.files li {
		display: inline-flex;
		align-items: center;
		gap: var(--np-space-1);
		color: var(--np-ink-2);
	}
	.problem {
		display: flex;
		align-items: flex-start;
		gap: var(--np-space-2);
		margin: 0;
	}
	.mark {
		display: inline-grid;
		flex: none;
		place-items: center;
		width: 20px;
		height: 20px;
		margin-top: 2px;
		border-radius: 50%;
		background: var(--np-red);
		color: #fff;
		font-size: 13px;
		font-weight: 700;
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
	.np-fax-composer:global(.dropping) > .drop {
		display: grid;
	}
	.icon:focus-visible,
	.toggle:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	@media (hover: hover) {
		.icon:hover,
		.toggle:hover {
			background: var(--np-hover);
		}
	}
</style>
