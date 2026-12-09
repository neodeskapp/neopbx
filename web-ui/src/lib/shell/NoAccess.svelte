<!--
  What a page shows to a role that may not open it, like the 403 error
  page: what happened, who is signed in with which role, and the way to
  the person's start page, named ("Go to Live"). Shown instead of loading
  data the server would refuse, so it makes no request it knows will fail.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import { defaultPage } from './nav-model.ts';

	const roleLabel = $derived(session.user?.role_label ?? '');
	// The sentence with the name in bold, wherever the language puts it
	const parts = $derived(t('errors.signed_in_as', { user: '\u0001', role: roleLabel }).split('\u0001'));
	const start = $derived(defaultPage(session.nav));
</script>

<div class="page no-access">
	<div class="state-box">
		<h1>{t('errors.forbidden_title')}</h1>
		<p class="message">{t('errors.forbidden_message')}</p>
		{#if session.user}
			<p class="note">{parts[0]}<strong>{session.user.username}</strong>{parts.slice(1).join('')}</p>
		{/if}
		<div class="actions">
			<Button variant="primary" href={link(start.href)}
				>{start.text ? t('errors.go_to', { page: start.text }) : t('errors.go_start')}</Button
			>
		</div>
	</div>
</div>

<style>
	.no-access {
		align-items: center;
		justify-content: center;
		min-height: 60vh;
	}
	.state-box {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: 12px;
		max-width: 440px;
		margin: 0 auto;
		padding: 56px 24px;
		text-align: center;
	}
	.message,
	.note {
		margin: 0;
		color: var(--text-muted);
	}
	.note strong {
		color: var(--text);
	}
	.actions {
		margin-top: 8px;
	}
</style>
