<!--
  Plays audio the server streams (a call's recording, a voicemail message,
  a greeting): a round play key of 56 px and a seek track that is 6 px to
  see and 32 px tall to grab, with the time played and the length under it,
  so play and seek are easy to hit. The route answers ranges, so the track
  can jump. `speed` adds a key that steps 1x, 1.5x and 2x; `download` adds a
  Download link. `currentTime` and `playing` can be bound; `seek()` jumps
  and plays (a transcript line does that). `onplay` runs the first time it
  starts; `length` is the length in seconds the page knows before the file
  says it.
-->
<script lang="ts">
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { formatCallClock } from '#lib/supervisor/calls-view.ts';
	import Icon from '#lib/ui/Icon.svelte';

	interface Props {
		src: string;
		/** Names the player for screen readers: what plays */
		label: string;
		length?: number;
		speed?: boolean;
		download?: { href: string; name: string } | null;
		preload?: 'none' | 'metadata';
		currentTime?: number;
		playing?: boolean;
		failed?: boolean;
		onplay?: () => void;
		class?: string;
	}

	let {
		src,
		label,
		length = 0,
		speed = false,
		download = null,
		preload = 'metadata',
		currentTime = $bindable(0),
		playing = $bindable(false),
		failed = $bindable(false),
		onplay,
		class: cls = ''
	}: Props = $props();

	let audio = $state<HTMLAudioElement | null>(null);
	let fileLength = $state(0);
	let rate = $state<1 | 1.5 | 2>(1);
	let played = false;

	const total = $derived(fileLength > 0 ? fileLength : length);
	const progress = $derived(total > 0 ? Math.min(100, (currentTime / total) * 100) : 0);

	function toggle() {
		if (!audio) return;
		if (audio.paused) void audio.play().catch(() => undefined);
		else audio.pause();
	}

	/** Jumps to a second and plays from there */
	export function seek(seconds: number) {
		currentTime = seconds;
		if (!audio) return;
		audio.currentTime = seconds;
		if (audio.paused) void audio.play().catch(() => undefined);
	}

	function onSeek(e: Event) {
		const value = Number((e.currentTarget as HTMLInputElement).value);
		currentTime = value;
		if (audio) audio.currentTime = value;
	}

	function stepSpeed() {
		rate = rate === 1 ? 1.5 : rate === 1.5 ? 2 : 1;
		if (audio) audio.playbackRate = rate;
	}
</script>

<div class={['audio-player', cls]} role="group" aria-label={label}>
	<audio
		bind:this={audio}
		{src}
		{preload}
		onloadedmetadata={() => {
			if (!audio) return;
			audio.playbackRate = rate;
			if (Number.isFinite(audio.duration) && audio.duration > 0) fileLength = audio.duration;
		}}
		ontimeupdate={() => {
			if (audio) currentTime = audio.currentTime;
		}}
		onplay={() => {
			if (audio) audio.playbackRate = rate;
			playing = true;
			if (!played) {
				played = true;
				onplay?.();
			}
		}}
		onpause={() => (playing = false)}
		onended={() => (playing = false)}
		onerror={() => (failed = true)}
	></audio>

	<button
		type="button"
		class="play-key"
		aria-label={playing ? t('supervisor.player_pause') : t('supervisor.player_play')}
		onclick={toggle}
	>
		{#if playing}
			<svg viewBox="0 0 24 24" width="24" height="24" fill="currentColor" aria-hidden="true">
				<rect x="6" y="5" width="4" height="14" rx="1" />
				<rect x="14" y="5" width="4" height="14" rx="1" />
			</svg>
		{:else}
			<svg viewBox="0 0 24 24" width="24" height="24" fill="currentColor" aria-hidden="true">
				<polygon points="7 5 19 12 7 19 7 5" />
			</svg>
		{/if}
	</button>

	<div class="track-col">
		<input
			type="range"
			class="track"
			aria-label={t('supervisor.player_position')}
			aria-valuetext={formatCallClock(currentTime)}
			min={0}
			max={total || 1}
			step={0.1}
			value={currentTime}
			style:--prog="{progress}%"
			oninput={onSeek}
		/>
		<div class="times">
			<span>{formatCallClock(currentTime)}</span>
			<span>{formatCallClock(total)}</span>
		</div>
	</div>

	{#if speed}
		<button type="button" class="text-key" title={t('supervisor.player_speed')} onclick={stepSpeed}>
			<span class="sr-only">{t('supervisor.player_speed')}</span>
			{t('supervisor.player_speed_value', { rate: formatNumber(rate) })}
		</button>
	{/if}
	{#if download}
		<a class="text-key" href={download.href} download={download.name}>
			<Icon name="download" />
			{t('recordings.download')}
		</a>
	{/if}
</div>

<style>
	.audio-player {
		display: flex;
		align-items: center;
		gap: 8px 16px;
		flex-wrap: wrap;
		max-inline-size: 720px;
	}
	.play-key {
		display: grid;
		place-items: center;
		flex: none;
		width: 56px;
		height: 56px;
		border: 0;
		border-radius: 50%;
		background: var(--np-ink);
		color: var(--np-inverse);
		cursor: pointer;
		transition:
			background-color var(--np-motion-fill) var(--np-ease-out),
			transform var(--np-motion-press) var(--np-ease-out);
	}
	.play-key:hover {
		background: var(--np-ink-2);
	}
	.play-key:active {
		transform: scale(var(--np-press-scale));
	}
	.play-key:focus-visible,
	.track:focus-visible,
	.text-key:focus-visible {
		outline: 2px solid var(--np-focus);
		outline-offset: 2px;
	}
	.track-col {
		flex: 1 1 200px;
		display: grid;
		gap: 2px;
		min-width: 0;
	}
	/* The track is 6 px, drawn in the middle of a 32 px tall target */
	.track {
		-webkit-appearance: none;
		appearance: none;
		width: 100%;
		height: 32px;
		margin: 0;
		border-radius: 999px;
		background: linear-gradient(
				to right,
				var(--np-ink) 0%,
				var(--np-ink) var(--prog, 0%),
				var(--np-line-strong) var(--prog, 0%),
				var(--np-line-strong) 100%
			)
			center / 100% 6px no-repeat;
		cursor: pointer;
	}
	.track::-webkit-slider-thumb {
		-webkit-appearance: none;
		appearance: none;
		width: 20px;
		height: 20px;
		border-radius: 50%;
		background: var(--np-ink);
		border: 2px solid var(--np-bg);
		box-shadow: 0 0 0 1px var(--np-ink);
	}
	.track::-moz-range-thumb {
		width: 20px;
		height: 20px;
		border-radius: 50%;
		background: var(--np-ink);
		border: 2px solid var(--np-bg);
		box-shadow: 0 0 0 1px var(--np-ink);
	}
	.times {
		display: flex;
		justify-content: space-between;
		font-size: 12px;
		color: var(--np-ink-2);
		font-variant-numeric: var(--np-numbers);
	}
	.text-key {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		min-height: 44px;
		padding: 0 10px;
		border: 0;
		border-radius: var(--radius);
		background: none;
		color: var(--np-ink);
		font: inherit;
		font-size: 14px;
		font-weight: 500;
		font-variant-numeric: var(--np-numbers);
		text-decoration: none;
		cursor: pointer;
	}
	.text-key:hover {
		background: var(--np-hover);
	}
	@media (forced-colors: active) {
		.play-key {
			border: 1px solid ButtonText;
		}
	}
</style>
