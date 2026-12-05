<!--
  The step-up dialog (lib/people/step-up.svelte.ts): one per page that
  sends a request the server may answer with step_up_required. It asks
  for the person's password, and the code of the second factor when the
  account has one (GET /api/me says), proves them with
  POST /api/auth/step-up and hands the answer back to withStepUp, which
  sends the request again. Cancel ends the action without a message.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { getMe, stepUp } from '#lib/api/me.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import { createForm, FormError } from '#lib/ui/form.svelte.ts';
	import { stepUpRequest } from './step-up.svelte.ts';

	/** null while it is not known; then whether the code field shows */
	let needsCode = $state<boolean | null>(null);

	$effect(() => {
		if (!stepUpRequest.open) return;
		untrack(() => {
			needsCode = null;
			form.reset({ password: '', code: '' });
			// Without the answer the field shows: a code the account lacks is not asked for by the server
			getMe().then(
				(me) => (needsCode = me.second_factor !== ''),
				() => (needsCode = true)
			);
		});
	});

	const form = createForm({
		initial: { password: '', code: '' },
		validate: (v) => ({
			password: v.password ? undefined : t('stepup.password_required'),
			code: needsCode && !v.code.trim() ? t('stepup.code_required') : undefined
		}),
		submit: async (v) => {
			try {
				await stepUp(v.password, needsCode ? v.code.trim() : undefined);
			} catch (err) {
				throw new FormError(err instanceof Error ? err.message : t('stepup.failed'), 'password');
			}
			stepUpRequest.finish(true);
		}
	});
</script>

{#if stepUpRequest.open}
	<Dialog
		class="step-up-dialog"
		title={t('stepup.title')}
		message={t('stepup.message')}
		beforeclose={() => !form.busy}
		onclose={() => stepUpRequest.finish(false)}
	>
		<form id={form.id} class="step-up-form" onsubmit={form.onsubmit} novalidate>
			<Field label={t('stepup.password')} error={form.errors.password}>
				{#snippet children(f)}<Input
						{...f}
						type="password"
						autocomplete="current-password"
						data-autofocus
						bind:value={form.values.password}
					/>{/snippet}
			</Field>
			{#if needsCode}
				<Field label={t('stepup.code')} hint={t('stepup.code_hint')} error={form.errors.code} width="short">
					{#snippet children(f)}<Input
							{...f}
							inputmode="numeric"
							autocomplete="one-time-code"
							bind:value={form.values.code}
						/>{/snippet}
				</Field>
			{/if}
			<FormStatus status={form.status} />
		</form>
		{#snippet footer()}
			<Button onclick={() => stepUpRequest.finish(false)}>{t('common.cancel')}</Button>
			<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('stepup.confirm')}</Button>
		{/snippet}
	</Dialog>
{/if}

<style>
	.step-up-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
</style>
