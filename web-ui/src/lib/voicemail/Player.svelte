<!--
  Plays a recording the server streams (a voicemail message or a
  greeting) with the large play key and seek track of AudioPlayer; the
  route answers ranges, so it can jump, and has the speed key. `label`
  names it; `length` is shown before the file loads (without it the player
  asks for the file's length); `file` adds Download;
  `onplay` runs the first time it starts playing.
-->
<script lang="ts">
	import AudioPlayer from '#lib/media/AudioPlayer.svelte';

	interface Props {
		src: string;
		label: string;
		/** The length in seconds, shown before the file has loaded */
		length?: number;
		/** The file name to save as: adds Download */
		file?: string;
		onplay?: () => void;
		class?: string;
	}

	let { src, label, length = 0, file = '', onplay, class: cls = '' }: Props = $props();
</script>

<AudioPlayer
	{src}
	{label}
	{length}
	{onplay}
	speed
	download={file ? { href: src, name: file } : null}
	preload={length ? 'none' : 'metadata'}
	class={cls}
/>
