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
		'directory',
		'ldap-enabled',
		'identity.ldap_enabled',
		'identity.ldap_connection',
		['identity.ldap_enabled_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-host',
		'identity.host',
		'identity.ldap_connection',
		['identity.host_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-security',
		'identity.security',
		'identity.ldap_connection',
		['identity.security_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-port',
		'identity.port',
		'identity.ldap_connection',
		['identity.port_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-skip-verify',
		'identity.skip_verify',
		'identity.ldap_connection',
		['identity.skip_verify_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-ca',
		'identity.ca_certificate',
		'identity.ldap_connection',
		['identity.ca_certificate_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-timeout',
		'identity.timeout',
		'identity.ldap_connection',
		['identity.timeout_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-networks',
		'identity.allowed_networks',
		'identity.ldap_connection',
		['identity.allowed_networks_hint'],
		'integration.view'
	],
	[
		'directory',
		'ldap-bind-dn',
		'identity.bind_dn',
		'identity.ldap_search',
		['identity.bind_dn_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-bind-password',
		'identity.bind_password',
		'identity.ldap_search',
		['identity.bind_password_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-base-dn',
		'identity.base_dn',
		'identity.ldap_search',
		['identity.base_dn_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-user-filter',
		'identity.user_filter',
		'identity.ldap_search',
		['identity.user_filter_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-attr-username',
		'identity.attr_username',
		'identity.ldap_search',
		['identity.attr_username_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-direct-bind',
		'identity.direct_bind_dn',
		'identity.ldap_search',
		['identity.direct_bind_dn_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-auto-create',
		'identity.auto_create',
		'identity.ldap_accounts',
		['identity.auto_create_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-default-department',
		'identity.default_department',
		'identity.ldap_accounts',
		['identity.default_department_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-default-role',
		'identity.default_role',
		'identity.ldap_accounts',
		['identity.default_role_hint'],
		'integration.view'
	],
	[
		'directory',
		'ldap-group-filter',
		'identity.group_filter',
		'identity.ldap_accounts',
		['identity.group_filter_help'],
		'integration.view'
	],
	[
		'directory',
		'ldap-group-map',
		'identity.group_map',
		'identity.ldap_accounts',
		['identity.ldap_group_map_hint'],
		'integration.view'
	]
];

/**
 * Element ids of a place that are no settings of their own (forms, section
 * headings), by place, space separated: links to them find the place too.
 */
export const TAB_IDS: Readonly<Record<string, string>> = {
	sso: 'sso-title',
	directory: 'ldap-connection ldap-search ldap-accounts'
};
