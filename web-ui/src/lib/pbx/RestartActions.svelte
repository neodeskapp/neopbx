<!--
  The two ways to restart Asterisk (POST /api/pbx/restart, decision P26):
  once no call is up, or at once, which ends every call. "At once" asks
  first and needs the password again (the page holds a StepUpHost). The
  line under the buttons says what happened, or why not. Shared by the
  phone system page and Settings › Network.
-->
<script lang="ts">
	import { restartAsterisk } from '#lib/api/pbx.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';

	let { onrestarted }: { onrestarted?: () => void } = $props();

	let busy = $state<'' | 'idle' | 'now'>('');
	let message = $state('');
	let tone = $state<'ok' | 'error'>('ok');

	async function restart(when: 'idle' | 'now') {
		if (busy) return;
		if (
			when === 'now' &&
			!(await confirm({
				title: t('pbx.restart_now_title'),
				message: t('pbx.restart_now_message'),
				confirmLabel: t('pbx.restart_now_confirm'),
				confirmIcon: 'restart_alt',
				danger: true
			}))
		)
			return;
		busy = when;
		message = '';
		try {
			await withStepUp(() => restartAsterisk(when));
			tone = 'ok';
			message = when === 'now' ? t('pbx.restart_now_done') : t('pbx.restart_idle_done');
			onrestarted?.();
		} catch (err) {
			const text = failureText(err, t('pbx.restart_failed'));
			if (text !== null) {
				tone = 'error';
				message = text;
			}
		} finally {
			busy = '';
		}
	}
</script>

<div class="restart-actions">
	<div class="buttons">
		<Button
			icon="hourglass_empty"
			busy={busy === 'idle'}
			disabled={!!busy}
			onclick={() => void restart('idle')}>{t('pbx.restart_idle')}</Button
		>
		<Button
			variant="danger-quiet"
			icon="restart_alt"
			busy={busy === 'now'}
			disabled={!!busy}
			onclick={() => void restart('now')}>{t('pbx.restart_now')}</Button
		>
	</div>
	<FormStatus {message} {tone} />
</div>

<style>
	.restart-actions {
		display: grid;
		gap: var(--space-2);
	}
	.buttons {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
	}
</style>
