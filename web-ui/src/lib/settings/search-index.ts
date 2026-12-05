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
		'certificates',
		'cert-public-host',
		'certs.public_host',
		'certs.host_title',
		['certs.public_host_help'],
		'server.config'
	],
	[
		'certificates',
		'cert-warn-days',
		'certs.warn_days',
		'certs.host_title',
		['certs.warn_days_help'],
		'server.config'
	],
	[
		'certificates',
		'cert-source',
		'certs.source',
		'certs.source_title',
		['certs.source_help', 'certs.source_acme'],
		'server.config'
	],
	[
		'certificates',
		'cert-acme-email',
		'certs.acme_email',
		'certs.source_title',
		['certs.acme_email_help'],
		'server.config'
	],
	[
		'certificates',
		'cert-acme-directory',
		'certs.acme_directory',
		'certs.source_title',
		['certs.acme_directory_help', 'certs.directory_staging'],
		'server.config'
	],
	[
		'certificates',
		'cert-acme-challenge',
		'certs.acme_challenge',
		'certs.source_title',
		['certs.acme_challenge_help'],
		'server.config'
	],
	[
		'certificates',
		'cert-cert-file',
		'certs.cert_file',
		'certs.source_title',
		['certs.cert_file_help'],
		'server.config'
	],
	[
		'certificates',
		'cert-key-file',
		'certs.key_file',
		'certs.source_title',
		['certs.key_file_help'],
		'server.config'
	],
	['certificates', 'cert-sip-tls', 'certs.sip_tls', 'certs.use_title', ['certs.use_desc'], 'server.config']
];

/**
 * Element ids of a place that are no settings of their own (forms, section
 * headings), by place, space separated: links to them find the place too.
 */
export const TAB_IDS: Readonly<Record<string, string>> = {
	certificates: 'certificate-in-use certificate-host certificate-source certificate-use cert-acme-order'
};
