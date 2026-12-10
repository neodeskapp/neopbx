<!--
  A person's profile picture with its two actions, on Your account and on
  a person's page: Choose picture (a JPEG, PNG, WebP or GIF; it is saved at
  once) and Remove when there is one. The server cuts the middle square
  and keeps its own copy. `save` and `remove` call the API of the page
  (your own picture or a person's) and answer the new state; `onchange`
  hands it on. The list of who has a picture follows at once, so every
  avatar on the page shows the change.
-->
<script lang="ts">
	import type { AvatarState } from '#lib/api/users.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText } from '#lib/people/step-up.svelte.ts';
	import { setDirectoryVersion } from '#lib/state/avatars.svelte.ts';
	import Avatar from '#lib/ui/Avatar.svelte';
	import Button from '#lib/ui/Button.svelte';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		id: string;
		username: string;
		name: string;
		version: string | null;
		save: (file: File) => Promise<AvatarState>;
		remove: () => Promise<AvatarState>;
		onchange?: (state: AvatarState) => void;
	}

	let { id, username, name, version, save, remove, onchange }: Props = $props();

	let input = $state<HTMLInputElement | null>(null);
	let busy = $state<'' | 'save' | 'remove'>('');

	async function run(kind: 'save' | 'remove', call: () => Promise<AvatarState>, done: string) {
		busy = kind;
		try {
			const state = await call();
			setDirectoryVersion(id, state.avatar_version, username);
			onchange?.(state);
			toast.success(done);
		} catch (err) {
			const text = failureText(err, t('errors.network'));
			if (text) toast.error(text);
		} finally {
			busy = '';
		}
	}

	function chosen() {
		const file = input?.files?.[0];
		if (input) input.value = '';
		if (file) void run('save', () => save(file), t('account.picture_saved'));
	}
</script>

<div class="picture-edit">
	<Avatar user={{ id, username, display_name: name, avatar_version: version }} size="lg" />
	<input
		bind:this={input}
		type="file"
		class="file"
		accept="image/jpeg,image/png,image/webp,image/gif"
		tabindex="-1"
		aria-hidden="true"
		onchange={chosen}
	/>
	<Button size="sm" busy={busy === 'save'} onclick={() => input?.click()}
		>{version ? t('account.picture_change') : t('account.picture_choose')}</Button
	>
	{#if version}
		<Button
			size="sm"
			variant="ghost"
			busy={busy === 'remove'}
			onclick={() => void run('remove', remove, t('account.picture_removed'))}
			>{t('account.picture_remove')}</Button
		>
	{/if}
</div>

<style>
	.picture-edit {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-3);
	}
	.file {
		display: none;
	}
</style>
