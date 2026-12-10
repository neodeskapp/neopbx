/**
 * Who has a profile picture, for avatars whose data carries none (people
 * named only by id, username or extension number in a list or on a call
 * screen): account id → picture version, username → account id and
 * extension number → account id, from GET /api/users/avatars (the people
 * whose name the signed-in person sees). Read when an
 * avatar first asks and again when the list is older than a minute, so a
 * colleague's new picture shows up without a reload.
 */

import * as v from 'valibot';
import { SvelteMap } from 'svelte/reactivity';
import { api, wrapped } from '#lib/api/client.ts';

export const AvatarEntry = v.object({
	id: v.string(),
	username: v.string(),
	avatar_version: v.string(),
	extension_numbers: v.array(v.string())
});

const AvatarList = v.object({ items: v.array(AvatarEntry), total: v.number() });

/** Everyone who has a picture (any signed-in person may ask) */
export async function listAvatarEntries(
	signal?: AbortSignal
): Promise<{ id: string; username: string; version: string; numbers: string[] }[]> {
	const out = await api(wrapped(AvatarList), '/api/users/avatars', { signal });
	return out.items.map((e) => ({
		id: e.id,
		username: e.username,
		version: e.avatar_version,
		numbers: e.extension_numbers
	}));
}

const MAX_AGE_MS = 60_000;

export const avatarDirectory = {
	versions: new SvelteMap<string, string>(),
	ids: new SvelteMap<string, string>(),
	numbers: new SvelteMap<string, string>()
};

let loadedAt = 0;
let loading = false;

/** Read the list when it has not been read for a minute; errors keep the old list */
export function refreshAvatarDirectory(now = Date.now()): void {
	if (loading || (loadedAt && now - loadedAt < MAX_AGE_MS)) return;
	loading = true;
	listAvatarEntries()
		.then((entries) => {
			avatarDirectory.versions.clear();
			avatarDirectory.ids.clear();
			avatarDirectory.numbers.clear();
			for (const e of entries) {
				avatarDirectory.versions.set(e.id, e.version);
				if (e.username) avatarDirectory.ids.set(e.username, e.id);
				for (const n of e.numbers) avatarDirectory.numbers.set(n, e.id);
			}
		})
		.catch(() => {})
		.finally(() => {
			loadedAt = Date.now();
			loading = false;
		});
}

/** Put one account's picture into the list at once (after your own upload or removal) */
export function setDirectoryVersion(id: string | number, version: string | null, username?: string): void {
	if (username) avatarDirectory.ids.set(username, String(id));
	if (version) avatarDirectory.versions.set(String(id), version);
	else avatarDirectory.versions.delete(String(id));
}

/** Forget the list (tests, sign-out) */
export function resetAvatarDirectory(): void {
	avatarDirectory.versions.clear();
	avatarDirectory.ids.clear();
	avatarDirectory.numbers.clear();
	loadedAt = 0;
	loading = false;
}

/** Who a picture is looked up for: an account id, a username or an extension number */
export interface PictureKey {
	id?: string | number | null;
	username?: string | null;
	number?: string | null;
}

/**
 * The address of a person's picture from the list, '' when they have none
 * or the list does not know them. small is 96 pixels, else up to 512.
 */
export function pictureUrl(key: PictureKey, small = true): string {
	const id =
		(key.id != null && key.id !== '' ? String(key.id) : undefined) ??
		(key.username ? avatarDirectory.ids.get(key.username) : undefined) ??
		(key.number ? avatarDirectory.numbers.get(key.number) : undefined);
	const version = id ? avatarDirectory.versions.get(id) : undefined;
	if (!id || !version || !/^\d+$/.test(id)) return '';
	return `/api/users/${id}/avatar?v=${encodeURIComponent(version)}${small ? '&size=small' : ''}`;
}
