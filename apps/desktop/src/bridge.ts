/**
 * The bridge between the web caller and the app (docs/apps.md): the
 * messages that cross it and their checks. The preload and the main
 * process both check every message, so a page that is not the server's
 * or a message of another shape changes nothing.
 *
 *   page -> app   reportState(state)    the phone's state: tray, incoming call window
 *   app -> page   onDial(listener)      a number to call or to put in the field
 *   app -> page   onCallAction(listener)  Answer or Decline in the incoming call window
 */

export const CHANNEL = {
	state: 'neopbx:state',
	dial: 'neopbx:dial',
	callAction: 'neopbx:call-action',
	incomingShow: 'neopbx:incoming-show',
	incomingAction: 'neopbx:incoming-action'
} as const;

export interface DialRequest {
	number: string;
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
	registration: string;
	in_call: boolean;
	ringing: RingingCall[];
}

const REGISTRATION = new Set([
	'off',
	'other_tab',
	'fetching_credentials',
	'connecting',
	'registering',
	'registered',
	'reconnecting',
	'failed'
]);
const ID = /^[A-Za-z0-9._:-]{1,128}$/;
const NUMBER = /^\+?[0-9*#]{1,32}$/;

const isObject = (v: unknown): v is Record<string, unknown> =>
	typeof v === 'object' && v !== null && !Array.isArray(v);
/** Text without control characters, at most max characters */
const text = (v: unknown, max: number): v is string =>
	typeof v === 'string' && [...v].length <= max && !/[\u0000-\u001f\u007f]/.test(v);

/** A state the page reports, or null when it is not one. At most ten ringing calls. */
export function readState(v: unknown): DesktopState | null {
	if (!isObject(v) || typeof v.registration !== 'string' || !REGISTRATION.has(v.registration)) return null;
	if (typeof v.in_call !== 'boolean' || !Array.isArray(v.ringing) || v.ringing.length > 10) return null;
	const ringing: RingingCall[] = [];
	for (const r of v.ringing) {
		if (
			!isObject(r) ||
			typeof r.call_id !== 'string' ||
			!ID.test(r.call_id) ||
			!text(r.number, 64) ||
			!text(r.name, 80)
		)
			return null;
		ringing.push({ call_id: r.call_id, number: r.number, name: r.name });
	}
	return { registration: v.registration, in_call: v.in_call, ringing };
}

/** A dial request for the page, or null. */
export function readDial(v: unknown): DialRequest | null {
	if (!isObject(v) || typeof v.number !== 'string' || !NUMBER.test(v.number) || typeof v.call !== 'boolean')
		return null;
	return { number: v.number, call: v.call };
}

/** An action of the incoming call window, or null. */
export function readCallAction(v: unknown): CallAction | null {
	if (
		!isObject(v) ||
		(v.action !== 'answer' && v.action !== 'decline') ||
		typeof v.call_id !== 'string' ||
		!ID.test(v.call_id)
	)
		return null;
	return { action: v.action, call_id: v.call_id };
}

/**
 * The computer's name as the web caller may send it to name its device:
 * letters, digits, dots, dashes and underscores, at most 40, the first
 * label of a dotted name.
 */
export function deviceNameHint(host: string): string {
	const first = host.split('.')[0] ?? '';
	return first.replace(/[^A-Za-z0-9_-]/g, '').slice(0, 40);
}
