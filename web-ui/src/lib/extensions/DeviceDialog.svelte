<!--
  Add a device to an extension, or change one (device.edit). Adding asks
  for the name, the kind and the transport (WebSocket only for the web
  caller and the apps); the server makes the SIP password and the page
  shows it once (CredentialsDialog). Changing a device sets its name,
  transport, emergency caller ID and whether it is on; its kind stays.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		DEVICE_KINDS,
		createDevice,
		updateDevice,
		type Device,
		type DeviceKind,
		type DeviceSecret,
		type Transport
	} from '#lib/api/extensions.ts';
	import {
		DEVICE_KIND_HINT_KEY,
		DEVICE_KIND_KEY,
		TRANSPORT_KEY,
		defaultTransport,
		transportsFor
	} from '#lib/extensions/labels.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Switch from '#lib/ui/Switch.svelte';
	import { FormError, createForm } from '#lib/ui/form.svelte.ts';
	import { StepUpCancelled, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		extensionId: string;
		/** null adds a device */
		device: Device | null;
		onclose: () => void;
		/** A new device comes with its password */
		oncreated: (d: DeviceSecret) => void;
		onsaved: (d: Device) => void;
	}

	let { extensionId, device, onclose, oncreated, onsaved }: Props = $props();

	const adding = untrack(() => device === null);

	const form = createForm({
		initial: untrack(() => ({
			name: device?.name ?? t(DEVICE_KIND_KEY.desk_phone),
			kind: (device?.kind ?? 'desk_phone') as DeviceKind,
			transport: (device?.transport ?? 'udp') as Transport,
			emergency_caller_id: device?.emergency_caller_id ?? '',
			enabled: device?.enabled ?? true
		})),
		validate: (v) => ({
			name: v.name.trim() ? undefined : t('extensions.name_required'),
			emergency_caller_id:
				!v.emergency_caller_id.trim() || /^\+[1-9]\d{4,14}$/.test(v.emergency_caller_id.trim())
					? undefined
					: t('extensions.e164_invalid')
		}),
		submit: async (v) => {
			try {
				if (!device) {
					// A new device comes with a working SIP login: a browser session
					// proves the password first, as for Show password.
					const made = await withStepUp(() =>
						createDevice({
							extension_id: extensionId,
							name: v.name.trim(),
							kind: v.kind,
							transport: v.transport
						})
					);
					oncreated(made);
					return;
				}
				const saved = await updateDevice(device.id, {
					name: v.name.trim(),
					transport: v.transport,
					emergency_caller_id: v.emergency_caller_id.trim(),
					enabled: v.enabled
				});
				onsaved(saved);
				toast.success(t('extensions.device_saved', { name: saved.name }));
				onclose();
			} catch (err) {
				if (err instanceof StepUpCancelled) return;
				if (err instanceof ApiError && err.code === 'transport_invalid')
					throw new FormError(err.message, 'transport');
				throw err;
			}
		}
	});

	// Another kind takes its own transport, and its name while the name is the old kind's
	let lastKind: DeviceKind = untrack(() => form.values.kind);
	function pickKind(kind: DeviceKind) {
		if (form.values.name === t(DEVICE_KIND_KEY[lastKind])) form.values.name = t(DEVICE_KIND_KEY[kind]);
		form.values.kind = kind;
		form.values.transport = defaultTransport(kind);
		lastKind = kind;
	}

	const kindOptions = $derived(DEVICE_KINDS.map((k) => ({ value: k, label: t(DEVICE_KIND_KEY[k]) })));
	const transportOptions = $derived(
		transportsFor(form.values.kind).map((tr) => ({ value: tr, label: t(TRANSPORT_KEY[tr]) }))
	);
</script>

<Dialog
	class="device-dialog"
	title={adding
		? t('extensions.device_add_title')
		: t('extensions.device_edit_title', { name: device?.name ?? '' })}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		{#if adding}
			<Field label={t('extensions.device_kind')} hint={t(DEVICE_KIND_HINT_KEY[form.values.kind])}>
				{#snippet children(f)}<Select
						{...f}
						options={kindOptions}
						value={form.values.kind}
						onchange={(e) => pickKind(e.currentTarget.value as DeviceKind)}
					/>{/snippet}
			</Field>
		{/if}
		<Field label={t('extensions.device_name')} error={form.errors.name} required>
			{#snippet children(f)}<Input
					{...f}
					autocomplete="off"
					data-autofocus
					bind:value={form.values.name}
				/>{/snippet}
		</Field>
		<Field
			label={t('extensions.device_transport')}
			hint={t('extensions.device_transport_hint')}
			error={form.errors.transport}
		>
			{#snippet children(f)}<Select
					{...f}
					options={transportOptions}
					bind:value={form.values.transport}
				/>{/snippet}
		</Field>
		{#if !adding}
			<Field
				label={t('extensions.emergency_caller_id')}
				hint={t('extensions.device_emergency_hint')}
				error={form.errors.emergency_caller_id}
				width="medium"
			>
				{#snippet children(f)}<Input
						{...f}
						autocomplete="off"
						bind:value={form.values.emergency_caller_id}
					/>{/snippet}
			</Field>
			<Switch
				label={t('extensions.device_enabled')}
				hint={t('extensions.device_enabled_hint')}
				bind:checked={form.values.enabled}
			/>
		{/if}
		<FormStatus status={form.status} />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}
			>{adding ? t('extensions.device_add') : t('extensions.save')}</Button
		>
	{/snippet}
</Dialog>
