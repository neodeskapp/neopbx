/**
 * The secret of an app invitation (/invite#v=1&secret=<secret>). The
 * browser never sends the part after # to the server; the page reads it,
 * keeps it for this tab so a reload keeps it, and takes it out of the
 * address bar so it does not stay in the history or on the screen. The
 * secret goes to the server only in the body of a request.
 */

/** The tab's storage key; the secret is gone with the tab */
export const INVITE_TOKEN_KEY = 'neopbx.invitation';

const SECRET = /^[0-9a-f]{64}$/;

/** The secret of a fragment ("#v=1&secret=..."), or '' when it has none, another version or another shape */
export function secretFromHash(hash: string): string {
	const params = new URLSearchParams(hash.replace(/^#/, ''));
	const keys = [...params.keys()];
	if (keys.length !== new Set(keys).size || params.get('v') !== '1') return '';
	const secret = params.get('secret') ?? '';
	return SECRET.test(secret) ? secret : '';
}

/** The link that hands the invitation to the phone app */
export function appLink(origin: string, secret: string): string {
	const params = new URLSearchParams({ v: '1', server: origin, secret });
	return 'neopbx://invite#' + params.toString();
}

function stored(): string {
	try {
		return sessionStorage.getItem(INVITE_TOKEN_KEY) ?? '';
	} catch {
		return '';
	}
}

/** The secret of the address (kept for the tab and taken out of the address bar), else the tab's kept one */
export function takeInviteSecret(): string {
	const fromLink = secretFromHash(location.hash);
	if (location.hash) history.replaceState(history.state, '', location.pathname + location.search);
	if (fromLink) {
		try {
			sessionStorage.setItem(INVITE_TOKEN_KEY, fromLink);
		} catch {
			/* without storage the secret lives only in this page */
		}
		return fromLink;
	}
	return stored();
}

/** Forget the kept secret: it was used or cannot be used */
export function forgetInviteSecret(): void {
	try {
		sessionStorage.removeItem(INVITE_TOKEN_KEY);
	} catch {
		/* nothing kept */
	}
}
