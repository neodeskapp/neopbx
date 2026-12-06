/**
 * Browser notifications of the web caller: an incoming call while the
 * tab is hidden shows one when the person allowed notifications, through
 * the service worker where there is one (it can bring the app back on a
 * click), else a plain Notification.
 */

import { link } from '#lib/nav.ts';
import type { CallSnapshot } from '#lib/softphone/types.ts';
import { readPref } from '#lib/util/storage.ts';

/** The per-browser switch of in-tab call notifications ("off" turns them off). */
export const NOTIFY_PREF = 'neopbx_call_notifications';

export function notificationsAllowed(): boolean {
	return (
		typeof Notification !== 'undefined' &&
		Notification.permission === 'granted' &&
		readPref(NOTIFY_PREF) !== 'off'
	);
}

export async function notifyIncoming(call: CallSnapshot, name: string, title: string): Promise<void> {
	if (typeof document === 'undefined' || !document.hidden || !notificationsAllowed()) return;
	const options: NotificationOptions = {
		body: name,
		tag: 'call-' + call.id,
		requireInteraction: true,
		icon: link('/img/brand/favicon.svg'),
		data: { url: link('/phone') }
	};
	try {
		const reg = await navigator.serviceWorker?.getRegistration();
		if (reg) {
			await reg.showNotification(title, options);
			return;
		}
		const n = new Notification(title, options);
		n.onclick = () => {
			window.focus();
			n.close();
		};
	} catch {
		/* the browser refused; the ring tone still plays */
	}
}

/** Closes the notification of a call that stopped ringing. */
export async function closeIncoming(callId: string): Promise<void> {
	try {
		const reg = await navigator.serviceWorker?.getRegistration();
		for (const n of (await reg?.getNotifications({ tag: 'call-' + callId })) ?? []) n.close();
	} catch {
		/* nothing to close */
	}
}
