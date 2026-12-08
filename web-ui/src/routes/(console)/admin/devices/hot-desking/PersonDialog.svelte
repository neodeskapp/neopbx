<!--
  Who may log in at shared phones (extension.edit): allow an extension and
  set its PIN. The PIN is typed, never shown; empty keeps the one it has.
-->
<script lang="ts">
	import { getDeskUser, updateDeskUser, type ExtensionChoice } from '#lib/api/hotdesk.ts';
	import { PIN_PROBLEM_KEY, pinProblem } from '#lib/callfeatures/pins.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';

	interface Props {
		extensions: ExtensionChoice[];
		onclose: () => void;
		ondone: (text: string) => void;
	}

	let { extensions, onclose, ondone }: Props = $props();

	const options = $derived([
		{ value: '', label: t('hotdesk.pick_extension') },
		...extensions.map((x) => ({
			value: x.id,
			label: t('parking.extension_option', { number: x.number, name: x.name })
		}))
	]);

	let hasPin = $state<boolean | null>(null);

	const form = createForm({
		initial: { extension_id: '', allowed: true, pin: '' },
		validate: (v) => {
			const p = v.pin ? pinProblem(v.pin) : null;
			return {
				extension_id: v.extension_id ? undefined : t('hotdesk.extension_required'),
				pin: p
					? t(PIN_PROBLEM_KEY[p])
					: !v.pin && v.allowed && hasPin === false
						? t('hotdesk.pin_needed')
						: undefined
			};
		},
		submit: async (v) => {
			const saved = await updateDeskUser(
				v.extension_id,
				v.pin ? { allowed: v.allowed, pin: v.pin } : { allowed: v.allowed }
			);
			const x = extensions.find((e) => e.id === v.extension_id);
			ondone(
				t(saved.allowed ? 'hotdesk.person_allowed_done' : 'hotdesk.person_refused_done', {
					name: x?.name || x?.number || ''
				})
			);
			onclose();
		}
	});

	// What the chosen extension has now
	$effect(() => {
		const ext = form.values.extension_id;
		hasPin = null;
		if (!ext) return;
		const ctrl = new AbortController();
		getDeskUser(ext, ctrl.signal).then(
			(u) => {
				hasPin = u.has_pin;
				form.values.allowed = u.allowed || !u.has_pin;
			},
			() => (hasPin = null)
		);
		return () => ctrl.abort();
	});
</script>

<Dialog title={t('hotdesk.person_title')} {onclose} beforeclose={() => !form.busy}>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field label={t('hotdesk.extension')} error={form.errors.extension_id} width="medium">
			{#snippet children(f)}<Select
					{...f}
					data-autofocus
					{options}
					bind:value={form.values.extension_id}
				/>{/snippet}
		</Field>
		<Checkbox
			label={t('hotdesk.allowed')}
			hint={t('hotdesk.allowed_hint')}
			bind:checked={form.values.allowed}
		/>
		<Field
			label={t('hotdesk.pin')}
			hint={hasPin ? t('hotdesk.pin_keep_hint') : t('hotdesk.pin_hint')}
			error={form.errors.pin}
			width="short"
		>
			{#snippet children(f)}<Input
					{...f}
					type="password"
					inputmode="numeric"
					autocomplete="off"
					bind:value={form.values.pin}
				/>{/snippet}
		</Field>
		<FormStatus message={form.status.state === 'error' ? form.status.message : ''} tone="error" />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('hotdesk.person_save')}</Button
		>
	{/snippet}
</Dialog>
