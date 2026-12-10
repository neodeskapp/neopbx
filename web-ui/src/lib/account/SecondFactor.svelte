<!--
  Your account › Second factor (#second-factor): a code from an
  authenticator app at sign-in (TOTP).

  - Off: Set up starts it (POST /api/me/second-factor/totp): a QR code of
    the otpauth address, the key to type by hand, and a code to confirm
    (…/totp/confirm). The answer is 8 recovery codes, shown once, unless
    a passkey turned the second factor on before.
  - On: Replace (a new app) and Remove ask for the password again first
    (step-up, StepUpHost on the page). Remove keeps the passkeys; it is
    refused while the server asks every account for a second factor and
    the app is the last one.
  - While any second factor is on (the app or a passkey): the recovery
    codes left and New recovery codes.
  - The server asks for one and the account has none (must_enrol): a
    notice says so above Set up.
-->
<script lang="ts">
	import {
		confirmTotp,
		newRecoveryCodes,
		removeMySecondFactor,
		startTotp,
		type Me,
		type TotpStart
	} from '#lib/api/me.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CodeBlock from '#lib/ui/CodeBlock.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import QR from '#lib/ui/QR.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Steps from '#lib/ui/Steps.svelte';
	import ValueField from '#lib/ui/ValueField.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';

	let { me, reload }: { me: Me; reload: () => Promise<void> } = $props();

	type View = 'status' | 'setup' | 'codes';
	let view = $state<View>('status');
	let setup = $state.raw<TotpStart | null>(null);
	let codes = $state.raw<string[]>([]);
	let code = $state('');
	let busy = $state('');
	let line = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({ message: '', tone: 'neutral' });
	let codeError = $state('');

	/** The authenticator app is on */
	const on = $derived(me.second_factor_methods.includes('totp'));
	/** Some second factor is on: the app or a passkey */
	const anyOn = $derived(me.second_factor !== '');
	const hasPasskeys = $derived(me.second_factor_methods.includes('passkey'));

	function fail(err: unknown) {
		const text = failureText(err, t('account.factor_failed'));
		if (text) line = { message: text, tone: 'error' };
	}

	async function begin() {
		busy = 'setup';
		line = { message: '', tone: 'neutral' };
		try {
			setup = await withStepUp(() => startTotp());
			code = '';
			codeError = '';
			view = 'setup';
		} catch (err) {
			fail(err);
		} finally {
			busy = '';
		}
	}

	async function finish(e: SubmitEvent) {
		e.preventDefault();
		const c = code.replace(/\s/g, '');
		if (!/^\d{6}$/.test(c)) {
			codeError = t('account.factor_code_six');
			return;
		}
		busy = 'confirm';
		try {
			codes = await confirmTotp(c);
			view = codes.length ? 'codes' : 'status';
			line = { message: '', tone: 'neutral' };
			await reload();
		} catch (err) {
			codeError = failureText(err, t('account.factor_failed')) ?? '';
		} finally {
			busy = '';
		}
	}

	async function renewCodes() {
		const ok = await confirm({
			title: t('account.factor_new_codes_title'),
			message: t('account.factor_new_codes_confirm'),
			confirmLabel: t('account.factor_new_codes')
		});
		if (!ok) return;
		busy = 'codes';
		try {
			codes = await withStepUp(() => newRecoveryCodes());
			view = 'codes';
			await reload();
		} catch (err) {
			fail(err);
		} finally {
			busy = '';
		}
	}

	async function remove() {
		const ok = await confirm({
			title: t('account.factor_remove_title'),
			message: hasPasskeys ? t('account.factor_remove_confirm_passkeys') : t('account.factor_remove_confirm'),
			confirmLabel: t('account.factor_remove'),
			danger: true
		});
		if (!ok) return;
		busy = 'remove';
		try {
			await withStepUp(() => removeMySecondFactor());
			await reload();
			line = { message: t('account.factor_removed'), tone: 'ok' };
		} catch (err) {
			fail(err);
		} finally {
			busy = '';
		}
	}

	function done() {
		view = 'status';
		setup = null;
		codes = [];
		line = { message: t('account.factor_saved_codes'), tone: 'ok' };
	}
</script>

<section class="section account-part" id="second-factor" aria-labelledby="second-factor-title">
	<h2 id="second-factor-title">{t('account.factor')}</h2>
	<p class="note">{t('account.factor_note')}</p>
	{#if view === 'setup' && setup}
		<Steps
			items={[t('account.factor_step_app'), t('account.factor_step_scan'), t('account.factor_step_code')]}
		/>
		<div class="qr"><QR text={setup.otpauth_uri} label={t('account.factor_qr')} /></div>
		<div class="manual">
			<span class="label">{t('account.factor_key')}</span>
			<ValueField value={setup.secret} label={t('account.factor_key')} />
		</div>
		<form class="code-form" onsubmit={finish} novalidate>
			<Field id="factor-code" label={t('account.factor_code')} error={codeError || undefined} width="short">
				{#snippet children(f)}<Input
						{...f}
						inputmode="numeric"
						autocomplete="one-time-code"
						maxlength={7}
						data-autofocus
						bind:value={code}
					/>{/snippet}
			</Field>
			<div class="controls">
				<Button type="submit" variant="primary" busy={busy === 'confirm'}
					>{t('account.factor_confirm')}</Button
				>
				<Button onclick={() => (view = 'status')}>{t('common.cancel')}</Button>
			</div>
		</form>
	{:else if view === 'codes'}
		<Notice tone="warning" role="status" message={t('account.factor_codes_once')} />
		<div class="codes"><CodeBlock code={codes.join('\n')} title={t('account.factor_codes')} /></div>
		<div class="controls">
			<Button variant="primary" onclick={done}>{t('account.factor_codes_saved')}</Button>
		</div>
	{:else}
		{#if me.must_enrol}
			<Notice tone="warning" message={t('account.factor_must_enrol')} />
		{/if}
		<p class="line">
			<Status
				tone={on ? 'good' : 'neutral'}
				label={on ? t('account.factor_app_on') : t('account.factor_app_off')}
			/>
		</p>
		{#if anyOn}
			<p class="note">
				{tn('account.factor_codes_left_one', 'account.factor_codes_left_other', me.recovery_codes_left)}
			</p>
		{/if}
		{#if on}
			<div class="controls">
				<Button busy={busy === 'codes'} onclick={() => void renewCodes()}
					>{t('account.factor_new_codes_menu')}</Button
				>
				<Button busy={busy === 'setup'} onclick={() => void begin()}>{t('account.factor_replace')}</Button>
				<Button variant="danger-quiet" busy={busy === 'remove'} onclick={() => void remove()}
					>{t('account.factor_remove_menu')}</Button
				>
			</div>
		{:else}
			<div class="controls">
				{#if anyOn}
					<Button busy={busy === 'codes'} onclick={() => void renewCodes()}
						>{t('account.factor_new_codes_menu')}</Button
					>
				{/if}
				<Button
					class="factor-set-up"
					variant={me.must_enrol ? 'primary' : 'secondary'}
					busy={busy === 'setup'}
					onclick={() => void begin()}>{t('account.factor_set_up')}</Button
				>
			</div>
		{/if}
	{/if}
	<FormStatus message={line.message} tone={line.tone} />
</section>

<style>
	.line,
	.note {
		margin: 0;
	}
	.note {
		color: var(--text-muted);
		max-width: var(--measure);
	}
	.controls {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-2);
	}
	.code-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.manual {
		display: flex;
		flex-direction: column;
		gap: var(--space-1);
		max-width: var(--measure);
	}
	.label {
		font-weight: var(--strong);
	}
	.codes {
		max-width: 32ch;
	}
</style>
