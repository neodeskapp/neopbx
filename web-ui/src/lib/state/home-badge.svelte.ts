/**
 * Quiet attention count shown beside Home in the Admin area list when Admin
 * Home is in running mode with open items. Computed strictly from
 * GET /api/console/home under the signed-in principal's permissions, kept in
 * sync on live events and reset across user or impersonation switches; never
 * polls on a timer.
 */

import { getConsoleHome } from '#lib/api/home.ts';

class HomeBadge {
	count = $state(0);
	loaded = $state(false);
}

export const homeBadge = new HomeBadge();

let badgeGeneration = 0;
let badgeController: AbortController | null = null;

export function setHomeAttentionCount(count: number): void {
	badgeGeneration++;
	badgeController?.abort();
	badgeController = null;
	homeBadge.count = Math.max(0, Math.floor(count));
	homeBadge.loaded = true;
}

export function resetHomeBadge(): void {
	badgeGeneration++;
	badgeController?.abort();
	badgeController = null;
	homeBadge.count = 0;
	homeBadge.loaded = false;
}

export async function refreshHomeBadge(): Promise<void> {
	const gen = ++badgeGeneration;
	badgeController?.abort();
	const controller = new AbortController();
	badgeController = controller;
	try {
		const data = await getConsoleHome(controller.signal);
		if (gen !== badgeGeneration) return;
		homeBadge.count = data.mode === 'running' ? data.attention.length : 0;
		homeBadge.loaded = true;
	} catch (err) {
		if (gen !== badgeGeneration) return;
		if (err instanceof DOMException && err.name === 'AbortError') return;
	} finally {
		if (badgeController === controller) badgeController = null;
	}
}
