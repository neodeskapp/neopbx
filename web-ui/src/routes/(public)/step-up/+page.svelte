<!--
  /step-up?attempt=<id>&step_up=<answer>: where a step-up through the
  sign-in provider ends, in the window StepUpHost opened
  (lib/identity/provider-step-up.ts). It hands the answer to the page that
  opened the window and closes itself; when the browser keeps it open, it
  says how it went and that it can be closed. It reads no session.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import PublicFrame from '#lib/public/PublicFrame.svelte';
	import { readAnswer, tell } from '#lib/identity/provider-step-up.ts';

	const query = new URLSearchParams(location.search);
	const answer = readAnswer(query.get('step_up')) ?? 'refused';
	const attempt = query.get('attempt') ?? '';

	onMount(() => {
		const told = tell(attempt, answer);
		history.replaceState(history.state, '', location.pathname);
		if (told) window.close();
	});
</script>

<PublicFrame title={t('stepup.title')}>
	<p class="step-up-window" role="status">
		{answer === 'done' ? t('identity.step_up_window_done') : t('identity.step_up_window_failed')}
	</p>
</PublicFrame>

<style>
	.step-up-window {
		margin: 0;
	}
</style>
