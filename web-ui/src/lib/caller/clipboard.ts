/**
 * Smart paste on the dial pad. A number on the clipboard is offered by
 * itself only where the browser already lets the page read the clipboard
 * without asking (Chromium after the person allowed it once, the desktop
 * app); elsewhere the dial pad offers a Paste word that reads it on a
 * click, which also works on a phone without a keyboard. Ctrl+V works
 * everywhere (the layout's paste handler).
 */

import { cleanNumber } from '#lib/webcaller/dial.ts';

/** The parts of `navigator` smart paste uses */
export interface ClipboardHost {
	clipboard?: { readText?: () => Promise<string> };
	permissions?: { query: (d: PermissionDescriptor) => Promise<{ state: string }> };
}

function reader(nav: ClipboardHost | undefined): (() => Promise<string>) | null {
	const read = nav?.clipboard?.readText;
	return typeof read === 'function' ? () => read.call(nav?.clipboard) : null;
}

/** The page can read the clipboard at all (a click on Paste) */
export function canPaste(nav: ClipboardHost | undefined): boolean {
	return reader(nav) !== null;
}

/** A date, which is written like a number but is none: "09.12.2026", "2026-12-09", "12/9/26" */
const DATE = /^\d{1,4}[./-]\d{1,2}[./-]\d{1,4}$/;

/**
 * What the dial pad offers by itself: a number of three digits and more
 * that is not a date. A click on Paste takes any number.
 */
function offerable(text: string): string {
	if (DATE.test(text.trim())) return '';
	const n = cleanNumber(text) ?? '';
	return n.replace(/[^0-9]/g, '').length >= 3 ? n : '';
}

/**
 * The number on the clipboard when the page may read it without asking,
 * '' otherwise: no permission yet, no clipboard, or text that is no number.
 * Never asks the person.
 */
export async function offeredNumber(nav: ClipboardHost | undefined): Promise<string> {
	const read = reader(nav);
	if (!read || !nav?.permissions) return '';
	try {
		const p = await nav.permissions.query({ name: 'clipboard-read' as PermissionName });
		if (p.state !== 'granted') return '';
		return offerable(await read());
	} catch {
		// Firefox and Safari do not know the permission name
		return '';
	}
}

/** Reads the clipboard after a click: the number in it, or null when it holds none */
export async function readNumber(nav: ClipboardHost | undefined): Promise<string | null> {
	const read = reader(nav);
	if (!read) return null;
	try {
		return cleanNumber(await read());
	} catch {
		return null;
	}
}
