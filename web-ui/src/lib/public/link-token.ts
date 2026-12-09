/**
 * The token of a one-time link (/set-password#<token>, /confirm-email#<token>). The
 * browser never sends the part after # to the server; the page reads it,
 * keeps it for this tab so a reload keeps it, and takes it out of the
 * address bar so it does not stay in the history or on the screen.
 */

/** The tab's storage key; the token is gone with the tab */
export const LINK_TOKEN_KEY = 'neopbx.password-link';

/** A token as the server makes them: letters, digits, - and _ */
const SHAPE = /^[A-Za-z0-9_-]{16,200}$/;

/** The token in a fragment ("#abc"), or '' when it has none or another shape */
export function tokenFromHash(hash: string): string {
	let value: string;
	try {
		value = decodeURIComponent(hash.replace(/^#/, ''));
	} catch {
		return '';
	}
	return SHAPE.test(value) ? value : '';
}

function stored(key: string): string {
	try {
		return sessionStorage.getItem(key) ?? '';
	} catch {
		return '';
	}
}

/** The tab's storage key of a link that confirms an email address */
export const CONFIRM_TOKEN_KEY = 'neopbx.email-confirmation';

/** The token of the address (kept for the tab and taken out of the address bar), else the tab's kept one */
export function takeLinkToken(key: string = LINK_TOKEN_KEY): string {
	const fromLink = tokenFromHash(location.hash);
	if (location.hash) history.replaceState(history.state, '', location.pathname + location.search);
	if (fromLink) {
		try {
			sessionStorage.setItem(key, fromLink);
		} catch {
			/* without storage the token lives only in this page */
		}
		return fromLink;
	}
	return stored(key);
}

/** Forget the kept token: it was spent or cannot be used */
export function forgetLinkToken(key: string = LINK_TOKEN_KEY): void {
	try {
		sessionStorage.removeItem(key);
	} catch {
		/* nothing kept */
	}
}
