<!--
  Crisp stroke SVG icons for the Rail shell (matching design/console Rail).
-->
<script lang="ts">
	export type RailIconName =
		| 'phone'
		| 'supervisor'
		| 'admin'
		| 'help'
		| 'search'
		| 'menu'
		| 'chevDown'
		| 'close'
		| 'lock'
		| 'more';

	let { name, size = 20 }: { name: RailIconName | string; size?: number } = $props();
</script>

<span class="rail-icon" style="--sz: {size}px" aria-hidden="true">
	<svg viewBox="0 0 24 24" width={size} height={size}>
		{#if name === 'phone'}
			<path d="M5 4h3l1.5 4-2 1.5a11 11 0 0 0 5 5L14 12.5l4 1.5v3a2 2 0 0 1-2 2A14 14 0 0 1 3 6a2 2 0 0 1 2-2Z" />
		{:else if name === 'supervisor'}
			<rect x="3" y="4" width="18" height="12" rx="2" />
			<path d="M8 20h8M12 16v4" />
			<path d="M7 11l3-3 2.5 2.5L16 7" />
		{:else if name === 'admin'}
			<path d="M4 7h10M18 7h2M4 13h4M12 13h8M4 19h12M20 19h0" />
			<circle cx="16" cy="7" r="2" />
			<circle cx="10" cy="13" r="2" />
			<circle cx="18" cy="19" r="2" />
		{:else if name === 'help'}
			<circle cx="12" cy="12" r="9" />
			<path d="M9.5 9.5a2.5 2.5 0 0 1 4.8.8c0 1.7-2.3 2.1-2.3 3.7" />
			<circle cx="12" cy="17" r="0.6" fill="currentColor" stroke="none" />
		{:else if name === 'search'}
			<circle cx="11" cy="11" r="7" />
			<path d="m20 20-3.5-3.5" />
		{:else if name === 'menu'}
			<path d="M4 7h16M4 12h16M4 17h16" />
		{:else if name === 'chevDown'}
			<path d="m6 9 6 6 6-6" />
		{:else if name === 'close'}
			<path d="M18 6 6 18M6 6l12 12" />
		{:else if name === 'lock'}
			<rect x="5" y="11" width="14" height="9" rx="2" />
			<path d="M8 11V8a4 4 0 0 1 8 0v3" />
		{:else if name === 'more'}
			<circle cx="5" cy="12" r="1.5" fill="currentColor" stroke="none" />
			<circle cx="12" cy="12" r="1.5" fill="currentColor" stroke="none" />
			<circle cx="19" cy="12" r="1.5" fill="currentColor" stroke="none" />
		{/if}
	</svg>
</span>

<style>
	.rail-icon {
		display: inline-grid;
		flex: none;
		place-items: center;
		width: var(--sz, 20px);
		height: var(--sz, 20px);
	}
	.rail-icon svg {
		width: var(--sz, 20px);
		height: var(--sz, 20px);
		fill: none;
		stroke: currentColor;
		stroke-width: 1.65;
		stroke-linecap: round;
		stroke-linejoin: round;
	}
</style>
