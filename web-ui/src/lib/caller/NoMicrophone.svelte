<!--
  The microphone is blocked or missing and the person wanted to call: what
  to do, in one sentence, and one button that asks the browser again.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import Btn from './Btn.svelte';
	import StateScreen from './StateScreen.svelte';
	import { ui } from './ui.svelte.ts';

	let asking = $state(false);
	const missing = $derived(caller.phone?.snapshot.microphone === 'unavailable');

	async function ask() {
		asking = true;
		const state = await caller.phone?.phone.requestMicrophone();
		asking = false;
		if (state === 'granted') {
			ui.micPrompt = false;
			ui.say(t('caller.mic.allowed'));
		} else
			ui.say(t(missing ? 'softphone.error.microphone_unavailable' : 'softphone.error.microphone_denied'));
	}
</script>

<StateScreen
	glyph="mic_off"
	title={t(missing ? 'caller.mic.missing_title' : 'caller.mic.title')}
	text={t(missing ? 'caller.mic.missing_text' : 'caller.mic.text')}
>
	<Btn variant="primary" disabled={asking} onclick={() => void ask()}>{t('caller.mic.ask_again')}</Btn>
</StateScreen>
