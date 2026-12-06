/**
 * The console events the supervisor pages follow: queue.changed carries a
 * queue's live numbers (docs/live-events.md, docs/supervisor.md).
 */

import type { ConsoleEvent } from '#lib/shell/live-events.svelte.ts';

/** Whether an event says one of the queues changed */
export function isQueueEvent(e: ConsoleEvent, queueIds: readonly string[]): boolean {
	if (e.type !== 'queue.changed') return false;
	const q = e.queue as { id?: unknown } | undefined;
	return typeof q?.id === 'string' && queueIds.includes(q.id);
}

/** Whether an event changes what the switchboard shows: calls and presence */
export function isSwitchboardEvent(e: ConsoleEvent): boolean {
	return (
		e.type === 'resync' ||
		e.type === 'pbx.link' ||
		e.type === 'queue.changed' ||
		e.type === 'extension.presence' ||
		e.type.startsWith('call.')
	);
}
