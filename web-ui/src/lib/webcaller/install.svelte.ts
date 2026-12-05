/**
 * The installable web caller: the service worker (src/service-worker),
 * the browser's offer to install the app, and the messages between the
 * app and its service worker (the sentences notifications show, the call
 * a notification click asks to take).
 */

import { link } from '#lib/nav.ts';
import type { SwTexts } from './sw-logic.ts';

interface InstallPrompt extends Event {
	prompt(): Promise<void>;
	userChoice: Promise<{ outcome: 'accepted' | 'dismissed' }>;
}

class Install {
	/** The browser offers to install the app (Chrome and Edge) */
	offer = $state.raw<InstallPrompt | null>(null);
	/** The app runs installed, in its own window */
	installed = $state(false);
}

export const install = new Install();
let started = false;

/** Registers the service worker and follows the install offer. Once per page. */
export function startInstall(): void {
	if (started || typeof window === 'undefined') return;
	started = true;
	install.installed =
		window.matchMedia?.('(display-mode: standalone)').matches ||
		(navigator as { standalone?: boolean }).standalone === true;
	window.addEventListener('beforeinstallprompt', (e) => {
		e.preventDefault();
		install.offer = e as InstallPrompt;
	});
	window.addEventListener('appinstalled', () => {
		install.offer = null;
		install.installed = true;
	});
	if ('serviceWorker' in navigator) {
		const scope = link('/').replace(/\/?$/, '/');
		void navigator.serviceWorker
			.register(link('/service-worker.js'), { scope, type: import.meta.env.DEV ? 'module' : 'classic' })
			.catch(() => undefined);
	}
}

/** Shows the browser's install question; true when the person installed. */
export async function promptInstall(): Promise<boolean> {
	const offer = install.offer;
	if (!offer) return false;
	await offer.prompt();
	const choice = await offer.userChoice;
	install.offer = null;
	return choice.outcome === 'accepted';
}

/** Gives the service worker the sentences of its notifications in the person's language. */
export function sendTexts(texts: SwTexts): void {
	if (typeof navigator === 'undefined' || !('serviceWorker' in navigator)) return;
	void navigator.serviceWorker.ready
		.then((reg) => reg.active?.postMessage({ type: 'texts', texts }))
		.catch(() => undefined);
}

/** Calls fn when a notification click asks this tab to take a call. */
export function onAnswerRequest(fn: (callId: string) => void): () => void {
	if (typeof navigator === 'undefined' || !('serviceWorker' in navigator)) return () => {};
	const handler = (e: MessageEvent) => {
		const d = e.data as { type?: string; call_id?: string } | null;
		if (d?.type === 'answer' && typeof d.call_id === 'string') fn(d.call_id);
	};
	navigator.serviceWorker.addEventListener('message', handler);
	return () => navigator.serviceWorker.removeEventListener('message', handler);
}

/** The service worker's registration, null where there is none. */
export async function registration(): Promise<ServiceWorkerRegistration | null> {
	if (typeof navigator === 'undefined' || !('serviceWorker' in navigator)) return null;
	try {
		return (await navigator.serviceWorker.getRegistration(link('/').replace(/\/?$/, '/'))) ?? null;
	} catch {
		return null;
	}
}
