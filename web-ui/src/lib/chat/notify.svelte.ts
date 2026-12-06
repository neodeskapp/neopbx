/**
 * How a chat page tells about a message that came while its conversation
 * is not in front of the reader (inventory CHAT-21): a toast in the page,
 * a short sound, and while the tab is hidden the browser's notification.
 * The sound and the notifications are this browser's choices, kept with
 * readPref; the browser asks for permission once, on a click.
 */

import type { ChatConversation, ChatMessage } from '#lib/api/chat.ts';
import { readPref, writePref } from '#lib/util/storage.ts';

export const PREF_SOUND = 'neopbx_chat_sound';
export const PREF_NOTIFY = 'neopbx_chat_notifications';

class ChatAlerts {
	sound = $state(readPref(PREF_SOUND) !== 'off');
	notify = $state(readPref(PREF_NOTIFY) === 'on');

	setSound(on: boolean): void {
		this.sound = on;
		writePref(PREF_SOUND, on ? 'on' : 'off');
	}

	/** Turns the browser's notifications on, asking for permission when it was not given. */
	async setNotify(on: boolean): Promise<boolean> {
		if (on && typeof Notification !== 'undefined' && Notification.permission !== 'granted') {
			const answer = await Notification.requestPermission();
			if (answer !== 'granted') on = false;
		}
		this.notify = on;
		writePref(PREF_NOTIFY, on ? 'on' : 'off');
		return on;
	}
}

export const chatAlerts = new ChatAlerts();

let audio: AudioContext | null = null;

/** Two short soft tones; nothing when the browser holds audio back. */
export function playChime(): void {
	try {
		audio ??= new AudioContext();
		const at = audio.currentTime;
		for (const [i, hz] of [880, 1320].entries()) {
			const osc = audio.createOscillator();
			const gain = audio.createGain();
			osc.frequency.value = hz;
			gain.gain.setValueAtTime(0, at + i * 0.12);
			gain.gain.linearRampToValueAtTime(0.08, at + i * 0.12 + 0.02);
			gain.gain.linearRampToValueAtTime(0, at + i * 0.12 + 0.11);
			osc.connect(gain).connect(audio.destination);
			osc.start(at + i * 0.12);
			osc.stop(at + i * 0.12 + 0.12);
		}
	} catch {
		// No audio: the toast and the notification still tell
	}
}

/** What the alert says: the conversation's title and the message's first words. */
export function alertText(
	m: ChatMessage,
	c: ChatConversation | null,
	fallback: string
): { title: string; body: string } {
	const title = c?.title || m.author.name || fallback;
	const body = m.body ? m.body.slice(0, 140) : '';
	return { title, body };
}

/** Shows the browser's notification while the tab is hidden; a click opens the conversation. */
export function showSystemNotification(title: string, body: string, open: () => void): void {
	if (!chatAlerts.notify || typeof Notification === 'undefined' || Notification.permission !== 'granted')
		return;
	if (typeof document !== 'undefined' && !document.hidden) return;
	try {
		const n = new Notification(title, { body, tag: 'neopbx-chat' });
		n.onclick = () => {
			window.focus();
			open();
			n.close();
		};
	} catch {
		// Some browsers allow notifications only from a service worker
	}
}
