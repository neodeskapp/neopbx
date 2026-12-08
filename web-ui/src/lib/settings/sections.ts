/**
 * The eight Settings sections shown in the vertical side list on
 * /admin/settings (design/console Rail), and the sub-pages inside each
 * section. Pure data + helpers, tested without a DOM.
 */

export interface SettingsSubItem {
	id: string;
	href: string;
	labelKey: string;
	need: string | readonly string[];
}

export interface SettingsSectionDef {
	id: string;
	labelKey: string;
	items: readonly SettingsSubItem[];
}

export interface VisibleSettingsSection {
	id: string;
	labelKey: string;
	/** First visible sub-page in this section */
	href: string;
	items: readonly SettingsSubItem[];
}

export const SETTINGS_SECTIONS: readonly SettingsSectionDef[] = [
	{
		id: 'server',
		labelKey: 'server.nav.settings_server',
		items: [
			{
				id: 'general',
				href: '/admin/settings/server',
				labelKey: 'settings.tab_general',
				need: 'server.config'
			},
			{
				id: 'appearance',
				href: '/admin/settings/server/appearance',
				labelKey: 'settings.tab_appearance',
				need: 'server.config'
			},
			{
				id: 'calling',
				href: '/admin/settings/server/calling',
				labelKey: 'settings.tab_calling',
				need: 'server.config'
			}
		]
	},
	{
		id: 'network',
		labelKey: 'server.nav.settings_network',
		items: [
			{
				id: 'network',
				href: '/admin/settings/network',
				labelKey: 'settings.tab_network',
				need: 'server.config'
			},
			{
				id: 'media',
				href: '/admin/settings/network/media',
				labelKey: 'settings.tab_media',
				need: 'server.config'
			},
			{
				id: 'certificates',
				href: '/admin/settings/network/certificates',
				labelKey: 'settings.tab_certificates',
				need: 'server.config'
			},
			{
				id: 'phone-engine',
				href: '/admin/settings/network/phone-engine',
				labelKey: 'settings.phone_engine',
				need: 'server.config'
			}
		]
	},
	{
		id: 'security',
		labelKey: 'server.nav.settings_security',
		items: [
			{
				id: 'signin',
				href: '/admin/settings/security',
				labelKey: 'settings.tab_signin',
				need: 'server.config'
			},
			{
				id: 'sso',
				href: '/admin/settings/security/sso',
				labelKey: 'settings.tab_sso',
				need: 'integration.view'
			},
			{
				id: 'directory',
				href: '/admin/settings/security/directory',
				labelKey: 'settings.tab_directory',
				need: 'integration.view'
			},
			{
				id: 'protection',
				href: '/admin/settings/security/protection',
				labelKey: 'settings.attack_protection',
				need: 'server.config'
			}
		]
	},
	{
		id: 'mail',
		labelKey: 'server.nav.settings_mail',
		items: [
			{ id: 'mail', href: '/admin/settings/mail', labelKey: 'settings.tab_mail', need: 'server.config' },
			{ id: 'fax', href: '/admin/settings/mail/fax', labelKey: 'settings.tab_fax', need: 'server.config' }
		]
	},
	{
		id: 'recording',
		labelKey: 'server.nav.settings_recording',
		items: [
			{
				id: 'recordings',
				href: '/admin/settings/recording',
				labelKey: 'settings.tab_recordings',
				need: 'server.config'
			},
			{
				id: 'rules',
				href: '/admin/settings/recording/rules',
				labelKey: 'server.nav.recording_rules',
				need: 'recording.edit'
			},
			{
				id: 'speech',
				href: '/admin/settings/recording/speech',
				labelKey: 'settings.tab_speech',
				need: 'server.config'
			}
		]
	},
	{
		id: 'backup',
		labelKey: 'server.nav.settings_backup',
		items: [
			{
				id: 'backups',
				href: '/admin/settings/backup',
				labelKey: 'settings.tab_backups',
				need: 'backup.view'
			},
			{
				id: 'system',
				href: '/admin/settings/backup/system',
				labelKey: 'server.nav.system',
				need: 'server.config'
			}
		]
	},
	{
		id: 'integrations',
		labelKey: 'server.nav.settings_integrations',
		items: [
			{
				id: 'integrations',
				href: '/admin/settings/integrations',
				labelKey: 'server.nav.integrations',
				need: 'integration.view'
			},
			{
				id: 'lookup',
				href: '/admin/settings/integrations/lookup',
				labelKey: 'server.nav.lookup_providers',
				need: 'integration.view'
			},
			{
				id: 'tokens',
				href: '/admin/settings/integrations/tokens',
				labelKey: 'server.nav.tokens',
				need: 'token.create'
			},
			{
				id: 'api',
				href: '/admin/settings/integrations/api',
				labelKey: 'server.nav.api',
				need: ['token.create', 'integration.view', 'server.config']
			},
			{
				id: 'click-to-call',
				href: '/admin/settings/integrations/click-to-call',
				labelKey: 'server.nav.click_to_call',
				need: 'server.config'
			}
		]
	},
	{
		id: 'logs',
		labelKey: 'server.nav.settings_logs',
		items: [
			{ id: 'audit', href: '/admin/settings/logs', labelKey: 'server.nav.audit', need: 'audit.view' },
			{ id: 'events', href: '/admin/settings/logs/events', labelKey: 'server.nav.logs', need: 'log.view' }
		]
	}
];

/** Filter sections and sub-items to what this account may open */
export function visibleSettingsSections(
	can: (permission: string) => boolean,
	denied: (path: string) => boolean = () => false
): VisibleSettingsSection[] {
	const out: VisibleSettingsSection[] = [];
	for (const sec of SETTINGS_SECTIONS) {
		const items = sec.items.filter((it) => {
			const ok = typeof it.need === 'string' ? can(it.need) : it.need.some((p) => can(p));
			return ok && !denied(it.href);
		});
		const first = items[0];
		if (!first) continue;
		out.push({
			id: sec.id,
			labelKey: sec.labelKey,
			href: first.href,
			items
		});
	}
	return out;
}

/** Find the active Settings section and sub-item for the current path */
export function matchSettingsPath(
	sections: readonly VisibleSettingsSection[],
	pathname: string
): { section: VisibleSettingsSection | null; item: SettingsSubItem | null } {
	const clean = pathname.replace(/\/+$/, '') || '/';
	let best: { section: VisibleSettingsSection; item: SettingsSubItem; len: number } | null = null;
	for (const sec of sections) {
		for (const item of sec.items) {
			if (clean === item.href || clean.startsWith(item.href + '/')) {
				if (!best || item.href.length > best.len) {
					best = { section: sec, item, len: item.href.length };
				}
			}
		}
	}
	return best ? { section: best.section, item: best.item } : { section: null, item: null };
}

const ALL_VISIBLE_SECTIONS: readonly VisibleSettingsSection[] = SETTINGS_SECTIONS.map((s) => ({
	id: s.id,
	labelKey: s.labelKey,
	href: s.items[0]?.href ?? '/admin/settings',
	items: s.items
}));

/** Whether the account's visible Settings items permit opening pathname */
export function isSettingsPathAllowed(
	sections: readonly VisibleSettingsSection[],
	pathname: string
): boolean {
	if (sections.length === 0) return false;
	const clean = pathname.replace(/\/+$/, '') || '/';
	if (clean === '/admin/settings') return true;
	const known = matchSettingsPath(ALL_VISIBLE_SECTIONS, clean);
	const item = known.item;
	if (!item) return false;
	return sections.some((sec) => sec.items.some((it) => it.id === item.id));
}
