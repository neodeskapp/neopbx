/**
 * Pure helpers behind the data display components: status tones, initials,
 * avatar colours and addresses, display names, versions, and the one icon
 * per meaning.
 */

export type Tone = 'good' | 'waiting' | 'neutral' | 'warning' | 'danger';

const TONES: Record<Tone, readonly string[]> = {
	good: [
		'online',
		'ok',
		'success',
		'active',
		'running',
		'enabled',
		'on',
		'approved',
		'accepted',
		'passed',
		'done',
		'completed',
		'connected',
		'resolved',
		'healthy',
		'valid',
		'allowed',
		'yes'
	],
	waiting: [
		'pending',
		'waiting',
		'queued',
		'checking',
		'scheduled',
		'in_progress',
		'starting',
		'sending',
		'open'
	],
	neutral: [
		'offline',
		'stopped',
		'inactive',
		'disabled',
		'off',
		'rejected',
		'revoked',
		'expired',
		'deleted',
		'closed',
		'cancelled',
		'canceled',
		'skipped',
		'paused',
		'draft',
		'unknown',
		'low',
		'no',
		'none'
	],
	warning: ['warning', 'degraded', 'no_signal', 'partial', 'expiring', 'outdated', 'medium'],
	danger: [
		'error',
		'failed',
		'failure',
		'banned',
		'blocked',
		'denied',
		'invalid',
		'unreachable',
		'down',
		'critical',
		'high'
	]
};

/** Tone for a status word ("approved" → good); unknown words are neutral */
export function statusTone(word: string | null | undefined): Tone {
	const w = String(word ?? '')
		.trim()
		.toLowerCase()
		.replace(/[\s-]+/g, '_');
	if (w in TONES) return w as Tone;
	for (const [tone, words] of Object.entries(TONES) as [Tone, readonly string[]][]) {
		if (words.includes(w)) return tone;
	}
	return 'neutral';
}

/**
 * Initials, letters and digits only: first letter of the first two words
 * ("Lena Roth" → "LR", "demo_ui_admin" → "DU"), or the first two of a
 * single word ("admin" → "AD"). '' when there are none.
 */
export function initials(name: string | null | undefined, locale?: string): string {
	const words = String(name ?? '')
		.split(/[\s._@-]+/)
		.map((w) => Array.from(w).filter((ch) => /[\p{L}\p{N}]/u.test(ch)))
		.filter((chars) => chars.length > 0);
	if (!words.length) return '';
	const first = words[0] as string[];
	const picked =
		words.length > 1
			? (first[0] as string) + ((words[1] as string[])[0] as string)
			: first.slice(0, 2).join('');
	let upper: string;
	try {
		upper = picked.toLocaleUpperCase(locale);
	} catch {
		upper = picked.toUpperCase();
	}
	return Array.from(upper).slice(0, 2).join('');
}

/** Avatar colour 1..6 for a name; the same name always gets the same colour */
export function avatarColor(name: string | null | undefined): number {
	let h = 0;
	for (const ch of String(name ?? '')
		.trim()
		.toLowerCase())
		h = (h * 31 + (ch.codePointAt(0) ?? 0)) >>> 0;
	return (h % 6) + 1;
}

export interface PersonLike {
	id?: number | string | null;
	username?: string | null;
	name?: string | null;
	display_name?: string | null;
	first_name?: string | null;
	last_name?: string | null;
	has_avatar?: boolean | null;
	avatar_version?: string | number | null;
}

/** display_name, else first + last name, else username */
export function displayName(user: PersonLike | string | null | undefined): string {
	if (!user || typeof user !== 'object') return String(user ?? '').trim();
	const full = [user.first_name, user.last_name]
		.map((x) => String(x ?? '').trim())
		.filter(Boolean)
		.join(' ');
	return String(user.display_name ?? '').trim() || full || String(user.username ?? user.name ?? '').trim();
}

/** Profile picture URL of a console user, or '' for initials */
export function avatarUrl(user: PersonLike | null | undefined): string {
	if (!user) return '';
	const version = user.has_avatar === false ? '' : user.avatar_version;
	const id = user.id;
	if (!version || id === undefined || id === null || !/^[a-z0-9]+$/.test(String(id))) return '';
	return `/api/users/${encodeURIComponent(String(id))}/avatar?v=${encodeURIComponent(String(version))}`;
}

/** "v1.4.2" → "1.4.2" */
export function cleanVersion(v: unknown): string {
	return String(v ?? '')
		.trim()
		.replace(/^v(?=\d)/i, '');
}

/**
 * One icon per meaning (Material Symbols names), so the same action looks
 * the same everywhere.
 */
export const ICONS = {
	details: 'info',
	edit: 'edit',
	rename: 'drive_file_rename_outline',
	tags: 'sell',
	folder: 'folder',
	delete: 'delete',
	delete_forever: 'delete_forever',
	restore: 'restore_from_trash',
	copy: 'content_copy',
	download: 'download',
	upload: 'upload',
	export: 'download',
	refresh: 'refresh',
	add: 'add',
	approve: 'check',
	reject: 'close',
	accept: 'check',
	resolve: 'task_alt',
	open: 'arrow_forward',
	history: 'history',
	password: 'key',
	user: 'person',
	link: 'link',
	unlink: 'link_off',
	restart: 'restart_alt',
	enable: 'toggle_on',
	disable: 'toggle_off',
	qr: 'qr_code_2',
	settings: 'settings',
	search: 'search',
	send: 'send',
	print: 'print',
	revoke: 'cancel',
	view: 'visibility',
	hide: 'visibility_off',
	retry: 'replay',
	reload: 'autorenew',
	duplicate: 'control_point_duplicate',
	start: 'play_arrow',
	stop: 'stop',
	save: 'save',
	reset: 'settings_backup_restore',
	import: 'upload'
} as const;

export type IconMeaning = keyof typeof ICONS;

/** Glyph name for a meaning, or the name itself (letters, digits, underscores only) */
export function iconName(meaningOrName: string): string {
	const name = (ICONS as Record<string, string>)[meaningOrName] ?? meaningOrName;
	return name.replace(/[^a-z0-9_]/g, '');
}
