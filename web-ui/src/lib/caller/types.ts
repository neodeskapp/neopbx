/**
 * The plain shapes the call components take. A container (CallArea in the
 * layout, the kit, a test) fills them from the softphone; the components
 * draw them and call back. docs/caller-design.md lists which part fills
 * which member.
 */

import type { QualityLevel } from './quality.ts';

/** One call as the call screen draws it */
export interface CallView {
	id: string;
	/** The name, or the number when no name is known */
	name: string;
	/** One line under the name: how the call came, and the number */
	meta: string;
	/** Talking time in seconds, null before the answer */
	seconds: number | null;
	/** A word for a call that is not talking yet ("Calling", "Ringing"), '' once it talks */
	stateWord: string;
	held: boolean;
	/** Seconds on hold, null when not held */
	heldSeconds: number | null;
	muted: boolean;
	/** Seconds since the connection broke, null while it is fine */
	reconnectingSeconds: number | null;
	quality: QualityLevel;
	/** The sentence of a weak call, '' when it is not weak */
	weakText: string;
	/** Seconds since recording started, null when not recording */
	recordingSeconds: number | null;
	/** The controls only work once the call talks */
	talking: boolean;
	/** The call went to another of your devices: its name; null while here (several devices part) */
	movedTo: string | null;
}

/** The call waiting on hold while another one is up */
export interface ParkedView {
	id: string;
	name: string;
	heldSeconds: number;
}

/** A call that rings */
export interface RingingView {
	id: string;
	name: string;
	/** The number and what the phonebook knows, '' for a hidden number */
	detail: string;
	/** Which line or number was called ("Incoming call", "Incoming on the Support line") */
	line: string;
}

/** What the call screen offers, from what the server can do */
export interface CallFeatures {
	record: boolean;
	join: boolean;
	/** Noise suppression on the device: null hides the row (noise part) */
	noise: { on: boolean } | null;
	/** Move this call to another device: false hides the row (several devices part) */
	move: boolean;
	/** The mini window can open */
	mini: boolean;
	/** Tooltips with the keys (the desktop) */
	tips: boolean;
}
