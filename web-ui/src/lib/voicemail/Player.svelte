<!--
  Plays a recording the server streams (a voicemail message or a
  greeting): the browser's own player, which seeks through Range requests,
  has keyboard controls and names its buttons for screen readers.
  `label` names it; `onplay` runs the first time it starts playing.
-->
<script lang="ts">
	interface Props {
		src: string;
		label: string;
		onplay?: () => void;
		class?: string;
	}

	let { src, label, onplay, class: cls = '' }: Props = $props();

	let played = false;
	function started() {
		if (played) return;
		played = true;
		onplay?.();
	}
</script>

<audio class="player {cls}" controls preload="none" {src} aria-label={label} onplay={started}></audio>

<style>
	.player {
		display: block;
		inline-size: 100%;
		max-inline-size: var(--measure);
		min-block-size: 44px;
	}
</style>
