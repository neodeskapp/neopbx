<!--
  Connect a Discord bot, or give a connected bot a new token. The server
  asks Discord whether it accepts the token before it saves it, and
  refuses an account's own token. The token is never shown again.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import { connectBot, updateBot, type DiscordBot } from '#lib/api/discord.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { StepUpCancelled, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import { ICONS } from '#lib/util/display.ts';

	let {
		bot,
		onclose,
		onsaved
	}: { bot: DiscordBot | null; onclose: () => void; onsaved: (b: DiscordBot, added: boolean) => void } =
		$props();

	// The dialog starts from the bot it opened with.
	// svelte-ignore state_referenced_locally
	let name = $state(bot?.name ?? '');
	let token = $state('');
	let busy = $state(false);
	let error = $state('');

	async function save(e: SubmitEvent) {
		e.preventDefault();
		if (!token.trim()) {
			error = t('discord.token_required');
			return;
		}
		busy = true;
		error = '';
		try {
			const body = { token: token.trim(), ...(name.trim() ? { name: name.trim() } : {}) };
			const saved = bot
				? await withStepUp(() => updateBot(bot.id, body))
				: await withStepUp(() => connectBot(body));
			token = '';
			onsaved(saved, !bot);
		} catch (err) {
			if (err instanceof StepUpCancelled) return;
			error = err instanceof ApiError && err.message ? err.message : t('discord.action_failed');
		} finally {
			busy = false;
		}
	}
</script>

<Dialog title={bot ? t('discord.replace_title', { name: bot.name }) : t('discord.connect_title')} {onclose}>
	<form id="discord-bot" onsubmit={save} novalidate>
		{#if !bot}
			<Field label={t('discord.bot_name')} hint={t('discord.bot_name_hint')}>
				{#snippet children(f)}<Input {...f} autocomplete="off" bind:value={name} />{/snippet}
			</Field>
		{/if}
		<Field label={t('discord.token')} hint={t('discord.token_hint')} error={error || undefined} required>
			{#snippet children(f)}<Input
					{...f}
					data-autofocus
					type="password"
					autocomplete="new-password"
					spellcheck="false"
					bind:value={token}
				/>{/snippet}
		</Field>
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" icon={ICONS.save} type="submit" form="discord-bot" {busy}
			>{bot ? t('discord.replace_save') : t('discord.connect')}</Button
		>
	{/snippet}
</Dialog>
