<!--
  A level meter for the chosen microphone: Test microphone opens it, shows
  how loud it hears (a meter with the share in words) and Stop closes it
  again, so the browser's recording mark goes away.
-->
<script lang="ts">
	import { formatPercent } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Meter from '#lib/ui/Meter.svelte';
	import { levelOf } from './audio.ts';

	let { deviceId }: { deviceId: string } = $props();

	let running = $state(false);
	let level = $state(0);
	let error = $state('');
	let stop: (() => void) | null = null;

	async function start() {
		error = '';
		try {
			const stream = await navigator.mediaDevices.getUserMedia({
				audio: deviceId ? { deviceId: { exact: deviceId } } : true
			});
			const ctx = new AudioContext();
			const source = ctx.createMediaStreamSource(stream);
			const analyser = ctx.createAnalyser();
			analyser.fftSize = 1024;
			source.connect(analyser);
			const buf = new Float32Array(analyser.fftSize);
			let frame = 0;
			const tick = () => {
				analyser.getFloatTimeDomainData(buf);
				level = levelOf(buf);
				frame = requestAnimationFrame(tick);
			};
			tick();
			running = true;
			stop = () => {
				cancelAnimationFrame(frame);
				stream.getTracks().forEach((tr) => tr.stop());
				void ctx.close();
				running = false;
				level = 0;
			};
		} catch {
			error = t('softphone.error.microphone_unavailable');
		}
	}

	$effect(() => () => stop?.());
</script>

<div class="mic">
	{#if running}
		<Meter value={level} text={formatPercent(level / 100)} high={101} full={101} />
		<Button size="sm" icon="pause" onclick={() => stop?.()}>{t('webcaller.settings.stop_test')}</Button>
	{:else}
		<Button size="sm" icon="mic" onclick={() => void start()}>{t('webcaller.settings.test_mic')}</Button>
	{/if}
	{#if error}<FormStatus message={error} tone="error" />{/if}
</div>

<style>
	.mic {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-3);
	}
</style>
