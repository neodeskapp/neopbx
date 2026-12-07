/**
 * The softphone's states, errors and snapshots. Every state is a plain word
 * the UI turns into a sentence with a language key: `softphone.registration.<state>`,
 * `softphone.call.<state>`, `softphone.microphone.<state>`,
 * `softphone.error.<code>` and `softphone.end.<reason>`.
 */

/** Where the softphone's registration is. */
export const REGISTRATION_STATES = [
	/** Not started, or stopped. */
	'off',
	/** Another tab of this browser holds the web caller. */
	'other_tab',
	/** Asking the server for the device's credentials. */
	'fetching_credentials',
	/** Opening the socket to the server. */
	'connecting',
	/** The socket is open; the REGISTER is on its way. */
	'registering',
	/** Calls can come in and go out. */
	'registered',
	/** The socket broke; trying again after a pause. */
	'reconnecting',
	/** Stopped for good until started again; `error` says why. */
	'failed'
] as const;
export type RegistrationState = (typeof REGISTRATION_STATES)[number];

/** Where one call is. */
export const CALL_STATES = [
	/** Our INVITE is out, nothing came back yet. */
	'dialing',
	/** The far end rings (180 or 183). */
	'ringing_out',
	/** A call for us rings here. */
	'ringing_in',
	/** Answered, media is being set up. */
	'connecting',
	/** Talking. */
	'active',
	/** We put the call on hold (the far end may also hold). */
	'held',
	/** Only the far end put the call on hold. */
	'remote_held',
	/** The socket broke during the call; audio may still flow, signalling recovers. */
	'recovering',
	/** Over; `end` says why. */
	'ended'
] as const;
export type CallState = (typeof CALL_STATES)[number];

/** What the browser lets the softphone do with the microphone. */
export const MICROPHONE_STATES = [
	/** Not asked yet in this page; the browser may ask the person. */
	'unknown',
	/** The browser is asking the person right now. */
	'asking',
	'granted',
	/** The person or a policy said no. */
	'denied',
	/** There is no microphone, or another program holds it. */
	'unavailable'
] as const;
export type MicrophoneState = (typeof MICROPHONE_STATES)[number];

/** Why a call ended. */
export const END_REASONS = [
	/** We hung up, declined or cancelled. */
	'local',
	/** The other side hung up. */
	'remote',
	'busy',
	'declined',
	/** The number does not exist. */
	'not_found',
	/** Nobody could be reached. */
	'unavailable',
	'no_answer',
	/** Someone else took the call (another device answered first). */
	'answered_elsewhere',
	/** We handed the call on with a transfer. */
	'transferred',
	/** The call went on on another device of ours (docs/own-devices.md). */
	'moved',
	/** The connection was lost and the call could not be recovered. */
	'network',
	/** No microphone: the call could not start. */
	'microphone',
	/** Anything else. */
	'failed'
] as const;
export type EndReason = (typeof END_REASONS)[number];

/** The typed errors of the softphone. */
export const ERROR_CODES = [
	/** The account has no extension (409 no_extension). */
	'no_extension',
	/** The web device is switched off (409 device_disabled or socket 4403). */
	'device_disabled',
	/** The session ended (401, socket 4401). */
	'signed_out',
	/** Another socket of the same device took over (socket 4000). */
	'replaced',
	/** Asterisk refused the registration (wrong or expired password). */
	'registration_refused',
	/** The browser has no WebRTC or no WebSocket. */
	'unsupported_browser',
	'microphone_denied',
	'microphone_unavailable',
	/** The server could not be reached. */
	'network',
	/** The person already uses as many devices as they may (409 device_limit). */
	'device_limit',
	/** Anything the server answered that the softphone did not expect. */
	'server'
] as const;
export type ErrorCode = (typeof ERROR_CODES)[number];

export class SoftphoneError extends Error {
	readonly code: ErrorCode;
	constructor(code: ErrorCode, message?: string) {
		super(message ?? code);
		this.name = 'SoftphoneError';
		this.code = code;
	}
}

/** Who is at the other end. */
export interface Party {
	/** The number or user, as SIP names it. */
	number: string;
	/** The display name, '' for none. */
	name: string;
}

/** Call quality numbers from the browser's statistics. */
export interface Quality {
	/** Round trip time to Asterisk, null until known. */
	rtt_ms: number | null;
	/** Jitter of the audio we receive. */
	jitter_ms: number | null;
	/** Share of the audio packets that did not arrive, since the call started. */
	packets_lost_percent: number | null;
	/** The codec of the audio we receive, "opus". */
	codec: string | null;
}

export interface CallSnapshot {
	id: string;
	direction: 'incoming' | 'outgoing';
	state: CallState;
	remote: Party;
	/** When the call was answered (ms since the epoch), null before. */
	answered_at: number | null;
	/** When it ended, null before. */
	ended_at: number | null;
	end: EndReason | null;
	/** The far end holds the call. */
	remote_hold: boolean;
	/** A transfer is under way. */
	transferring: boolean;
	quality: Quality | null;
}

export interface AudioDevice {
	id: string;
	label: string;
}

export interface Snapshot {
	registration: RegistrationState;
	/** Why the registration failed or is reconnecting. */
	error: ErrorCode | null;
	microphone: MicrophoneState;
	muted: boolean;
	/** The device's extension and name once credentials came. */
	extension: string | null;
	display_name: string | null;
	/** This browser's device and its name, which the person may change under Your devices. */
	device_id: string | null;
	device_name: string | null;
	calls: CallSnapshot[];
	/** The call the microphone and speaker belong to. */
	current: string | null;
	microphones: AudioDevice[];
	speakers: AudioDevice[];
	/** The chosen devices, '' for the browser's default. */
	microphone_id: string;
	speaker_id: string;
	ringer_id: string;
	/** The browser can choose the speaker (setSinkId). */
	can_choose_speaker: boolean;
}
