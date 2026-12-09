<!--
  Test a voice channel (POST /api/discord/bots/{id}/test): the bot joins it
  for a few seconds without a caller and leaves; the line says in plain
  words what failed: the token, the server, the channel, a permission or
  the voice server.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import { listVoiceChannels, testBot, type DiscordBot, type DiscordVoiceChannel } from '#lib/api/discord.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { testSentence, voiceLabel } from '#lib/discord/discord.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Select from '#lib/ui/Select.svelte';
	import { ICONS } from '#lib/util/display.ts';

	let { bot, onclose }: { bot: DiscordBot; onclose: () => void } = $props();

	// The dialog starts on the bot's first server.
	// svelte-ignore state_referenced_locally
	let guild = $state(bot.servers[0]?.id ?? '');
	let channel = $state('');
	let channels = $state.raw<DiscordVoiceChannel[]>([]);
	let busy = $state(false);
	let result = $state.raw<{ ok: boolean; text: string } | null>(null);
	let error = $state('');

	$effect(() => {
		const g = guild;
		channels = [];
		channel = '';
		if (!g) return;
		const ctrl = new AbortController();
		listVoiceChannels(bot.id, g, ctrl.signal).then(
			(list) => {
				channels = list;
				channel = list[0]?.id ?? '';
			},
			() => {}
		);
		return () => ctrl.abort();
	});

	async function run(e: SubmitEvent) {
		e.preventDefault();
		if (!guild || !channel) {
			error = t('discord.test_pick');
			return;
		}
		busy = true;
		error = '';
		result = null;
		try {
			const r = await testBot(bot.id, guild, channel);
			const picked = channels.find((c) => c.id === channel);
			result = testSentence(r, picked ? voiceLabel(picked, t) : channel, t);
		} catch (err) {
			error = err instanceof ApiError && err.message ? err.message : t('discord.action_failed');
		} finally {
			busy = false;
		}
	}
</script>

<Dialog title={t('discord.test_title', { name: bot.name })} {onclose}>
	{#if !bot.servers.length}
		<p>{t('discord.test_no_servers')}</p>
	{:else}
		<form id="discord-test" onsubmit={run} novalidate>
			<Field label={t('discord.server')}>
				{#snippet children(f)}<Select
						{...f}
						options={bot.servers.map((s) => ({ value: s.id, label: s.name }))}
						bind:value={guild}
					/>{/snippet}
			</Field>
			<Field label={t('discord.voice_channel')} error={error || undefined}>
				{#snippet children(f)}<Select
						{...f}
						options={channels.map((c) => ({ value: c.id, label: voiceLabel(c, t) }))}
						bind:value={channel}
					/>{/snippet}
			</Field>
		</form>
		{#if busy}
			<FormStatus message={t('discord.test_running')} tone="neutral" />
		{:else if result}
			<div aria-live="polite"><FormStatus message={result.text} tone={result.ok ? 'ok' : 'error'} /></div>
		{/if}
	{/if}
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.close')}</Button>
		{#if bot.servers.length}
			<Button variant="primary" icon={ICONS.send} type="submit" form="discord-test" {busy}
				>{t('discord.test_run')}</Button
			>
		{/if}
	{/snippet}
</Dialog>
