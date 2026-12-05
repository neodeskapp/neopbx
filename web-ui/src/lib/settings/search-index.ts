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
		'server-name',
		'settings.general.server_name',
		'settings.general.server_title',
		['settings.general.server_name_help'],
		'server.config'
	],
	[
		'general',
		'default-language',
		'settings.general.language',
		'settings.general.server_title',
		['settings.general.language_help'],
		'server.config'
	],
	[
		'general',
		'server-time-zone',
		'settings.general.time_zone',
		'settings.general.server_title',
		['settings.general.time_zone_help'],
		'server.config'
	],
	[
		'general',
		'default-formats',
		'settings.general.formats',
		'settings.general.formats_title',
		['settings.general.formats_help'],
		'server.config'
	],
	[
		'general',
		'default-clock',
		'settings.general.clock',
		'settings.general.formats_title',
		[],
		'server.config'
	],
	[
		'appearance',
		'app-name',
		'settings.appearance.app_name',
		'settings.appearance.brand_title',
		['settings.appearance.app_name_help'],
		'server.config'
	],
	[
		'appearance',
		'app-description',
		'settings.appearance.app_description',
		'settings.appearance.brand_title',
		['settings.appearance.app_description_help'],
		'server.config'
	],
	[
		'appearance',
		'footer-text',
		'settings.appearance.footer_text',
		'settings.appearance.brand_title',
		['settings.appearance.footer_text_help'],
		'server.config'
	],
	[
		'appearance',
		'theme-mode',
		'settings.appearance.theme_mode',
		'settings.appearance.theme_title',
		['settings.appearance.theme_mode_help'],
		'server.config'
	],
	[
		'appearance',
		'theme-in-use',
		'settings.appearance.theme_in_use',
		'settings.appearance.theme_title',
		['settings.appearance.theme_in_use_help'],
		'server.config'
	],
	[
		'appearance',
		'accent-light',
		'settings.appearance.accent_light',
		'settings.appearance.theme_title',
		['settings.appearance.accent_help'],
		'server.config'
	],
	[
		'appearance',
		'accent-dark',
		'settings.appearance.accent_dark',
		'settings.appearance.theme_title',
		['settings.appearance.accent_help'],
		'server.config'
	],
	[
		'appearance',
		'logo',
		'settings.appearance.logo',
		'settings.appearance.pictures_title',
		['settings.appearance.logo_help'],
		'server.config'
	],
	[
		'appearance',
		'logo-dark',
		'settings.appearance.logo_dark',
		'settings.appearance.pictures_title',
		['settings.appearance.logo_dark_help'],
		'server.config'
	],
	[
		'appearance',
		'favicon',
		'settings.appearance.favicon',
		'settings.appearance.pictures_title',
		['settings.appearance.favicon_help'],
		'server.config'
	],
	[
		'network',
		'sip-port',
		'settings.network.sip_port',
		'settings.network.sip_title',
		['settings.network.sip_port_help'],
		'server.config'
	],
	[
		'network',
		'sip-tls-port',
		'settings.network.sip_tls_port',
		'settings.network.sip_title',
		['settings.network.sip_tls_port_help'],
		'server.config'
	],
	[
		'network',
		'rtp-port-start',
		'settings.network.rtp_start',
		'settings.network.rtp_title',
		[],
		'server.config'
	],
	['network', 'rtp-port-end', 'settings.network.rtp_end', 'settings.network.rtp_title', [], 'server.config'],
	[
		'network',
		'external-address',
		'settings.network.external',
		'settings.network.nat_title',
		['settings.network.external_help'],
		'server.config'
	],
	[
		'network',
		'local-networks',
		'settings.network.local',
		'settings.network.nat_title',
		['settings.network.local_help'],
		'server.config'
	],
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
	]
];

/**
 * Element ids of a place that are no settings of their own (forms, section
 * headings), by place, space separated: links to them find the place too.
 */
export const TAB_IDS: Readonly<Record<string, string>> = {
	appearance: 'themes-group pictures-group',
	network: 'sip-group rtp-group nat-group'
};
