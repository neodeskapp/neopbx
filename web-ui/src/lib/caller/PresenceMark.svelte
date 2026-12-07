<!--
  A presence mark, with its word when `label` is given ("Available").
  Lime means available and nothing else; the other states are told apart
  by shape, never by colour alone.
-->
<script lang="ts">
	import type { PresenceMarkKind } from './people.ts';

	let { mark, label = '' }: { mark: PresenceMarkKind; label?: string } = $props();
</script>

<span class="np-presence"
	><span class={['pm', mark]} aria-hidden="true"></span>{#if label}<span>{label}</span>{/if}</span
>

<style>
	.np-presence {
		display: inline-flex;
		align-items: center;
		gap: var(--np-space-2);
		white-space: nowrap;
	}
	.pm {
		position: relative;
		display: inline-block;
		flex: none;
		width: 10px;
		height: 10px;
		border-radius: 50%;
	}
	.available {
		background: var(--np-lime-ink);
	}
	.busy {
		background: var(--np-ink);
	}
	.away,
	.dnd {
		box-shadow: inset 0 0 0 1.5px var(--np-ink-2);
	}
	.offline {
		box-shadow: inset 0 0 0 1px var(--np-ink-3);
	}
	.dnd::after {
		position: absolute;
		inset-inline: 2.5px;
		top: 4.25px;
		height: 1.5px;
		background: var(--np-ink-2);
		content: '';
	}
</style>
