<!--
  The codecs of a device kind, a trunk or one device, in order: the chosen
  ones first, each with up and down, then the others to add. browsersOnly
  leaves out what web callers cannot offer. An empty list means "the
  default" where allowEmpty says so.
-->
<script lang="ts">
	import type { MediaCodec } from '#lib/api/media.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import IconButton from '#lib/ui/IconButton.svelte';
	import { CODEC_KEY, moveCodec, toggleCodec } from './media.ts';

	let {
		id,
		describedby,
		value,
		codecs,
		browsersOnly = false,
		allowEmpty = false,
		onchange
	}: {
		id: string;
		describedby?: string | undefined;
		value: readonly string[];
		codecs: readonly MediaCodec[];
		browsersOnly?: boolean;
		allowEmpty?: boolean;
		onchange: (next: string[]) => void;
	} = $props();

	const offered = $derived(codecs.filter((c) => !browsersOnly || c.browsers));
	const rest = $derived(offered.filter((c) => !value.includes(c.name)));
	const name = (codec: string) => (CODEC_KEY[codec] ? t(CODEC_KEY[codec]) : codec);
</script>

<div {id} class="codecs" role="group" aria-describedby={describedby}>
	<ol class="list" aria-label={t('media.codecs_chosen')}>
		{#each value as codec, i (codec)}
			<li class="row">
				<span class="pos">{formatNumber(i + 1)}</span>
				<Checkbox
					label={name(codec)}
					checked
					inline
					disabled={!allowEmpty && value.length === 1}
					onchange={() => onchange(toggleCodec(value, codec, false))}
				/>
				<span class="moves">
					<IconButton
						icon="expand_less"
						label={t('media.codec_up', { codec: name(codec) })}
						disabled={i === 0}
						onclick={() => onchange(moveCodec(value, codec, -1))}
					/>
					<IconButton
						icon="expand_more"
						label={t('media.codec_down', { codec: name(codec) })}
						disabled={i === value.length - 1}
						onclick={() => onchange(moveCodec(value, codec, 1))}
					/>
				</span>
			</li>
		{/each}
	</ol>
	{#if value.length === 0}
		<p class="empty">{t('media.codecs_default')}</p>
	{/if}
	{#if rest.length}
		<ul class="list more" aria-label={t('media.codecs_more')}>
			{#each rest as c (c.name)}
				<li class="row">
					<Checkbox
						label={name(c.name)}
						inline
						checked={false}
						onchange={() => onchange(toggleCodec(value, c.name, true))}
					/>
				</li>
			{/each}
		</ul>
	{/if}
</div>

<style>
	.codecs {
		display: flex;
		flex-direction: column;
		gap: var(--space-2);
		max-width: var(--measure);
	}
	.list {
		margin: 0;
		padding: 0;
		list-style: none;
	}
	.row {
		display: flex;
		gap: var(--space-2);
		align-items: center;
		min-height: var(--control-h);
	}
	.pos {
		min-width: 1.5em;
		color: var(--text-muted);
		font-variant-numeric: tabular-nums;
	}
	.moves {
		display: inline-flex;
		margin-inline-start: auto;
	}
	.more .row {
		padding-inline-start: calc(1.5em + var(--space-2));
	}
	.empty {
		margin: 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
