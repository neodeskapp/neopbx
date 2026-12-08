/**
 * The console's event socket, /ws/console-events: one per tab for every
 * signed-in person. The server sends only what the account may see. Each
 * message is a JSON object with a `type`; the shell hands every one to the
 * listeners (onConsoleEvents), and pages that show live data listen for
 * their own types. A message of type "notification" makes the bell load
 * its list again (notifications.svelte.ts).
 *
 * The server sends at most one frame per moment: a message, or a "batch"
 * whose `events` the listeners get one by one, in order. "resync" says
 * messages were left out (too many changed at once): pages that show
 * live state load it again. docs/live-events.md is the contract.
 */

import { socket, type LiveSocket } from '#lib/state/live.ts';

export const EVENTS_PATH = '/ws/console-events';

export type ConsoleEvent = Record<string, unknown> & { type: string };
type Listener = (event: ConsoleEvent) => void;

// A list of callbacks, not something markup reads
// eslint-disable-next-line svelte/prefer-svelte-reactivity
const listeners = new Set<Listener>();

/** Get every console event; returns the function that stops it */
export function onConsoleEvents(fn: Listener): () => void {
	listeners.add(fn);
	return () => listeners.delete(fn);
}

let sock: LiveSocket | null = null;
let openedOnce = false;

/** Hand a frame of the socket to the listeners (exported for tests) */
export function dispatch(data: unknown): void {
	if (!data || typeof data !== 'object' || Array.isArray(data)) return;
	const event = data as Record<string, unknown>;
	if (typeof event.type !== 'string' || !event.type) return;
	if (event.type === 'batch') {
		if (Array.isArray(event.events)) for (const e of event.events) dispatch(e);
		return;
	}
	for (const fn of listeners) fn(event as ConsoleEvent);
}

/** Open the socket (the shell calls it once) */
export function startLiveEvents(): void {
	if (sock) return;
	openedOnce = false;
	sock = socket(EVENTS_PATH, {
		onmessage: dispatch,
		onstatus: (status) => {
			if (status === 'open') {
				if (openedOnce) dispatch({ type: 'resync' });
				openedOnce = true;
			}
		}
	});
}

export function stopLiveEvents(): void {
	sock?.close();
	sock = null;
	openedOnce = false;
}

/** Close the socket and forget the listeners (sign-out) */
export function resetLiveEvents(): void {
	stopLiveEvents();
	listeners.clear();
}
