<!--
  The hot desking dial code (server.config). One field. A browser session
  proves the password first (withStepUp, StepUpHost on the page).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { updateDeskSettings } from '#lib/api/hotdesk.ts';
	import { codeValid } from '#lib/callfeatures/pins.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { StepUpCancelled, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';

	let { code, onclose, onsaved }: { code: string; onclose: () => void; onsaved: (code: string) => void } =
		$props();

	const form = createForm({
		initial: untrack(() => ({ dial_code: code })),
		validate: (v) => ({
			dial_code: codeValid(v.dial_code.trim()) ? undefined : t('api_errors.dial_code_invalid')
		}),
		submit: async (v) => {
			let saved;
			try {
				saved = await withStepUp(() => updateDeskSettings(v.dial_code.trim()));
			} catch (err) {
				if (err instanceof StepUpCancelled) return;
				throw err;
			}
			onsaved(saved.dial_code);
			onclose();
		}
	});
</script>

<Dialog title={t('hotdesk.code_title')} size="small" {onclose} beforeclose={() => !form.busy}>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field
			label={t('hotdesk.code')}
			hint={t('hotdesk.code_hint')}
			error={form.errors.dial_code}
			width="short"
		>
			{#snippet children(f)}<Input
					{...f}
					data-autofocus
					class="mono"
					bind:value={form.values.dial_code}
				/>{/snippet}
		</Field>
		<FormStatus message={form.status.state === 'error' ? form.status.message : ''} tone="error" />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('hotdesk.code_save')}</Button>
	{/snippet}
</Dialog>
