/**
 * The call components' plain shapes (types.ts) from the softphone's
 * snapshot. Pure, so the tests and the kit get the same words as the app.
 */

import { formatPhone } from '#lib/i18n/format.ts';
import { i18n, t } from '#lib/i18n/i18n.svelte.ts';
import { CALL_LABEL } from '#lib/softphone/labels.ts';
import type { CallSnapshot } from '#lib/softphone/types.ts';
import { qualityLevel, weakReason } from './quality.ts';
import type { CallView, ParkedView, RingingView } from './types.ts';

export interface ViewContext {
	now: number;
	/** The name the phonebook or the directory knows, '' for none */
	nameOf: (call: CallSnapshot) => string;
	muted: boolean;
	heldSince: Record<string, number>;
	recoveringSince: Record<string, number>;
	recordingSince: Record<string, number>;
}

const secondsSince = (now: number, at: number | undefined) =>
	at === undefined ? null : Math.max(0, Math.floor((now - at) / 1000));

/**
 * A number inside a sentence of a right-to-left language keeps its own
 * order ("+49 30 23125 417", not "417 23125 30 49+"): it is wrapped in a
 * left-to-right isolate. Left-to-right languages get it as it is.
 */
export function inSentence(number: string): string {
	return i18n.dir === 'rtl' && number ? `\u2066${number}\u2069` : number;
}

/** The number as people read it, or the hidden-number word */
export function shownNumber(number: string): string {
	return number ? formatPhone(number) : t('webcaller.history.hidden_number');
}

export function callView(c: CallSnapshot, x: ViewContext): CallView {
	const name = x.nameOf(c);
	const number = shownNumber(c.remote.number);
	const held = c.state === 'held';
	const talking = ['active', 'held', 'remote_held', 'recovering'].includes(c.state);
	const meta = name
		? t(c.direction === 'incoming' ? 'caller.call.called_you' : 'caller.call.you_called', {
				number: inSentence(number)
			})
		: t(c.direction === 'incoming' ? 'caller.call.incoming_call' : 'caller.call.outgoing_call');
	const reason = weakReason(c.quality);
	return {
		id: c.id,
		name: name || number,
		meta,
		seconds: c.answered_at ? Math.max(0, Math.floor((x.now - c.answered_at) / 1000)) : null,
		stateWord: talking ? '' : t(CALL_LABEL[c.state].key),
		held,
		heldSeconds: held ? (secondsSince(x.now, x.heldSince[c.id]) ?? 0) : null,
		muted: x.muted,
		reconnectingSeconds:
			c.state === 'recovering' ? (secondsSince(x.now, x.recoveringSince[c.id]) ?? 0) : null,
		quality: qualityLevel(c.quality),
		weakText: reason ? t(reason === 'loss' ? 'caller.call.weak_loss' : 'caller.call.weak_delay') : '',
		recordingSeconds: secondsSince(x.now, x.recordingSince[c.id]),
		talking,
		movedTo: null
	};
}

export function parkedView(c: CallSnapshot, x: ViewContext): ParkedView {
	return {
		id: c.id,
		name: x.nameOf(c) || shownNumber(c.remote.number),
		heldSeconds: secondsSince(x.now, x.heldSince[c.id]) ?? 0
	};
}

export function ringingView(c: CallSnapshot, nameOf: (call: CallSnapshot) => string): RingingView {
	const name = nameOf(c);
	return {
		id: c.id,
		name: name || shownNumber(c.remote.number),
		detail: name && c.remote.number ? formatPhone(c.remote.number) : '',
		line: t('webcaller.incoming.title')
	};
}
