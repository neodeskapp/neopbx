<!--
  An app invitation, shown once after it was made (docs/app-sign-in.md,
  Invitation): its QR code, which the NeoPBX app's start screen scans, the
  same link to copy, until when it works, whether it went by mail, the three
  steps for the person, and Print. The server keeps only the secret's hash,
  so the code cannot be shown again.

  Print lays out one page for the person (their name, the phone system, the
  code and the three steps) from a block that is hidden on the screen; the
  page's address never holds the secret.
-->
<script lang="ts">
	import type { AppInvitationCreated } from '#lib/api/users.ts';
	import { formatDateTime } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import QR from '#lib/ui/QR.svelte';
	import Steps from '#lib/ui/Steps.svelte';
	import ValueField from '#lib/ui/ValueField.svelte';

	let {
		created,
		name,
		email = ''
	}: { created: AppInvitationCreated; name: string; email?: string } = $props();

	const steps = $derived([t('people.invite_step_1'), t('people.invite_step_2'), t('people.invite_step_3')]);
	const until = $derived(formatDateTime(created.invitation.expires_at));
</script>

<div class="invitation">
	{#if created.mail_queued}
		<Notice tone="info" role="status" message={t('people.invite_mailed', { email })} />
	{:else}
		<Notice tone="warning" role="status" message={t('people.invite_once')} />
	{/if}
	<div class="qr-card">
		<QR text={created.link} label={t('people.invite_qr_label', { name })} size={168} />
		<div class="qr-copy">
			<p>{t('people.invite_ready', { date: until })}</p>
			<Steps items={steps} />
		</div>
	</div>
	<ValueField value={created.link} label={t('people.invite_link_label')} />
	<div>
		<Button class="invite-print" onclick={() => window.print()}>{t('people.invite_print')}</Button>
	</div>
</div>

<div class="invitation-print" aria-hidden="true">
	<h1>{t('people.invite_print_title', { name })}</h1>
	<p>{t('people.invite_print_server', { server: created.server })}</p>
	<QR text={created.link} label={t('people.invite_qr_label', { name })} size={260} />
	<Steps items={steps} />
	<p>{t('people.invite_ready', { date: until })}</p>
	<p class="print-link">{created.link}</p>
</div>

<style>
	.invitation {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
		max-width: var(--measure);
	}
	.qr-card {
		display: flex;
		flex-wrap: wrap;
		align-items: flex-start;
		gap: var(--space-4);
	}
	.qr-copy {
		flex: 1 1 220px;
		display: flex;
		flex-direction: column;
		gap: var(--space-2);
	}
	p {
		margin: 0;
	}
	.invitation-print {
		display: none;
	}
	@media print {
		:global(body *) {
			visibility: hidden;
		}
		.invitation-print,
		.invitation-print :global(*) {
			visibility: visible;
		}
		.invitation-print {
			display: flex;
			flex-direction: column;
			gap: 16px;
			position: fixed;
			inset: 0;
			padding: 32px;
			background: #fff;
			color: #000;
		}
		.invitation-print h1 {
			margin: 0;
			font-size: 24px;
		}
		.print-link {
			font-size: 10px;
			word-break: break-all;
		}
	}
</style>
