/**
 * The one list of settings: every setting with the element that shows it.
 * The search on the Settings page and the search in the top bar (Ctrl K)
 * both read it; other words for a setting are in search-terms.ts. Add a
 * row here when a page of settings gains a setting, so the search finds it.
 *
 * Each entry: place (a tab or page of tabs.ts), element id it jumps to,
 * label key, section key, up to two hint keys (searched too), and what a
 * person needs to see it: '' for everyone who may open the place, a
 * permission, or 'owner'.
 */

export type IndexRow = readonly [
	place: string,
	id: string,
	label: string,
	section: string,
	hints: readonly string[],
	need: string
];

export const SEARCH_INDEX: readonly IndexRow[] = [
	[
		'general',
		'multi-company',
		'settings.multi_company',
		'settings.companies',
		['settings.multi_company_help'],
		'server.config'
	],
	['signin', 'session-idle', 'settings.idle', 'settings.sessions', ['settings.idle_help'], 'server.config'],
	[
		'signin',
		'session-max-age',
		'settings.max_age',
		'settings.sessions',
		['settings.max_age_help'],
		'server.config'
	],
	[
		'signin',
		'session-remember',
		'settings.remember',
		'settings.sessions',
		['settings.remember_help'],
		'server.config'
	],
	[
		'signin',
		'sessions-per-account',
		'settings.per_account',
		'settings.sessions',
		['settings.per_account_help'],
		'server.config'
	],
	[
		'signin',
		'login-max-failures',
		'settings.max_failures',
		'settings.lockout_title',
		['settings.max_failures_help'],
		'server.config'
	],
	[
		'signin',
		'login-lockout',
		'settings.lockout',
		'settings.lockout_title',
		['settings.lockout_help'],
		'server.config'
	],
	[
		'signin',
		'address-max-failures',
		'settings.address_failures',
		'settings.lockout_title',
		['settings.address_failures_help'],
		'server.config'
	],
	[
		'signin',
		'require-second-factor',
		'settings.require_factor',
		'settings.factor_title',
		['settings.require_factor_help'],
		'server.config'
	],
	[
		'signin',
		'console-allow-from',
		'settings.allow_from',
		'settings.network_title',
		['settings.network_desc'],
		'server.config'
	],
	[
		'general',
		'public-url',
		'settings.public_url',
		'settings.address_title',
		['settings.public_url_help'],
		'server.config'
	],
	[
		'signin',
		'passkey-sign-in',
		'settings.passkey_sign_in',
		'settings.factor_title',
		['settings.passkey_sign_in_help'],
		'server.config'
	],
	[
		'mail',
		'mail-host',
		'settings.mail.host',
		'settings.mail.server_title',
		['settings.mail.host_help'],
		'server.config'
	],
	[
		'mail',
		'mail-security',
		'settings.mail.security',
		'settings.mail.server_title',
		['settings.mail.security_help'],
		'server.config'
	],
	['mail', 'mail-port', 'settings.mail.port', 'settings.mail.server_title', [], 'server.config'],
	[
		'mail',
		'mail-username',
		'settings.mail.username',
		'settings.mail.server_title',
		['settings.mail.username_help'],
		'server.config'
	],
	[
		'mail',
		'mail-password',
		'settings.mail.password',
		'settings.mail.server_title',
		['settings.mail.password_help'],
		'server.config'
	],
	[
		'mail',
		'mail-from-address',
		'settings.mail.from_address',
		'settings.mail.sender_title',
		['settings.mail.from_address_help'],
		'server.config'
	],
	[
		'mail',
		'mail-from-name',
		'settings.mail.from_name',
		'settings.mail.sender_title',
		['settings.mail.from_name_help'],
		'server.config'
	],
	[
		'mail',
		'mail-notice-new_sign_in',
		'settings.mail.notice_new_sign_in',
		'settings.mail.notices_title',
		['settings.mail.notice_new_sign_in_help'],
		'server.config'
	],
	[
		'mail',
		'mail-notice-password_changed',
		'settings.mail.notice_password_changed',
		'settings.mail.notices_title',
		['settings.mail.notice_password_changed_help'],
		'server.config'
	],
	[
		'mail',
		'mail-notice-second_factor_changed',
		'settings.mail.notice_second_factor_changed',
		'settings.mail.notices_title',
		['settings.mail.notice_second_factor_changed_help'],
		'server.config'
	],
	[
		'mail',
		'mail-notice-token_created',
		'settings.mail.notice_token_created',
		'settings.mail.notices_title',
		['settings.mail.notice_token_created_help'],
		'server.config'
	]
];

/**
 * Element ids of a place that are no settings of their own (forms, section
 * headings), by place, space separated: links to them find the place too.
 */
export const TAB_IDS: Readonly<Record<string, string>> = {
	mail: 'mail-test mail-outbox mail-server-group mail-sender-group mail-notices-group',
	general: 'address-group'
};
