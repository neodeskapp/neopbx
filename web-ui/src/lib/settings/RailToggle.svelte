<!--
  Rail-style Quiet toggle switch for Settings rows. Uses a native checkbox
  so keyboard (Space), label association (for={id} on the left column),
  aria-describedby, aria-controls and role="checkbox" tests all work
  identically while matching the Rail mock-up visually.
-->
<script lang="ts">
	import { tf } from '#lib/i18n/i18n.svelte.ts';

	interface Props {
		id: string;
		describedby?: string;
		checked: boolean;
		disabled?: boolean;
		controls?: string;
		onLabel?: string;
		offLabel?: string;
		onchange: (checked: boolean) => void;
	}

	let { id, describedby, checked, disabled = false, controls, onLabel, offLabel, onchange }: Props = $props();

	const stateText = $derived(
		checked ? (onLabel ?? tf('settings_ui.on', 'On')) : (offLabel ?? tf('settings_ui.off', 'Off'))
	);
</script>

<span class={['rail-toggle', checked && 'is-on', disabled && 'is-disabled']}>
	<input
		{id}
		type="checkbox"
		class="rail-toggle-input"
		{checked}
		{disabled}
		aria-describedby={describedby}
		aria-controls={controls}
		aria-expanded={controls ? checked : undefined}
		onchange={(e) => onchange((e.currentTarget as HTMLInputElement).checked)}
	/>
	<span class="rail-toggle-track" aria-hidden="true"></span>
	<span class="rail-toggle-state" aria-hidden="true">{stateText}</span>
</span>

<style>
	.rail-toggle {
		position: relative;
		display: inline-flex;
		align-items: center;
		gap: 10px;
		min-height: 32px;
		cursor: pointer;
	}
	.rail-toggle.is-disabled {
		cursor: not-allowed;
		opacity: 0.65;
	}
	.rail-toggle-input {
		position: absolute;
		inset: 0;
		width: 100%;
		height: 100%;
		margin: 0;
		opacity: 0;
		cursor: inherit;
		z-index: 1;
	}
	.rail-toggle-track {
		display: flex;
		align-items: center;
		flex: none;
		width: 40px;
		height: 24px;
		padding: 2px;
		border: 1px solid var(--np-line-strong);
		border-radius: var(--np-radius-round);
		background: var(--np-bg);
		transition:
			background-color var(--np-motion-fill),
			border-color var(--np-motion-fill);
	}
	.rail-toggle-track::before {
		content: '';
		width: 18px;
		height: 18px;
		border-radius: 50%;
		background: var(--np-ink-2);
		transition:
			transform var(--np-motion-fill) var(--np-ease-out),
			background-color var(--np-motion-fill);
	}
	.rail-toggle.is-on .rail-toggle-track {
		background: var(--np-ink);
		border-color: var(--np-ink);
	}
	.rail-toggle.is-on .rail-toggle-track::before {
		transform: translateX(16px);
		background: var(--np-inverse);
	}
	:global([dir='rtl']) .rail-toggle.is-on .rail-toggle-track::before {
		transform: translateX(-16px);
	}
	.rail-toggle-input:focus-visible + .rail-toggle-track {
		outline: var(--focus-ring);
		outline-offset: var(--focus-offset);
	}
	.rail-toggle-state {
		color: var(--np-ink-2);
		font-size: var(--text-sm);
		user-select: none;
	}
	@media (pointer: coarse) {
		.rail-toggle {
			min-height: 44px;
		}
	}
</style>
