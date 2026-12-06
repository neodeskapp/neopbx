<!--
  Log someone in at a shared phone (device.edit). The extension must be
  allowed to; the server says so when it is not.
-->
<script lang="ts">
	import { loginDesk, type ExtensionChoice, type HotDeskDevice } from '#lib/api/hotdesk.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Select from '#lib/ui/Select.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';

	interface Props {
		desk: HotDeskDevice;
		extensions: ExtensionChoice[];
		onclose: () => void;
		onsaved: (d: HotDeskDevice) => void;
	}

	let { desk, extensions, onclose, onsaved }: Props = $props();

	const options = $derived([
		{ value: '', label: t('hotdesk.pick_extension') },
		...extensions.map((x) => ({
			value: x.id,
			label: t('parking.extension_option', { number: x.number, name: x.name })
		}))
	]);

	const form = createForm({
		initial: { extension_id: '' },
		validate: (v) => ({ extension_id: v.extension_id ? undefined : t('hotdesk.extension_required') }),
		submit: async (v) => {
			onsaved(await loginDesk(desk.device_id, v.extension_id));
			onclose();
		}
	});
</script>

<Dialog title={t('hotdesk.login_title', { name: desk.name })} {onclose} beforeclose={() => !form.busy}>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field
			label={t('hotdesk.extension')}
			hint={t('hotdesk.login_hint')}
			error={form.errors.extension_id}
			width="medium"
		>
			{#snippet children(f)}<Select
					{...f}
					data-autofocus
					{options}
					bind:value={form.values.extension_id}
				/>{/snippet}
		</Field>
		<FormStatus message={form.status.state === 'error' ? form.status.message : ''} tone="error" />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy} icon="login"
			>{t('hotdesk.login')}</Button
		>
	{/snippet}
</Dialog>
