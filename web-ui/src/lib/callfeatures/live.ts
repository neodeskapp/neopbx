/**
 * The live events of parking, conference rooms and hot desking
 * (docs/live-events.md): each says that something changed, and the page
 * loads its route again. A room's page loads only for its own room.
 *
 *   $effect(() => reloadOnPush('parking', load));
 */

import { onConsoleEvents, type ConsoleEvent } from '#lib/shell/live-events.svelte.ts';
import { liveUpdates } from '#lib/state/live-updates.svelte.ts';

export type FeatureKind = 'parking' | 'conference' | 'hotdesk';

const TYPES: Record<FeatureKind, string> = {
	parking: 'parking.changed',
	conference: 'conference.changed',
	hotdesk: 'hotdesk.changed'
};

/** Whether the event makes a page of this kind load again */
export function reloadsFor(kind: FeatureKind, event: ConsoleEvent, roomId?: string): boolean {
	// Messages were left out, or the link to Asterisk came back
	if (event.type === 'resync' || event.type === 'pbx.link') return true;
	if (event.type !== TYPES[kind]) return false;
	if (kind !== 'conference' || roomId === undefined) return true;
	const room = event.room as { id?: unknown } | undefined;
	return room?.id === roomId;
}

/** How long a page waits for more changes before it loads once */
export const PUSH_WAIT = 250;

/**
 * Load again when the server pushes a change of this kind; several
 * changes in a moment load once. While live updates are paused the page's
 * poller and Refresh decide. Returns the function that stops it.
 */
export function reloadOnPush(kind: FeatureKind, load: () => Promise<unknown>, roomId?: string): () => void {
	let timer: ReturnType<typeof setTimeout> | undefined;
	const off = onConsoleEvents((e) => {
		if (!reloadsFor(kind, e, roomId) || liveUpdates.paused) return;
		clearTimeout(timer);
		timer = setTimeout(() => void load().catch(() => undefined), PUSH_WAIT);
	});
	return () => {
		off();
		clearTimeout(timer);
	};
}
