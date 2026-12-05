<!--
  Sign in as… (account.impersonate): what it means, a reason, and Start.
  The server asks for the admin's password again first (step-up): the
  dialog asks for it, and the code of the admin's second factor when there
  is one, and proves them before it starts (a second dialog on top of this
  one would replace it). The server checks
  that the admin may manage the account, and gives 30 minutes, extendable
  once by 15. After Start the console loads again as the account, with
  the bar at the top; the other tabs of the browser load again too.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { announceImpersonationChange, startImpersonation } from '#lib/api/impersonation.ts';
	import { getMe, stepUp } from '#lib/api/me.ts';
	import type { User } from '#lib/api/users.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Textarea from '#lib/ui/Textarea.svelte';
	import { createForm, FormError } from '#lib/ui/form.svelte.ts';

	let { user, onclose }: { user: User; onclose: () => void } = $props();

	/** The admin's own second factor: the code field shows while it is not known */
	let needsCode = $state(true);
	$effect(() => {
		untrack(() =>
			getMe().then(
				(me) => (needsCode = me.second_factor !== ''),
				() => (needsCode = true)
			)
		);
	});

	const form = createForm({
		initial: { password: '', code: '', reason: '' },
		validate: (v) => ({
			password: v.password ? undefined : t('stepup.password_required'),
			code: needsCode && !v.code.trim() ? t('stepup.code_required') : undefined,
			reason: v.reason.trim().length < 3 ? t('users.reason_required') : undefined
		}),
		submit: async (v) => {
			try {
				await stepUp(v.password, needsCode ? v.code.trim() : undefined);
			} catch (err) {
				throw new FormError(err instanceof Error ? err.message : t('stepup.failed'), 'password');
			}
			await startImpersonation(user.id, v.reason.trim());
			announceImpersonationChange();
			location.assign(link('/'));
		}
	});
</script>

<Dialog
	class="sign-in-as-dialog"
	title={t('users.sign_in_as_title', { name: user.display_name })}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} class="dialog-form" onsubmit={form.onsubmit} novalidate>
		<p>{t('users.sign_in_as_intro', { name: user.display_name })}</p>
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
		<Field label={t('users.reason')} hint={t('users.reason_hint')} error={form.errors.reason}>
			{#snippet children(f)}<Textarea
					{...f}
					rows={2}
					maxlength={200}
					bind:value={form.values.reason}
				/>{/snippet}
		</Field>
		<FormStatus status={form.status} />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}
			>{t('users.sign_in_as_start')}</Button
		>
	{/snippet}
</Dialog>

<style>
	.dialog-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
	p {
		margin: 0;
	}
</style>
