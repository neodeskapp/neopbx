<!--
  How the current call sounds: three bars (three for good, two for fair,
  one for poor) and the level in words, with the main reason when it is
  not good ("Poor connection: high packet loss"). The bars are decoration; the words carry the meaning. While no
  stretch of the call has been measured it shows nothing.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { qualityLine } from '#lib/softphone/labels.ts';
	import type { Quality } from '#lib/softphone/types.ts';

	let { quality }: { quality: Quality | null } = $props();

	const bars = $derived(quality ? { good: 3, fair: 2, poor: 1 }[quality.level] : 0);
</script>

{#if quality}
	<p class="quality is-{quality.level}" data-testid="call-quality" data-level={quality.level}>
		<span class="bars" aria-hidden="true">
			{#each [1, 2, 3] as n (n)}<span class={['bar', n <= bars && 'on']}></span>{/each}
		</span>
		<span>{qualityLine(quality, t)}</span>
	</p>
{/if}

<style>
	.quality {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: center;
		gap: var(--space-2);
		color: var(--text-muted);
	}
	.bars {
		display: inline-flex;
		align-items: flex-end;
		gap: 2px;
		block-size: 12px;
	}
	.bar {
		inline-size: 4px;
		border: 1px solid var(--border);
		border-radius: 1px;
		forced-color-adjust: none;
	}
	.bar:nth-child(1) {
		block-size: 5px;
	}
	.bar:nth-child(2) {
		block-size: 8px;
	}
	.bar:nth-child(3) {
		block-size: 12px;
	}
	.is-good .on {
		border-color: var(--success);
		background: var(--success);
	}
	.is-fair .on {
		border-color: var(--warning);
		background: var(--warning);
	}
	.is-poor .on {
		border-color: var(--danger);
		background: var(--danger);
	}
</style>
