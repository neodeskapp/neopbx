<!--
  The step-up dialog (lib/people/step-up.svelte.ts): one per page that
  sends a request the server may answer with step_up_required. It asks
  for the person's password, and the code of the authenticator app when
  the account has it (GET /api/me says), proves them with
  POST /api/auth/step-up and hands the answer back to withStepUp, which
  sends the request again. An account with a passkey can use it instead
  (Use a passkey): one that checks the person needs no password, a
  security key without a PIN needs the password typed first. An account
  whose only second factor is passkeys, at an address where passkeys do
  not work, types a recovery code. Cancel ends the action without a
  message.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { getMe, stepUp, stepUpWithPasskey, type Me } from '#lib/api/me.ts';
	import { PasskeyCancelled, passkeysSupported } from '#lib/api/passkeys.ts';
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
	/** The account can step up with a passkey here */
	let passkey = $state(false);
	/** The account's only second factor is passkeys: the passkey is the way, the password helps a key without a PIN */
	let passkeyOnly = $state(false);
	let passkeyBusy = $state(false);
	let passkeyError = $state('');

	/** What the dialog offers for an account */
	function choose(me: Me): void {
		passkey = me.second_factor_methods.includes('passkey') && me.passkeys_available && passkeysSupported();
		needsCode = me.second_factor !== '' && (me.second_factor_methods.includes('totp') || !passkey);
		passkeyOnly = passkey && me.second_factor !== '' && !needsCode;
	}

	$effect(() => {
		if (!stepUpRequest.open) return;
		untrack(() => {
			needsCode = null;
			passkey = false;
			passkeyOnly = false;
			passkeyError = '';
			form.reset({ password: '', code: '' });
			// Without the answer the field shows: a code the account lacks is not asked for by the server
			getMe().then(choose, () => (needsCode = true));
		});
	});

	async function usePasskey() {
		if (passkeyBusy) return;
		passkeyBusy = true;
		passkeyError = '';
		try {
			await stepUpWithPasskey(form.values.password);
			stepUpRequest.finish(true);
		} catch (err) {
			passkeyError =
				err instanceof PasskeyCancelled
					? t('account.passkey_cancelled')
					: form.values.password
						? t('stepup.failed')
						: t('stepup.passkey_failed');
		} finally {
			passkeyBusy = false;
		}
	}

	const form = createForm({
		initial: { password: '', code: '' },
		validate: (v) => ({
			password: v.password || passkeyOnly ? undefined : t('stepup.password_required'),
			code: needsCode && !v.code.trim() ? t('stepup.code_required') : undefined
		}),
		submit: async (v) => {
			if (passkeyOnly) return usePasskey();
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
			<Field
				label={t('stepup.password')}
				hint={passkeyOnly ? t('stepup.password_for_key') : undefined}
				error={form.errors.password}
			>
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
			{#if passkeyOnly}
				<FormStatus message={passkeyError} tone={passkeyError ? 'error' : 'neutral'} />
			{/if}
			{#if passkey && !passkeyOnly}
				<div class="passkey">
					<Button class="step-up-passkey" icon="key" busy={passkeyBusy} onclick={() => void usePasskey()}
						>{t('stepup.passkey')}</Button
					>
					<p class="hint">{t('stepup.passkey_hint')}</p>
					<FormStatus message={passkeyError} tone={passkeyError ? 'error' : 'neutral'} />
				</div>
			{/if}
		</form>
		{#snippet footer()}
			<Button onclick={() => stepUpRequest.finish(false)}>{t('common.cancel')}</Button>
			{#if passkeyOnly}
				<Button
					class="step-up-passkey"
					variant="primary"
					icon="key"
					busy={passkeyBusy}
					onclick={() => void usePasskey()}>{t('stepup.passkey')}</Button
				>
			{:else}
				<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('stepup.confirm')}</Button>
			{/if}
		{/snippet}
	</Dialog>
{/if}

<style>
	.step-up-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
	.passkey {
		display: flex;
		flex-direction: column;
		align-items: flex-start;
		gap: var(--space-2);
		padding-top: var(--space-3);
		border-top: 1px solid var(--rule);
	}
	.hint {
		margin: 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
