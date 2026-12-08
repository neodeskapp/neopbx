/**
 * The eight Settings sections shown in the vertical side list on
 * /admin/settings (design/console Rail), each one page. Pure data and
 * helpers, tested without a DOM.
 */

export interface SettingsAccessCheck {
	permission: string;
	panel?: string;
}

export interface SettingsSubItem {
	id: string;
	href: string;
	labelKey: string;
	need: string | readonly string[];
	checks?: readonly SettingsAccessCheck[];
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
				id: 'server',
				href: '/admin/settings/server',
				labelKey: 'server.nav.settings_server',
				need: 'server.config',
				checks: [{ permission: 'server.config', panel: 'settings' }]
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
				labelKey: 'server.nav.settings_network',
				need: 'server.config',
				checks: [{ permission: 'server.config', panel: 'settings' }]
			}
		]
	},
	{
		id: 'security',
		labelKey: 'server.nav.settings_security',
		items: [
			{
				id: 'security',
				href: '/admin/settings/security',
				labelKey: 'server.nav.settings_security',
				need: ['server.config', 'integration.view'],
				checks: [
					{ permission: 'server.config', panel: 'settings' },
					{ permission: 'integration.view', panel: 'integrations' }
				]
			}
		]
	},
	{
		id: 'mail',
		labelKey: 'server.nav.settings_mail',
		items: [
			{
				id: 'mail',
				href: '/admin/settings/mail',
				labelKey: 'server.nav.settings_mail',
				need: 'server.config',
				checks: [{ permission: 'server.config', panel: 'settings' }]
			}
		]
	},
	{
		id: 'recording',
		labelKey: 'server.nav.settings_recording',
		items: [
			{
				id: 'recording',
				href: '/admin/settings/recording',
				labelKey: 'server.nav.settings_recording',
				need: ['server.config', 'recording.edit'],
				checks: [
					{ permission: 'server.config', panel: 'settings' },
					{ permission: 'recording.edit', panel: 'recordings' }
				]
			}
		]
	},
	{
		id: 'backup',
		labelKey: 'server.nav.settings_backup',
		items: [
			{
				id: 'backup',
				href: '/admin/settings/backup',
				labelKey: 'server.nav.settings_backup',
				need: ['backup.view', 'server.config'],
				checks: [
					{ permission: 'backup.view', panel: 'backup' },
					{ permission: 'server.config', panel: 'settings' }
				]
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
				labelKey: 'server.nav.settings_integrations',
				need: ['integration.view', 'token.create', 'server.config'],
				checks: [
					{ permission: 'integration.view', panel: 'integrations' },
					{ permission: 'token.create', panel: 'tokens' },
					{ permission: 'server.config', panel: 'settings' }
				]
			}
		]
	},
	{
		id: 'logs',
		labelKey: 'server.nav.settings_logs',
		items: [
			{
				id: 'logs',
				href: '/admin/settings/logs',
				labelKey: 'server.nav.settings_logs',
				need: ['audit.view', 'log.view'],
				checks: [
					{ permission: 'audit.view', panel: 'audit' },
					{ permission: 'log.view', panel: 'logs' }
				]
			}
		]
	}
];

/** Filter sections and sub-items to what this account may open */
export function visibleSettingsSections(
	can: (permission: string, panel?: string) => boolean,
	denied: (path: string) => boolean = () => false
): VisibleSettingsSection[] {
	const out: VisibleSettingsSection[] = [];
	for (const sec of SETTINGS_SECTIONS) {
		const items = sec.items.filter((it) => {
			const ok = it.checks
				? it.checks.some((c) => can(c.permission, c.panel))
				: typeof it.need === 'string'
					? can(it.need)
					: it.need.some((p) => can(p));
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
