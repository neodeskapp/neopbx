<!--
  Avatar: one fixed box, 24 px (size md 32, lg 48), 4 px
  corners, never round. It holds the profile picture (<img alt="">, cut to
  fill) or the initials in a colour from the name (letters and digits only,
  two at most), or a person icon when the name has neither. The initials
  show until the picture has loaded, so nothing flashes; a picture that
  fails to load leaves the initials. sm and md load the small copy. Hidden from screen readers: the
  name next to it carries the meaning.
  user: a name or a user object ({ id, username, display_name, first_name,
  last_name, has_avatar, avatar_version }); its picture is used unless
  `picture` is set ('' for none). A user object with an id but neither
  has_avatar nor avatar_version (chat people, assignees, senders) takes
  its picture from the list of who has one (state/avatars); so does
  { username } alone, found by username, and { number } alone, found by
  extension number (a caller).
  A plain string is only a name and never gets a picture. presence:
  puts the presence dot on the bottom end corner; presenceLabel names it
  for screen readers.
-->
<script lang="ts">
	import { i18n } from '#lib/i18n/i18n.svelte.ts';
	import type { Presence as PresenceStatus } from '#lib/state/presence.svelte.ts';
	import { pictureUrl, refreshAvatarDirectory } from '#lib/state/avatars.svelte.ts';
	import { avatarColor, avatarUrl, displayName, initials, type PersonLike } from '#lib/util/display.ts';
	import AvatarPicture from './AvatarPicture.svelte';
	import Icon from './Icon.svelte';
	import Presence from './Presence.svelte';

	interface Props {
		user: (PersonLike & { number?: string | null }) | string | null | undefined;
		picture?: string;
		size?: 'sm' | 'md' | 'lg';
		presence?: PresenceStatus;
		presenceLabel?: string;
	}

	let { user, picture, size = 'sm', presence, presenceLabel }: Props = $props();

	const name = $derived(displayName(user));
	/** A user object that says nothing about its picture: the list knows */
	const askList = $derived(
		picture === undefined &&
			!!user &&
			typeof user === 'object' &&
			user.has_avatar === undefined &&
			user.avatar_version === undefined &&
			(/^\d+$/.test(String(user.id ?? '')) || (user.id == null && (!!user.username || !!user.number)))
	);
	$effect(() => {
		if (askList) refreshAvatarDirectory();
	});
	const src = $derived.by(() => {
		if (picture !== undefined) return picture;
		if (!user || typeof user !== 'object') return '';
		const small = size !== 'lg';
		if (!askList) {
			const url = avatarUrl(user);
			return url && small ? `${url}&size=small` : url;
		}
		return pictureUrl({ id: user.id, username: user.username, number: user.number }, small);
	});
	const letters = $derived(initials(name, i18n.lang));
	const color = $derived(avatarColor(name));
	/** The picture covers the initials: the box drops its tint */
	let covered = $state(false);
</script>

{#snippet box()}
	<span class={['avatar', size !== 'sm' && `is-${size}`, !covered && `is-c${color}`]} aria-hidden="true"
		>{#if letters}{letters}{:else}<Icon name="user" />{/if}{#if src}<AvatarPicture
				{src}
				onshown={(v) => (covered = v)}
			/>{/if}</span
	>
{/snippet}

{#if presence}
	<span class="avatar-presence">{@render box()}<Presence status={presence} label={presenceLabel} /></span>
{:else}
	{@render box()}
{/if}

<style>
	.avatar {
		--avatar-size: 24px;
		--avatar-c: var(--text-muted);
		display: inline-flex;
		flex-shrink: 0;
		align-items: center;
		justify-content: center;
		width: var(--avatar-size);
		height: var(--avatar-size);
		overflow: hidden;
		border-radius: var(--radius);
		background: color-mix(in srgb, var(--avatar-c) 16%, var(--bg));
		color: var(--avatar-c);
		font-size: calc(var(--avatar-size) * 0.42);
		font-weight: 600;
		line-height: 1;
		vertical-align: middle;
		user-select: none;
		position: relative;
	}
	.is-md {
		--avatar-size: 32px;
	}
	.is-lg {
		--avatar-size: 48px;
	}
	.is-c1 {
		--avatar-c: var(--avatar-1);
	}
	.is-c2 {
		--avatar-c: var(--avatar-2);
	}
	.is-c3 {
		--avatar-c: var(--avatar-3);
	}
	.is-c4 {
		--avatar-c: var(--avatar-4);
	}
	.is-c5 {
		--avatar-c: var(--avatar-5);
	}
	.is-c6 {
		--avatar-c: var(--avatar-6);
	}
	.avatar > :global(.material-icons) {
		font-size: calc(var(--avatar-size) * 0.72);
	}
	@media (forced-colors: active) {
		.avatar {
			border: 1px solid CanvasText;
		}
	}

	/* The presence dot on the bottom end corner, ringed in the surface colour
	   (--presence-ring) so it reads on top of the picture */
	.avatar-presence {
		position: relative;
		display: inline-flex;
		flex-shrink: 0;
		vertical-align: middle;
	}
	.avatar-presence > :global(.presence) {
		position: absolute;
		inset-inline-end: -3px;
		bottom: -3px;
		box-shadow: 0 0 0 2px var(--presence-ring, var(--bg));
	}
	.avatar-presence > :global(.presence.is-offline) {
		background: var(--presence-ring, var(--bg));
		box-shadow:
			inset 0 0 0 2px var(--text-muted),
			0 0 0 2px var(--presence-ring, var(--bg));
	}
</style>
