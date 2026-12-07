<!--
  The play bar of a voicemail message or a recording: a round play button,
  the position, a slider to seek and the length, in one row. It streams
  `src` (the server answers ranges). `length` is the server's length in
  seconds until the audio says its own. `onplay` runs the first time it
  plays (a message counts as heard).
-->
<script lang="ts">
	import { formatClock } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Glyph from './Glyph.svelte';

	interface Props {
		src: string;
		length: number;
		onplay?: () => void;
	}

	let { src, length, onplay }: Props = $props();

	let audio = $state<HTMLAudioElement | null>(null);
	let playing = $state(false);
	let position = $state(0);
	let duration = $state(0);
	let played = false;

	const total = $derived(Math.max(1, Math.round(duration || length)));
	const clock = (s: number) => formatClock(Math.round(s), { pad: true });

	function toggle() {
		const a = audio;
		if (!a) return;
		if (a.paused) {
			if (a.ended) a.currentTime = 0;
			void a.play().catch(() => (playing = false));
		} else a.pause();
	}
</script>

<div class="np-player">
	<button
		type="button"
		class="play"
		aria-label={playing ? t('caller.player.pause') : t('caller.player.play')}
		onclick={toggle}><Glyph name={playing ? 'pause' : 'play'} /></button
	>
	<span class="time">{clock(position)}</span>
	<input
		type="range"
		min="0"
		max={total}
		step="1"
		value={Math.round(position)}
		aria-label={t('caller.player.position')}
		aria-valuetext={t('caller.player.position_of', { position: clock(position), length: clock(total) })}
		oninput={(e) => {
			const v = Number((e.currentTarget as HTMLInputElement).value);
			position = v;
			if (audio) audio.currentTime = v;
		}}
	/>
	<span class="time">{clock(total)}</span>
	<audio
		bind:this={audio}
		{src}
		preload="none"
		onplay={() => {
			playing = true;
			if (!played) {
				played = true;
				onplay?.();
			}
		}}
		onpause={() => (playing = false)}
		onended={() => (playing = false)}
		ontimeupdate={() => (position = audio?.currentTime ?? 0)}
		onloadedmetadata={() => (duration = Number.isFinite(audio?.duration) ? (audio?.duration ?? 0) : 0)}
	></audio>
</div>

<style>
	.np-player {
		display: grid;
		grid-template-columns: var(--np-touch) auto minmax(0, 1fr) auto;
		align-items: center;
		gap: var(--np-space-3);
		margin: var(--np-space-2) 0;
	}
	.play {
		display: grid;
		place-items: center;
		width: var(--np-touch);
		height: var(--np-touch);
		padding: 0;
		border: 1px solid var(--np-line-strong);
		border-radius: 50%;
		background: none;
		color: var(--np-ink);
		cursor: pointer;
	}
	.play:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	input {
		width: 100%;
		height: var(--np-touch);
		margin: 0;
		accent-color: var(--np-ink);
		cursor: pointer;
	}
	.time {
		color: var(--np-ink-2);
		font-size: var(--np-size-1);
		font-variant-numeric: var(--np-numbers);
	}
	@media (hover: hover) {
		.play:hover {
			background: var(--np-hover);
		}
	}
</style>
