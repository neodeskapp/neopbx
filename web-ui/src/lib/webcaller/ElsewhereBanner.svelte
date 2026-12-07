<!--
  A call of the person on another of their devices (docs/own-devices.md):
  "In a call with Ben Kohl on Desk phone." and Take it here, which rings
  this device with the take mark; the softphone answers it by itself and
  the other device lets go. The line under it says how the take goes.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import type { CallMove, OwnCall } from '#lib/api/owndevices.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Notice from '#lib/ui/Notice.svelte';

	let {
		call,
		name,
		move = null,
		canTake,
		ontake
	}: {
		call: OwnCall;
		/** Who the person talks to there */
		name: string;
		/** The newest move of this call, from the live events */
		move?: CallMove | null;
		/** This device is registered and may take calls */
		canTake: boolean;
		ontake: () => Promise<unknown>;
	} = $props();

	let busy = $state(false);
	let error = $state('');

	const taking = $derived(move?.take === true && move.state === 'ringing');
	const failed = $derived(move?.take === true && move.state === 'failed');
	const device = $derived(call.device_name || call.device_id);
	const status = $derived.by((): { message: string; tone: 'neutral' | 'error' } => {
		if (error) return { message: error, tone: 'error' };
		if (taking) return { message: t('webcaller.elsewhere.taking'), tone: 'neutral' };
		if (failed) return { message: t('webcaller.elsewhere.take_failed', { device }), tone: 'error' };
		return { message: '', tone: 'neutral' };
	});

	async function take() {
		busy = true;
		error = '';
		try {
			await ontake();
		} catch (err) {
			error =
				err instanceof ApiError && err.message
					? err.message
					: t('webcaller.elsewhere.take_failed', { device });
		} finally {
			busy = false;
		}
	}
</script>

<Notice tone="info" message={t('webcaller.elsewhere.banner', { name, device })}>
	<Button
		size="sm"
		icon="call_received"
		busy={busy || taking}
		disabled={!canTake || taking}
		onclick={() => void take()}>{t('webcaller.elsewhere.take')}</Button
	>
	<FormStatus message={status.message} tone={status.tone} />
</Notice>
