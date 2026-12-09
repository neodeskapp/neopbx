<!--
  Plays a recording the server streams (a voicemail message or a
  greeting) with the large play key and seek track of AudioPlayer; the
  route answers ranges, so it can jump. `label` names it; `onplay` runs the
  first time it starts playing.
-->
<script lang="ts">
	import AudioPlayer from '#lib/media/AudioPlayer.svelte';

	interface Props {
		src: string;
		label: string;
		onplay?: () => void;
		class?: string;
	}

	let { src, label, onplay, class: cls = '' }: Props = $props();
</script>

<AudioPlayer {src} {label} {onplay} preload="none" class={cls} />
