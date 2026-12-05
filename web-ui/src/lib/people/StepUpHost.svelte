<!--
  The step-up dialog (lib/people/step-up.svelte.ts): one per page that
  sends a request the server may answer with step_up_required. It asks
  for the person's password, and the code of the second factor when the
  account has one (GET /api/me says), proves them with
  POST /api/auth/step-up and hands the answer back to withStepUp, which
  sends the request again. Cancel ends the action without a message.

  An account that signs in through an OpenID Connect provider has no
  password here: the dialog sends it to the provider to sign in again
  (GET /api/auth/oidc/step-up), which brings it back to this page with
  ?step_up=done or ?step_up=failed. The page then says so once; the
  person does the change again within five minutes.
-->
<script lang="ts">
	import { onMount, untrack } from 'svelte';
	import { getMe, stepUp } from '#lib/api/me.ts';
	import { stepUpHref } from '#lib/identity/identity.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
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
	/** The provider an account signs in through, '' for a password here */
	let provider = $state('');

	$effect(() => {
		if (!stepUpRequest.open) return;
		untrack(() => {
			needsCode = null;
			provider = '';
			form.reset({ password: '', code: '' });
			// Without the answer the field shows: a code the account lacks is not asked for by the server
			getMe().then(
				(me) => {
					needsCode = me.second_factor !== '' && me.identity_source !== 'oidc';
					if (me.identity_source === 'oidc') provider = me.identity_provider_name || '?';
				},
				() => (needsCode = true)
			);
		});
	});

	/* Back from the provider: say how it went, once */
	onMount(() => {
		const url = new URL(location.href);
		const result = url.searchParams.get('step_up');
		if (result !== 'done' && result !== 'failed') return;
		url.searchParams.delete('step_up');
		history.replaceState(history.state, '', url.pathname + url.search + url.hash);
		if (result === 'done') toast.success(t('identity.step_up_done'));
		else toast.error(t('identity.step_up_failed'));
	});

	function toProvider() {
		location.assign(stepUpHref(location.pathname + location.search));
	}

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
		{#if provider}
			<p class="step-up-provider">{t('identity.step_up_provider', { name: provider })}</p>
		{:else}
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
		{/if}
		{#snippet footer()}
			<Button onclick={() => stepUpRequest.finish(false)}>{t('common.cancel')}</Button>
			{#if provider}
				<Button variant="primary" onclick={toProvider}>{t('identity.step_up_continue')}</Button>
			{:else}
				<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('stepup.confirm')}</Button>
			{/if}
		{/snippet}
	</Dialog>
{/if}

<style>
	.step-up-provider {
		margin: 0;
		max-width: var(--measure);
	}
	.step-up-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
</style>
