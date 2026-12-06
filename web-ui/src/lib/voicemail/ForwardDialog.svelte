<!--
  Forward a copy of a message to another box: the person's other boxes,
  and with voicemail.view every box it reaches.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { forwardMessage, listBoxes, type Box, type Message, type MyBox } from '#lib/api/voicemail.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { can } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Select from '#lib/ui/Select.svelte';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { boxLabel } from './voicemail.ts';

	interface Props {
		message: Message;
		box: MyBox;
		boxes: readonly MyBox[];
		onclose: () => void;
		onforwarded: () => void;
	}

	let { message, box, boxes, onclose, onforwarded }: Props = $props();

	let more = $state.raw<Box[]>([]);
	$effect(() => {
		if (!can('voicemail.view')) return;
		untrack(() => {
			listBoxes({ limit: 500, offset: 0 })
				.then((p) => (more = p.items))
				.catch(() => (more = []));
		});
	});

	const options = $derived.by(() => {
		// eslint-disable-next-line svelte/prefer-svelte-reactivity -- local to this derivation
		const seen = new Set<string>([box.id]);
		const out: { value: string; label: string }[] = [{ value: '', label: t('voicemail.forward_pick') }];
		for (const b of [...boxes, ...more]) {
			if (seen.has(b.id) || !b.enabled) continue;
			seen.add(b.id);
			out.push({ value: b.id, label: boxLabel(b) });
		}
		return out;
	});

	let target = $state('');
	let busy = $state(false);
	let error = $state('');

	async function send(e: SubmitEvent) {
		e.preventDefault();
		if (!target) {
			error = t('voicemail.forward_pick');
			return;
		}
		busy = true;
		error = '';
		try {
			await forwardMessage(message.id, target);
			toast.success(
				t('voicemail.forwarded_done', { box: options.find((o) => o.value === target)?.label ?? '' })
			);
			onforwarded();
			onclose();
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('voicemail.action_failed');
		} finally {
			busy = false;
		}
	}
</script>

<Dialog title={t('voicemail.forward_title')} {onclose}>
	<form id="forward-form" onsubmit={send} novalidate>
		<Field label={t('voicemail.forward_to')} hint={t('voicemail.forward_hint')}>
			{#snippet children(f)}<Select {...f} class="forward-target" {options} bind:value={target} />{/snippet}
		</Field>
		<FormStatus tone={error ? 'error' : 'neutral'} message={error} />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form="forward-form" {busy}>{t('voicemail.forward')}</Button>
	{/snippet}
</Dialog>
