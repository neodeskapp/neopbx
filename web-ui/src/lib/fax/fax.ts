/**
 * Words of faxes and boxes without DOM: the text of an error code, who
 * reads a box, mail addresses as typed. The list, the reader and the
 * sender of the console and the web caller share faxes.ts, store.svelte.ts
 * and send.svelte.ts. Unit tested in tests/unit/fax.
 */

/** The text keys of the error codes (fax.Fax.error), named literally */
export const ERROR_KEY: Readonly<Record<string, string>> = {
	busy: 'fax.error.busy',
	no_answer: 'fax.error.no_answer',
	unavailable: 'fax.error.unavailable',
	trunks_failed: 'fax.error.trunks_failed',
	no_route: 'fax.error.no_route',
	barred: 'fax.error.barred',
	blocked: 'fax.error.blocked',
	refused: 'fax.error.refused',
	unknown_number: 'fax.error.unknown_number',
	fax_failed: 'fax.error.fax_failed',
	hung_up: 'fax.error.hung_up',
	timeout: 'fax.error.timeout',
	incomplete: 'fax.error.incomplete',
	no_pages: 'fax.error.no_pages',
	too_large: 'fax.error.too_large',
	no_extension: 'fax.error.no_extension',
	recipient_invalid: 'fax.error.recipient_invalid',
	sender_left: 'fax.error.sender_left',
	cancelled: 'fax.error.cancelled',
	failed: 'fax.error.failed'
};

/** The text key of why a fax failed, '' when it went well */
export function errorKey(code: string): string {
	if (!code) return '';
	return ERROR_KEY[code] ?? 'fax.error.failed';
}

/** The text keys of who reads a box */
export const KIND_KEY = {
	user: 'fax.kind_user',
	department: 'fax.kind_department',
	shared: 'fax.kind_shared'
} as const;

export const KIND_HINT_KEY = {
	user: 'fax.kind_user_hint',
	department: 'fax.kind_department_hint',
	shared: 'fax.kind_shared_hint'
} as const;

/** Mail addresses from a text: one per line or separated by commas */
export function mailList(text: string): string[] {
	return text
		.split(/[\n,;]+/)
		.map((s) => s.trim())
		.filter(Boolean);
}
