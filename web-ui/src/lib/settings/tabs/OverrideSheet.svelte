<!--
  A device's or trunk's own media settings (server.config). A new one
  picks the device or trunk first. Every field left on the default takes
  the setting of the device's kind, or of trunks; SRTP needs TLS, so it is
  offered only to a device or trunk on TLS.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		listDevicesBrief,
		listTrunksBrief,
		setMediaOverride,
		type DeviceBrief,
		type MediaCodec,
		type MediaOverride,
		type MediaProfile,
		type TrunkBrief
	} from '#lib/api/media.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import CodecOrder from '#lib/media/CodecOrder.svelte';
	import { DTMF_KEY, MODE_KEY, NAT_KEY, TARGET_KEY } from '#lib/media/media.ts';
	import { withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import ChoiceList from '#lib/ui/ChoiceList.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	let {
		override,
		codecs,
		dtmfModes,
		onclose,
		onsaved
	}: {
		override: MediaOverride | null;
		codecs: readonly MediaCodec[];
		dtmfModes: readonly string[];
		onclose: () => void;
		onsaved: () => void;
	} = $props();

	// The sheet is made for one override and closed after a save.
	// svelte-ignore state_referenced_locally
	const initial = override;
	let devices = $state.raw<DeviceBrief[]>([]);
	let trunks = $state.raw<TrunkBrief[]>([]);

	$effect(() => {
		if (initial) return;
		untrack(() => {
			listDevicesBrief().then(
				(d) => (devices = d),
				() => (devices = [])
			);
			listTrunksBrief().then(
				(tr) => (trunks = tr),
				() => (trunks = [])
			);
		});
	});

	const form = createForm({
		initial: {
			target: (initial?.target ?? 'device') as 'device' | 'trunk',
			id: initial?.id ?? '',
			codecs: [...(initial?.codecs ?? [])],
			srtp: initial?.srtp ?? '',
			tls: initial?.tls ?? '',
			dtmf: initial?.dtmf ?? '',
			nat: initial?.nat ?? ''
		},
		validate: (v) => ({
			id: v.id ? undefined : t('media.override_pick'),
			srtp:
				!v.codecs.length && !v.srtp && !v.tls && !v.dtmf && !v.nat ? t('media.override_nothing') : undefined
		}),
		submit: async (v) => {
			const profile: MediaProfile = {
				codecs: v.codecs,
				srtp: v.srtp as MediaProfile['srtp'],
				tls: v.tls as MediaProfile['tls'],
				dtmf: v.dtmf as MediaProfile['dtmf'],
				nat: v.nat as MediaProfile['nat']
			};
			const saved = await withStepUp(() => setMediaOverride(v.target, v.id, profile));
			toast.success(t('media.override_saved', { name: saved.name }));
			onsaved();
		}
	});

	const transport = $derived(
		initial
			? ''
			: form.values.target === 'device'
				? (devices.find((d) => d.id === form.values.id)?.transport ?? '')
				: (trunks.find((tr) => tr.id === form.values.id)?.transport ?? '')
	);
	const choices = $derived(
		form.values.target === 'device'
			? devices.map((d) => ({
					value: d.id,
					label: `${d.name} (${t(TARGET_KEY[d.kind as keyof typeof TARGET_KEY] ?? 'media.target_sip')})`
				}))
			: trunks.map((tr) => ({ value: tr.id, label: tr.name }))
	);
	const withDefault = (keys: Record<string, string>, values: readonly string[]) => [
		{ value: '', label: t('media.as_default') },
		...values.map((v) => ({ value: v, label: t(keys[v] ?? v) }))
	];
	const srtpValues = $derived(
		transport && transport !== 'tls' && transport !== 'ws' ? ['off'] : ['off', 'optional', 'required']
	);
	const targetChoices = $derived([
		{
			value: 'device' as const,
			title: t('media.override_device'),
			description: t('media.override_device_hint')
		},
		{ value: 'trunk' as const, title: t('media.override_trunk'), description: t('media.override_trunk_hint') }
	]);
</script>

<Sheet
	class="override-sheet"
	title={initial ? t('media.override_edit_title') : t('media.override_add_title')}
	subtitle={initial?.name}
	status={form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		{#if !initial}
			<ChoiceList
				type="radio"
				label={t('media.override_for')}
				name="override-target"
				choices={targetChoices}
				bind:value={form.values.target}
				onchange={() => (form.values.id = '')}
			/>
			<Field
				label={form.values.target === 'device' ? t('media.override_device') : t('media.override_trunk')}
				error={form.errors.id}
				required
			>
				{#snippet children(f)}<Select
						{...f}
						data-autofocus
						options={[{ value: '', label: t('media.override_choose') }, ...choices]}
						bind:value={form.values.id}
					/>{/snippet}
			</Field>
		{/if}
		<Field label={t('media.codecs')} hint={t('media.override_codecs_hint')}>
			{#snippet children(f)}<CodecOrder
					id={f.id}
					describedby={f.describedby}
					value={form.values.codecs}
					{codecs}
					allowEmpty
					onchange={(next) => (form.values.codecs = next)}
				/>{/snippet}
		</Field>
		<Field label={t('media.srtp')} hint={t('media.srtp_help')} error={form.errors.srtp} width="medium">
			{#snippet children(f)}<Select
					{...f}
					options={withDefault(MODE_KEY, srtpValues)}
					bind:value={form.values.srtp}
				/>{/snippet}
		</Field>
		<Field label={t('media.tls')} hint={t('media.tls_help')} width="medium">
			{#snippet children(f)}<Select
					{...f}
					options={withDefault(MODE_KEY, ['off', 'optional', 'required'])}
					bind:value={form.values.tls}
				/>{/snippet}
		</Field>
		<Field label={t('media.dtmf')} hint={t('media.dtmf_help')} width="medium">
			{#snippet children(f)}<Select
					{...f}
					options={withDefault(DTMF_KEY, dtmfModes)}
					bind:value={form.values.dtmf}
				/>{/snippet}
		</Field>
		<Field label={t('media.nat')} hint={t('media.nat_help')} width="medium">
			{#snippet children(f)}<Select
					{...f}
					options={withDefault(
						NAT_KEY,
						form.values.target === 'trunk' ? ['auto', 'off'] : ['auto', 'off', 'ice']
					)}
					bind:value={form.values.nat}
				/>{/snippet}
		</Field>
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('media.override_save')}</Button
		>
	{/snippet}
</Sheet>
