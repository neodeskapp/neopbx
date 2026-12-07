<!--
  Voicemail: a quiet filter (All, New, Heard) and the messages, new ones
  marked with a dot and in bold. On the phone a row opens in place with
  the play bar, the transcript and Call back; on the desktop the message
  fills the side column.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import { formatClock, formatPhone } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import type { Message } from '#lib/api/voicemail.ts';
	import Chips from './Chips.svelte';
	import ListState from './ListState.svelte';
	import Row from './Row.svelte';
	import StateScreen from './StateScreen.svelte';
	import { ui } from './ui.svelte.ts';
	import { viewport } from './viewport.svelte.ts';
	import VoicemailDetail from './VoicemailDetail.svelte';
	import { voicemail, type VoicemailFilter } from './voicemail.svelte.ts';
	import { whenText } from './when.ts';

	onMount(() => void voicemail.load());

	const selectedId = $derived(ui.selected?.kind === 'voicemail' ? ui.selected.message.id : null);
	const wide = $derived(viewport.layout === 'wide');

	function name(m: Message) {
		return (
			m.caller_name || (m.caller_number ? formatPhone(m.caller_number) : t('webcaller.history.hidden_number'))
		);
	}
	function toggle(m: Message) {
		ui.selected = selectedId === m.id && !wide ? null : { kind: 'voicemail', message: m };
	}
</script>

<section class="np-list" aria-label={t('caller.tabs.voicemail')}>
	{#if voicemail.state === 'none'}
		<StateScreen
			glyph="voicemail"
			title={t('caller.voicemail.no_box_title')}
			text={t('caller.voicemail.no_box_text')}
		/>
	{:else}
		<Chips
			label={t('caller.voicemail.filter')}
			options={[
				{ value: '' as VoicemailFilter, label: t('webcaller.history.all') },
				{ value: 'new' as VoicemailFilter, label: t('caller.voicemail.new') },
				{ value: 'heard' as VoicemailFilter, label: t('caller.voicemail.heard') }
			]}
			value={voicemail.filter}
			onchange={(v) => voicemail.show(v)}
		/>
		{#if voicemail.state === 'loading'}
			<ListState state="loading" />
		{:else if voicemail.state === 'error'}
			<ListState state="error" message={voicemail.error} onretry={() => void voicemail.load()} />
		{:else}
			<div class="rows">
				{#each voicemail.messages as m (m.id)}
					{@const open = selectedId === m.id}
					<div class={['item', open && !wide && 'open']}>
						<Row
							title={name(m)}
							detail={whenText(m.received_at)}
							strong={!m.heard}
							selected={wide && open}
							expanded={wide ? undefined : open}
							onclick={() => toggle(m)}
						>
							{#snippet start()}{#if !m.heard}<span
										class="new"
										role="img"
										aria-label={t('caller.voicemail.new')}
									></span>{/if}{/snippet}
							{#snippet end()}{formatClock(Math.round(m.duration_ms / 1000), { pad: true })}{/snippet}
						</Row>
						{#if open && !wide}<VoicemailDetail message={m} side={false} inline />{/if}
					</div>
				{:else}
					<p class="quiet">
						{t(
							voicemail.filter === 'new'
								? 'caller.voicemail.none_new'
								: voicemail.filter === 'heard'
									? 'caller.voicemail.none_heard'
									: 'caller.voicemail.none'
						)}
					</p>
				{/each}
			</div>
		{/if}
	{/if}
</section>

<style>
	.np-list {
		padding: 0 var(--np-space-4) var(--np-space-5);
	}
	.rows {
		border-top: 1px solid var(--np-line);
	}
	.item.open {
		padding-bottom: var(--np-space-4);
		border-bottom: 1px solid var(--np-line);
	}
	.item.open :global(.np-row) {
		border-bottom: 0;
	}
	.new {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: var(--np-ink);
	}
	.quiet {
		margin: 0;
		padding: var(--np-space-4) 0;
		color: var(--np-ink-2);
	}
</style>
