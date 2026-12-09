<!--
  /confirm-email#<token>: where the mail that confirms a new address leads
  (console/emailconfirm on the server). The route takes the token out of
  the address and hands it over; empty when there is none.

  The server says which address the link gives which account, or that it
  cannot be used (unknown, used, cancelled and expired look the same).
  Reading the link changes nothing: the person confirms with the button,
  so a mail scanner that opens links confirms nothing. It needs no
  session, as the mail may be opened on another device.

  Screen readers: when the step changes, focus goes to the heading.
-->
<script lang="ts">
	import { onMount, tick, untrack } from 'svelte';
	import { ApiError, setCsrfToken } from '#lib/api/client.ts';
	import {
		confirmEmail,
		getAuthState,
		peekEmailConfirmation,
		type EmailConfirmationInfo
	} from '#lib/api/signin.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import Button from '#lib/ui/Button.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import States from '#lib/ui/States.svelte';
	import PublicFrame from './PublicFrame.svelte';

	interface Props {
		/** The token from the link's fragment; '' when the address had none */
		token: string;
		/** Called when the link turned out unusable or was spent, so the route forgets it */
		onspent?: () => void;
	}

	let { token, onspent }: Props = $props();

	type Phase = 'loading' | 'failed' | 'invalid' | 'ask' | 'done';
	let phase = $state<Phase>('loading');
	let found = $state.raw<EmailConfirmationInfo | null>(null);
	let heading = $state<HTMLElement | null>(null);
	let busy = $state(false);
	let error = $state('');

	$effect(() => {
		const p = phase;
		if (p === 'loading') return;
		untrack(() => void tick().then(() => heading?.focus()));
	});

	async function load() {
		phase = 'loading';
		try {
			setCsrfToken((await getAuthState()).csrf_token);
		} catch {
			phase = 'failed';
			return;
		}
		if (!token) {
			phase = 'invalid';
			return;
		}
		try {
			found = await peekEmailConfirmation(token);
			phase = 'ask';
		} catch (err) {
			if (err instanceof ApiError && err.status === 404) {
				onspent?.();
				phase = 'invalid';
			} else phase = 'failed';
		}
	}

	onMount(() => void load());

	async function confirm() {
		busy = true;
		error = '';
		try {
			found = await confirmEmail(token);
			onspent?.();
			phase = 'done';
		} catch (err) {
			if (err instanceof ApiError && err.status === 404) {
				onspent?.();
				phase = 'invalid';
			} else error = err instanceof ApiError ? err.message : t('errors.network');
		} finally {
			busy = false;
		}
	}
</script>

<PublicFrame title={t('confirm_email.title')} bind:heading>
	<div class="confirm-body">
		{#if phase === 'loading'}
			<States kind="loading" lines={2} />
		{:else if phase === 'failed'}
			<States
				kind="error"
				message={t('errors.network')}
				retryLabel={t('errors.try_again')}
				onretry={() => void load()}
			/>
		{:else if phase === 'invalid'}
			<Notice tone="warning" message={t('confirm_email.invalid')} />
			<div><Button href={link('/login')}>{t('errors.go_sign_in')}</Button></div>
		{:else if phase === 'ask' && found}
			<p>{t('confirm_email.question', { email: found.email, username: found.username })}</p>
			{#if error}<Notice tone="danger" role="alert" message={error} />{/if}
			<div>
				<Button variant="primary" {busy} onclick={() => void confirm()}>{t('confirm_email.action')}</Button>
			</div>
		{:else if phase === 'done' && found}
			<p role="status">{t('confirm_email.done', { email: found.email, username: found.username })}</p>
			<div><Button variant="primary" href={link('/login')}>{t('errors.go_sign_in')}</Button></div>
		{/if}
	</div>
</PublicFrame>

<style>
	.confirm-body {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
	.confirm-body p {
		margin: 0;
		overflow-wrap: anywhere;
	}
</style>
