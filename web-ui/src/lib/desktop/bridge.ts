/**
 * The NeoPBX desktop app (apps/desktop) shows this web caller in its
 * window and puts a small bridge into the page as window.neopbxDesktop.
 * Through it the app asks the page to dial (a tel: or callto: link, the
 * shortcut, the tray), the incoming call window answers or declines, and
 * the page reports the phone's state, which drives the tray and that
 * window. In a browser there is no bridge and nothing here runs.
 *
 * The bridge is the app's; this file only checks its shape and maps the
 * softphone's snapshot to what the app takes. docs/apps.md lists the
 * bridge's functions; the app validates every value again.
 */

import type { Snapshot } from '#lib/softphone/types.ts';

export interface DialRequest {
	/** Digits with an optional + in front, * and # */
	number: string;
	/** Call at once (the shortcut); otherwise put the number in the field */
	call: boolean;
}

export interface CallAction {
	action: 'answer' | 'decline';
	call_id: string;
}

export interface RingingCall {
	call_id: string;
	number: string;
	name: string;
}

export interface DesktopState {
	/** The softphone's registration state (docs/web-caller.md) */
	registration: string;
	/** A call is up that is not ringing */
	in_call: boolean;
	/** The calls ringing here, newest last */
	ringing: RingingCall[];
}

export interface DesktopBridge {
	readonly version: 1;
	/** The computer's name, which names the app's device on the server (docs/own-devices.md). */
	readonly deviceName?: string;
	onDial(listener: (req: DialRequest) => void): () => void;
	onCallAction(listener: (action: CallAction) => void): () => void;
	reportState(state: DesktopState): void;
}

/** The desktop app's bridge, or null in a browser or with a bridge of another shape. */
export function desktopBridge(w: unknown = globalThis): DesktopBridge | null {
	const b = (w as { neopbxDesktop?: unknown }).neopbxDesktop as Partial<DesktopBridge> | undefined;
	if (!b || typeof b !== 'object' || b.version !== 1) return null;
	if (
		typeof b.onDial !== 'function' ||
		typeof b.onCallAction !== 'function' ||
		typeof b.reportState !== 'function'
	)
		return null;
	return b as DesktopBridge;
}

/** A number the app may ask for: what the bridge lets through, checked again. */
export function isDialable(n: unknown): n is string {
	return typeof n === 'string' && /^\+?[0-9*#]{1,32}$/.test(n);
}

/**
 * Text for the app: control characters become spaces and the text is cut
 * to max characters, because the app refuses a whole report with a longer
 * text or a control character in it.
 */
function plain(text: string, max: number): string {
	// eslint-disable-next-line no-control-regex
	return [...text.replace(/[\u0000-\u001f\u007f]/g, ' ')].slice(0, max).join('');
}

/**
 * What the app gets from a softphone snapshot. Names come from the
 * lookups the web caller made. A caller's number and name come from the
 * other side of the call, so they are made plain text of at most 64 and
 * 80 characters, what the app takes; the app shows only the ten newest
 * ringing calls.
 */
export function desktopState(
	s: Snapshot,
	nameOf: (number: string, fallback: string) => string
): DesktopState {
	const ringing = s.calls
		.filter((c) => c.state === 'ringing_in')
		.slice(-10)
		.map((c) => ({
			call_id: c.id,
			number: plain(c.remote.number, 64),
			name: plain(nameOf(c.remote.number, c.remote.name), 80)
		}));
	const in_call = s.calls.some((c) => c.state !== 'ringing_in' && c.state !== 'ended');
	return { registration: s.registration, in_call, ringing };
}

/** Two states are the same report: the page reports only changes. */
export function sameState(a: DesktopState | null, b: DesktopState): boolean {
	return a !== null && JSON.stringify(a) === JSON.stringify(b);
}

/** What connectDesktop needs from the web caller. */
export interface DesktopHost {
	/** Calls the softphone's listener with every new snapshot; returns the unsubscribe */
	subscribe(listener: (s: Snapshot) => void): () => void;
	answer(callId: string): Promise<void> | void;
	decline(callId: string): void;
	/** Places a call */
	dial(number: string): Promise<unknown>;
	/** Puts a number into the dial field and shows the phone page */
	prefill(number: string): void;
	nameOf(number: string, fallback: string): string;
	/** A call the app asked for could not start */
	failed?(err: unknown): void;
}

/**
 * Connects the web caller to the desktop app's bridge: dial requests and
 * the incoming call window's buttons come in, the phone's state goes out
 * on every change. Returns the function that disconnects.
 */
export function connectDesktop(bridge: DesktopBridge, host: DesktopHost): () => void {
	let last: DesktopState | null = null;
	const offState = host.subscribe((s) => {
		const next = desktopState(s, host.nameOf);
		if (sameState(last, next)) return;
		last = next;
		bridge.reportState(next);
	});
	const offDial = bridge.onDial((req) => {
		if (!req || !isDialable(req.number)) return;
		if (req.call) void Promise.resolve(host.dial(req.number)).catch((err: unknown) => host.failed?.(err));
		else host.prefill(req.number);
	});
	const offAction = bridge.onCallAction((a) => {
		if (!a || typeof a.call_id !== 'string') return;
		if (!last?.ringing.some((r) => r.call_id === a.call_id)) return;
		if (a.action === 'answer')
			void Promise.resolve(host.answer(a.call_id)).catch((err: unknown) => host.failed?.(err));
		else if (a.action === 'decline') host.decline(a.call_id);
	});
	return () => {
		offState();
		offDial();
		offAction();
	};
}
