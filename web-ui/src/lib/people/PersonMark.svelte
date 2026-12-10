<!--
  A person's initials in a ring with a mark on the corner for what a
  caller meets now: good (lime, available), live (ink, on a call), away
  (a grey ring), warn (amber, cannot be reached), warn-ring (an amber ring,
  no device), off (a faint ring). With the account's `id` its profile
  picture covers the initials once it has loaded. Hidden from screen
  readers: the state is written next to it.
-->
<script lang="ts">
	import AvatarPicture from '#lib/people/AvatarPicture.svelte';
	import { initials } from '#lib/util/display.ts';
	import type { Mark } from './reach.ts';
	let {
		name,
		mark,
		size = 'md',
		id
	}: { name: string; mark: Mark; size?: 'md' | 'lg'; id?: string } = $props();
</script>

<span class={['person-mark', `is-${size}`]} aria-hidden="true"
	>{initials(name)}{#if id}<AvatarPicture {id} small={size !== 'lg'} />{/if}<span
		class={['dot', `is-${mark}`]}
	></span></span
>

<style>
	.person-mark {
		position: relative;
		display: grid;
		flex: none;
		place-items: center;
		width: 36px;
		height: 36px;
		border: 1px solid var(--np-line-strong);
		border-radius: 50%;
		color: var(--np-ink-2);
		font-size: 12px;
		font-weight: 600;
		letter-spacing: 0.02em;
	}
	.person-mark.is-lg {
		width: 48px;
		height: 48px;
		font-size: 15px;
	}
	.dot {
		position: absolute;
		right: -1px;
		bottom: -1px;
		width: 10px;
		height: 10px;
		border: 2px solid var(--np-bg);
		border-radius: 50%;
		background: var(--np-bg);
	}
	.dot.is-good {
		background: var(--np-lime-ink);
	}
	.dot.is-live {
		background: var(--np-ink);
	}
	.dot.is-away {
		box-shadow: inset 0 0 0 1.6px var(--np-ink-2);
	}
	.dot.is-warn {
		background: var(--np-amber);
	}
	.dot.is-warn-ring {
		box-shadow: inset 0 0 0 1.6px var(--np-amber);
	}
	.dot.is-off {
		box-shadow: inset 0 0 0 1.6px var(--np-line-strong);
	}
	@media (forced-colors: active) {
		.dot {
			forced-color-adjust: none;
			border-color: Canvas;
		}
	}
</style>
