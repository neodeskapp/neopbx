<!--
  Initials in a hairline circle: 36 px in rows, 32 small, 48 medium,
  72 large on call screens (with `ring`, a soft pulse while a call rings,
  stopped under reduced motion). Decorative: the name is written next to it.
-->
<script lang="ts">
	import { initials } from './people.ts';

	interface Props {
		name: string;
		size?: 's' | 'row' | 'm' | 'l';
		ring?: boolean;
	}

	let { name, size = 'row', ring = false }: Props = $props();
</script>

<span class={['np-avatar', size, ring && 'ring']} aria-hidden="true">{initials(name)}</span>

<style>
	.np-avatar {
		display: grid;
		flex: none;
		place-items: center;
		width: var(--np-avatar-row);
		height: var(--np-avatar-row);
		border: 1px solid var(--np-line-strong);
		border-radius: 50%;
		color: var(--np-ink-2);
		font-size: var(--np-size-1);
		font-weight: 500;
		letter-spacing: 0.02em;
	}
	.s {
		width: 32px;
		height: 32px;
	}
	.m {
		width: 48px;
		height: 48px;
		font-size: var(--np-size-3);
	}
	.l {
		width: var(--np-avatar-call);
		height: var(--np-avatar-call);
		font-size: var(--np-size-4);
		font-weight: 400;
	}
	.ring {
		animation: ring 1.8s var(--np-ease-out) infinite;
	}
	@keyframes ring {
		0% {
			box-shadow: 0 0 0 0 var(--np-line-strong);
		}
		100% {
			box-shadow: 0 0 0 14px transparent;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.ring {
			animation: none;
		}
	}
</style>
