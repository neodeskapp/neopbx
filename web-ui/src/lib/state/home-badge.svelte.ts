/**
 * Quiet attention count shown beside Home in the Admin area list when Admin
 * Home has loaded in running mode with open items. Updated by Admin Home on
 * load and live events; never polls from the shell.
 */

class HomeBadge {
	count = $state(0);
}

export const homeBadge = new HomeBadge();

export function setHomeAttentionCount(count: number): void {
	homeBadge.count = Math.max(0, Math.floor(count));
}
