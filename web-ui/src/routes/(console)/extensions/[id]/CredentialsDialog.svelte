<!--
  A device's SIP login, from the answer that carries its password: after
  the device was added, after a new password, and after Show password (a
  step-up first). What a phone set up by hand needs: the server and port,
  the transport, the user name (also the auth name) and the password, each
  with Copy; for a softphone also a QR code with all of it
  (lib/extensions/sip.ts). The page keeps nothing: closing the dialog
  forgets the password.
-->
<script lang="ts">
	import type { DeviceSecret } from '#lib/api/extensions.ts';
	import { TRANSPORT_KEY, softphoneKind } from '#lib/extensions/labels.ts';
	import { serverAddress, softphoneUri } from '#lib/extensions/sip.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import QR from '#lib/ui/QR.svelte';
	import ValueCopy from '#lib/ui/ValueCopy.svelte';
	import ValueField from '#lib/ui/ValueField.svelte';

	interface Props {
		secret: DeviceSecret;
		/** new: just made (added or a new password); shown: shown again */
		reason: 'new' | 'shown';
		onclose: () => void;
	}

	let { secret, reason, onclose }: Props = $props();

	const web = $derived(secret.transport === 'ws');
	const qr = $derived(!web && softphoneKind(secret.kind));
	const facts = $derived([
		...(web
			? []
			: [
					{ label: t('extensions.cred_server'), value: serverFact },
					{ label: t('extensions.cred_transport'), value: t(TRANSPORT_KEY[secret.transport]) }
				]),
		{ label: t('extensions.cred_username'), value: userFact },
		{ label: t('extensions.cred_auth_name'), value: userFact },
		{ label: t('extensions.cred_password'), value: passwordFact }
	]);
</script>

{#snippet serverFact()}<ValueCopy
		value={serverAddress(secret)}
		label={t('extensions.cred_server')}
	/>{/snippet}
{#snippet userFact()}<ValueCopy value={secret.sip_username} label={t('extensions.cred_username')} />{/snippet}
{#snippet passwordFact()}<ValueField
		value={secret.sip_password}
		label={t('extensions.cred_password')}
	/>{/snippet}

<Dialog class="credentials-dialog" title={t('extensions.cred_title', { name: secret.name })} {onclose}>
	{#if reason === 'new'}
		<Notice tone="warning" message={t('extensions.cred_once')} />
	{/if}
	<div class="cred-body">
		<div class="cred-values">
			<Facts items={facts} />
			{#if web}<p class="cred-note">{t('extensions.cred_web_note')}</p>{/if}
		</div>
		{#if qr}
			<figure class="cred-qr">
				<QR
					text={softphoneUri(secret)}
					label={t('extensions.cred_qr_label', { name: secret.name })}
					size={220}
				/>
				<figcaption>{t('extensions.cred_qr')}</figcaption>
			</figure>
		{/if}
	</div>
	{#snippet footer()}
		<Button variant="primary" onclick={onclose}>{t('extensions.done')}</Button>
	{/snippet}
</Dialog>

<style>
	.cred-body,
	.cred-values {
		display: grid;
		gap: var(--space-4);
		min-width: 0;
	}
	.cred-values {
		gap: var(--space-3);
	}
	.cred-note,
	figcaption {
		margin: 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
		max-width: var(--measure);
	}
	.cred-qr {
		display: grid;
		gap: var(--space-2);
		justify-items: start;
		margin: 0;
	}
</style>
