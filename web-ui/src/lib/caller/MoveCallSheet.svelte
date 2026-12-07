<!--
  The body of "Move this call": the person's other devices as choices, the
  one the call is on greyed out with "This call is here now". The several
  devices part fills `devices` and carries out the move (docs/caller-design.md).
-->
<script module lang="ts">
	export interface MoveDevice {
		id: string;
		name: string;
		kind: 'desk' | 'mobile' | 'desktop' | 'web';
		/** One line under the name ("Extension 200 on your desk") */
		detail: string;
		/** The call is on this device now */
		current: boolean;
	}
</script>

<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Glyph from './Glyph.svelte';
	import Option from './Option.svelte';

	interface Props {
		devices: readonly MoveDevice[];
		picked: string | null;
		onpick: (id: string) => void;
	}

	let { devices, picked, onpick }: Props = $props();

	const GLYPH = { desk: 'deskphone', mobile: 'mobile', desktop: 'desktop', web: 'desktop' } as const;
</script>

<div class="np-rows" role="radiogroup" aria-label={t('caller.move.devices')}>
	{#each devices as d (d.id)}
		<Option
			title={d.name}
			detail={d.current ? t('caller.move.here_now') : d.detail}
			checked={picked === d.id}
			unavailable={d.current}
			onpick={() => onpick(d.id)}
		>
			{#snippet start()}<Glyph name={GLYPH[d.kind]} />{/snippet}
		</Option>
	{/each}
</div>

<style>
	.np-rows {
		border-top: 1px solid var(--np-line);
	}
</style>
