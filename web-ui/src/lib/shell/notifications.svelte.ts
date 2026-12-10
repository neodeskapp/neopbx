/**
 * The bell in the top bar: the person's newest notifications, at most ten,
 * newest first, with the unread ones counted. The server writes each
 * notification's text in the person's language; the bell only shows it.
 *
 * Loaded at start, every 30 s while the tab is visible (poll() pauses in a
 * hidden tab), when the list opens, and when a console event of type
 * "notification" arrives. After a 401 polling stops (the API client sends
 * the browser to the sign-in page).
 */

import { ApiError } from '#lib/api/client.ts';
import { poll } from '#lib/state/live.ts';
import {
	listNotifications,
	markAllNotificationsRead,
	markNotificationRead,
	type Notification
} from './api.ts';
import type { NotificationFeed } from '#kit/shell/NotificationsMenu.svelte';
import type { ConsoleEvent } from './live-events.svelte.ts';

export const POLL_MS = 30_000;

class Notifications {
	items = $state.raw<Notification[]>([]);
	unread = $state(0);
	loaded = $state(false);
	failed = $state(false);
}

export const notifications = new Notifications();

let stopPoll: (() => void) | null = null;
let inflight: Promise<void> | null = null;

/** Load the list now (one request at a time) */
export function loadNotifications(): Promise<void> {
	inflight ??= (async () => {
		try {
			const { items, unread } = await listNotifications();
			notifications.items = items;
			notifications.unread = unread;
			notifications.loaded = true;
			notifications.failed = false;
		} catch (err) {
			// Keep what was shown; with nothing to show, the list says so and offers a retry
			notifications.failed = true;
			if (err instanceof ApiError && err.status === 401) stopNotifications();
			throw err;
		} finally {
			inflight = null;
		}
	})();
	return inflight;
}

/** Start polling (the shell calls it once) */
export function startNotifications(): void {
	if (stopPoll) return;
	// The count on the bell keeps coming while live updates are paused: it moves nothing on the page
	stopPoll = poll(loadNotifications, { every: POLL_MS, essential: true });
}

export function stopNotifications(): void {
	stopPoll?.();
	stopPoll = null;
}

/** Forget everything (sign-out) */
export function resetNotifications(): void {
	stopNotifications();
	notifications.items = [];
	notifications.unread = 0;
	notifications.loaded = false;
	notifications.failed = false;
}

export async function markRead(id: string): Promise<void> {
	const item = notifications.items.find((i) => i.id === id);
	if (!item || item.read) return;
	await markNotificationRead(id);
	notifications.items = notifications.items.map((i) => (i.id === id ? { ...i, read: true } : i));
	notifications.unread = Math.max(0, notifications.unread - 1);
}

export async function markAllRead(): Promise<void> {
	await markAllNotificationsRead();
	notifications.items = notifications.items.map((i) => ({ ...i, read: true }));
	notifications.unread = 0;
}

/** A console event arrived: a new or changed notification loads the list again */
export function onConsoleEvent(event: ConsoleEvent): void {
	if (event.type === 'notification') void loadNotifications().catch(() => {});
}

export { safeLink } from '#lib/util/links.ts';

class Feed implements NotificationFeed {
	readonly #items = $derived(
		notifications.items.map((n) => ({
			id: n.id,
			icon: n.icon,
			title: n.title,
			detail: n.detail,
			link: n.link,
			read: n.read,
			createdAt: n.created_at
		}))
	);
	get items() {
		return this.#items;
	}
	get unread() {
		return notifications.unread;
	}
	get loaded() {
		return notifications.loaded;
	}
	get failed() {
		return notifications.failed;
	}
	load = loadNotifications;
	markRead = markRead;
	markAllRead = markAllRead;
}

/** The bell's notifications as the kit's frame reads them */
export const notificationFeed: NotificationFeed = new Feed();
