<!--
  Four small bars next to the call timer. Weak turns the first two amber
  and the rest faint; amber appears nowhere else. The name says the state
  in words. Nothing is drawn while the quality is unknown.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import type { QualityLevel } from './quality.ts';

	let { level }: { level: QualityLevel } = $props();
</script>

{#if level !== 'unknown'}
	<span
		class={['np-bars', level === 'weak' && 'weak']}
		role="img"
		aria-label={t(level === 'weak' ? 'caller.call.weak_connection' : 'caller.call.good_connection')}
		><i></i><i></i><i></i><i></i></span
	>
{/if}

<style>
	.np-bars {
		display: inline-flex;
		align-items: flex-end;
		gap: 2px;
		height: 14px;
	}
	i {
		width: 3px;
		border-radius: 1px;
		background: var(--np-ink-2);
	}
	i:nth-child(1) {
		height: 5px;
	}
	i:nth-child(2) {
		height: 8px;
	}
	i:nth-child(3) {
		height: 11px;
	}
	i:nth-child(4) {
		height: 14px;
	}
	.weak i {
		background: var(--np-amber);
	}
	.weak i:nth-child(n + 3) {
		background: var(--np-line-strong);
	}
</style>
