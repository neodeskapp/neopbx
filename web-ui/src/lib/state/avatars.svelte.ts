/**
 * Who has a profile picture, for avatars whose data carries none (people
 * named only by id or username in a list): account id → picture version,
 * and username → account id, from GET /api/users/avatars. Read when an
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
): Promise<{ id: string; username: string; version: string }[]> {
	const out = await api(wrapped(AvatarList), '/api/users/avatars', { signal });
	return out.items.map((e) => ({ id: e.id, username: e.username, version: e.avatar_version }));
}

const MAX_AGE_MS = 60_000;

export const avatarDirectory = {
	versions: new SvelteMap<string, string>(),
	ids: new SvelteMap<string, string>()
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
			for (const e of entries) {
				avatarDirectory.versions.set(e.id, e.version);
				if (e.username) avatarDirectory.ids.set(e.username, e.id);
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
	loadedAt = 0;
	loading = false;
}
