/**
 * Settings › Mail: the page's values from the server's answer, the save
 * request from the values, and the words and tones of the outbox (no DOM,
 * unit tested).
 */

import type { MailSettings, MailSettingsChange, Notice, OutboxEntry, Security } from '#lib/api/mail.ts';
import { NOTICES } from '#lib/api/mail.ts';

export interface MailValues {
	[field: string]: unknown;
	host: string;
	/** As typed: '' is the security's default */
	port: string;
	security: Security;
	username: string;
	/** A new password; '' keeps the stored one */
	password: string;
	from_address: string;
	from_name: string;
	new_sign_in: boolean;
	password_changed: boolean;
	second_factor_changed: boolean;
	token_created: boolean;
}

/** The port each security uses when none is typed */
export const DEFAULT_PORT: Readonly<Record<Security, number>> = { starttls: 587, tls: 465, none: 25 };

/** The page's values from the server's answer; empty settings while there is none */
export function toValues(s: MailSettings | null): MailValues {
	const security = s?.security ?? 'starttls';
	return {
		host: s?.host ?? '',
		port: s && s.host && s.port !== DEFAULT_PORT[security] ? String(s.port) : '',
		security,
		username: s?.username ?? '',
		password: '',
		from_address: s?.from_address ?? '',
		from_name: s?.from_name ?? '',
		new_sign_in: s?.notices.new_sign_in ?? true,
		password_changed: s?.notices.password_changed ?? true,
		second_factor_changed: s?.notices.second_factor_changed ?? true,
		token_created: s?.notices.token_created ?? true
	};
}

/**
 * The save request: the whole settings, since the server replaces them.
 * A password goes along only when one was typed, so the stored one stays
 * otherwise; a removed user name removes it on the server.
 */
export function toChange(v: MailValues): MailSettingsChange {
	const port = Number.parseInt(v.port.trim(), 10);
	const notices = Object.fromEntries(NOTICES.map((n) => [n, v[n] as boolean])) as Record<Notice, boolean>;
	return {
		host: v.host.trim(),
		port: Number.isFinite(port) ? port : 0,
		security: v.security,
		username: v.username.trim(),
		...(v.password ? { password: v.password } : {}),
		from_address: v.from_address.trim(),
		from_name: v.from_name.trim(),
		notices
	};
}

/** What the page says against a value before it asks the server; '' for fine */
export function checkPort(raw: string): string {
	const t = raw.trim();
	if (t === '') return '';
	const n = Number(t);
	return Number.isInteger(n) && n >= 1 && n <= 65535 ? '' : 'settings.mail.port_invalid';
}

export function checkAddress(raw: string): string {
	const t = raw.trim();
	if (t === '') return '';
	return /^[^\s@<>]+@[^\s@<>]+\.[^\s@<>]+$/.test(t) ? '' : 'settings.mail.address_invalid';
}

/** The words of each kind of mail in the outbox */
export const KIND_KEY: Readonly<Record<string, string>> = {
	welcome: 'settings.mail.kind_welcome',
	password_link: 'settings.mail.kind_password_link',
	password_reset: 'settings.mail.kind_password_reset',
	new_sign_in: 'settings.mail.kind_new_sign_in',
	password_changed: 'settings.mail.kind_password_changed',
	second_factor_added: 'settings.mail.kind_second_factor_added',
	second_factor_removed: 'settings.mail.kind_second_factor_removed',
	token_created: 'settings.mail.kind_token_created',
	test: 'settings.mail.kind_test'
};

/** The words of a kind of mail: its label key, or the kind itself for one the page does not know */
export function kindText(kind: string, t: (key: string) => string): string {
	const key = KIND_KEY[kind];
	return key ? t(key) : kind;
}

/** The words and tone of a row's status */
export function outboxStatus(e: Pick<OutboxEntry, 'status'>): {
	key: string;
	tone: 'good' | 'waiting' | 'danger';
} {
	switch (e.status) {
		case 'sent':
			return { key: 'settings.mail.status_sent', tone: 'good' };
		case 'failed':
			return { key: 'settings.mail.status_failed', tone: 'danger' };
		default:
			return { key: 'settings.mail.status_pending', tone: 'waiting' };
	}
}

/** The labels of the security choices */
export const SECURITY_KEY: Readonly<Record<Security, string>> = {
	starttls: 'settings.mail.security_starttls',
	tls: 'settings.mail.security_tls',
	none: 'settings.mail.security_none'
};

/** The labels and help of the notice switches */
export const NOTICE_KEY: Readonly<Record<Notice, { label: string; help: string }>> = {
	new_sign_in: { label: 'settings.mail.notice_new_sign_in', help: 'settings.mail.notice_new_sign_in_help' },
	password_changed: {
		label: 'settings.mail.notice_password_changed',
		help: 'settings.mail.notice_password_changed_help'
	},
	second_factor_changed: {
		label: 'settings.mail.notice_second_factor_changed',
		help: 'settings.mail.notice_second_factor_changed_help'
	},
	token_created: {
		label: 'settings.mail.notice_token_created',
		help: 'settings.mail.notice_token_created_help'
	}
};
