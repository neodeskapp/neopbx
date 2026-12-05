<!--
  Upload a certificate (Settings › Certificates): the certificate with
  its chain and the private key, as PEM files, or one file with both. The
  browser reads the files and sends their text (POST
  /api/certificates/upload, with a step-up); the server checks them and
  switches to the certificate. A refusal stays in the dialog, next to the
  button, with the server's sentence.
-->
<script lang="ts">
	import { uploadCertificate, type CertificateStatus } from '#lib/api/certificates.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { StepUpCancelled, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FilePicker from '#lib/ui/FilePicker.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';

	interface Props {
		onclose: () => void;
		ondone: (s: CertificateStatus) => void;
		errorText: (err: unknown) => string;
	}

	let { onclose, ondone, errorText }: Props = $props();

	let certFiles = $state<FileList | null>(null);
	let keyFiles = $state<FileList | null>(null);
	let busy = $state(false);
	let problem = $state('');

	/** The largest file the server takes (64 KiB) */
	const MAX_BYTES = 64 * 1024;

	async function read(files: FileList | null): Promise<string> {
		const f = files?.[0];
		if (!f) return '';
		if (f.size > MAX_BYTES) throw new Error(t('certs.upload_too_large'));
		return f.text();
	}

	async function send() {
		problem = '';
		busy = true;
		try {
			const certificate_pem = await read(certFiles);
			if (!certificate_pem) throw new Error(t('certs.upload_pick'));
			const private_key_pem = await read(keyFiles);
			const s = await withStepUp(() =>
				uploadCertificate({ certificate_pem, private_key_pem: private_key_pem || undefined, use: true })
			);
			ondone(s);
		} catch (err) {
			if (!(err instanceof StepUpCancelled)) problem = errorText(err);
		} finally {
			busy = false;
		}
	}
</script>

<Dialog title={t('certs.upload_title')} message={t('certs.upload_desc')} {onclose}>
	<div class="fields">
		<Field label={t('certs.upload_cert')} hint={t('certs.upload_cert_hint')} required>
			{#snippet children(f)}
				<FilePicker
					id={f.id}
					describedby={f.describedby}
					required
					accept=".pem,.crt,.cer,application/x-pem-file"
					bind:files={certFiles}
				/>
			{/snippet}
		</Field>
		<Field label={t('certs.upload_key')} hint={t('certs.upload_key_hint')}>
			{#snippet children(f)}
				<FilePicker id={f.id} describedby={f.describedby} accept=".pem,.key" bind:files={keyFiles} />
			{/snippet}
		</Field>
		<FormStatus message={problem} tone="error" />
	</div>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" icon="upload" {busy} onclick={() => void send()}
			>{t('certs.upload_send')}</Button
		>
	{/snippet}
</Dialog>

<style>
	.fields {
		display: grid;
		gap: var(--space-4);
	}
</style>
