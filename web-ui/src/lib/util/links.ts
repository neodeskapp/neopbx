/** NeoPBX's own addresses outside the console, in one place (the Help panel shows them) */

/** The source code and the issue tracker */
export const REPO_URL = 'https://github.com/neodeskapp/neopbx';

/** The documentation on the website */
export const DOCS_URL = 'https://neopbx.org/docs';

/**
 * A console address the server sent (a notification's link, a search
 * record), or the start page when it is anything else: it never leaves the
 * console or runs script. Whitespace and control characters are refused
 * too, because the browser drops tabs and line breaks from an address, so
 * "/\t/example.com" would open example.com.
 */
export function safeLink(href: string): string {
	return /^\/(?![/\\])[^\\\s\p{Cc}]*$/u.test(href) ? href : '/';
}
