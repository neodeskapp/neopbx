/**
 * The console's event socket, /ws/console-events: one per tab for every
 * signed-in person. The server sends only what the account may see. Each
 * message is a JSON object with a `type`; the shell hands every one to the
 * listeners (onConsoleEvents), and pages that show live data listen for
 * their own types. A message of type "notification" makes the bell load
 * its list again (notifications.svelte.ts).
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

function dispatch(data: unknown): void {
	if (!data || typeof data !== 'object' || Array.isArray(data)) return;
	const event = data as Record<string, unknown>;
	if (typeof event.type !== 'string' || !event.type) return;
	for (const fn of listeners) fn(event as ConsoleEvent);
}

/** Open the socket (the shell calls it once) */
export function startLiveEvents(): void {
	if (sock) return;
	sock = socket(EVENTS_PATH, { onmessage: dispatch });
}

export function stopLiveEvents(): void {
	sock?.close();
	sock = null;
}

/** Close the socket and forget the listeners (sign-out) */
export function resetLiveEvents(): void {
	stopLiveEvents();
	listeners.clear();
}
