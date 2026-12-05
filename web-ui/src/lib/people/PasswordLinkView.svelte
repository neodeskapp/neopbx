<!--
  A one-time password link, shown once after it was made (a new account
  without a password, or "Password link" on the account's page): the link
  with Copy, until when it works, and whether it went to the account's
  address by mail or the admin passes it on. The server keeps only its
  hash, so it cannot be shown again.
-->
<script lang="ts">
	import type { PasswordLink } from '#lib/api/users.ts';
	import { formatDateTime } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Notice from '#lib/ui/Notice.svelte';
	import ValueField from '#lib/ui/ValueField.svelte';

	let { link, name, email = '' }: { link: PasswordLink; name: string; email?: string } = $props();
</script>

<div class="password-link">
	{#if link.mail_queued}
		<Notice tone="info" role="status" message={t('users.link_mailed', { email })} />
	{:else}
		<Notice tone="warning" role="status" message={t('users.link_once')} />
	{/if}
	<p>{t('users.link_intro', { name, date: formatDateTime(link.expires_at) })}</p>
	<ValueField value={link.url} label={t('users.link_label')} />
</div>

<style>
	.password-link {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
		max-width: var(--measure);
	}
	p {
		margin: 0;
	}
</style>
