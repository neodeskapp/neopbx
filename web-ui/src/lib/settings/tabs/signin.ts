/**
 * Settings › Sign-in: the server keeps seconds, the page shows minutes,
 * hours and days. These turn the server's answer into the page's values
 * and the changed values back into the request (unit tested).
 */

import type { AccountSettings, AccountSettingsChange } from '#lib/api/accountSettings.ts';

export interface SignInValues {
	[field: string]: unknown;
	idle_minutes: number;
	max_age_hours: number;
	remember_days: number;
	sessions_per_account: number;
	login_max_failures: number;
	lockout_minutes: number;
	address_max_failures: number;
	require_second_factor: boolean;
	passkey_sign_in: boolean;
	pictures_from_sign_in: boolean;
	console_allow_from: string[];
}

/** The fields with a number */
export type NumberField =
	| 'idle_minutes'
	| 'max_age_hours'
	| 'remember_days'
	| 'sessions_per_account'
	| 'login_max_failures'
	| 'lockout_minutes'
	| 'address_max_failures';

const MINUTE = 60;
const HOUR = 3600;
const DAY = 86400;

/** The page's values from the server's answer; the server's defaults while there is none */
export function toValues(s: AccountSettings | null): SignInValues {
	return {
		idle_minutes: Math.round((s?.session_idle_seconds ?? 1800) / MINUTE),
		max_age_hours: Math.round((s?.session_max_age_seconds ?? 43200) / HOUR),
		remember_days: Math.round((s?.remember_me_seconds ?? 2592000) / DAY),
		sessions_per_account: s?.sessions_per_account ?? 10,
		login_max_failures: s?.login_max_failures ?? 10,
		lockout_minutes: Math.round((s?.login_lockout_seconds ?? 900) / MINUTE),
		address_max_failures: s?.address_max_failures ?? 30,
		require_second_factor: s?.require_second_factor ?? false,
		passkey_sign_in: s?.passkey_sign_in ?? true,
		pictures_from_sign_in: s?.pictures_from_sign_in ?? true,
		console_allow_from: [...(s?.console_allow_from ?? [])]
	};
}

/** The request for the changed fields only: a field left out keeps its saved value */
export function toSettings(v: SignInValues, changed: readonly string[]): AccountSettingsChange {
	const out: AccountSettingsChange = {};
	const has = (f: string) => changed.includes(f);
	if (has('idle_minutes')) out.session_idle_seconds = Math.round(v.idle_minutes * MINUTE);
	if (has('max_age_hours')) out.session_max_age_seconds = Math.round(v.max_age_hours * HOUR);
	if (has('remember_days')) out.remember_me_seconds = Math.round(v.remember_days * DAY);
	if (has('sessions_per_account')) out.sessions_per_account = Math.round(v.sessions_per_account);
	if (has('login_max_failures')) out.login_max_failures = Math.round(v.login_max_failures);
	if (has('lockout_minutes')) out.login_lockout_seconds = Math.round(v.lockout_minutes * MINUTE);
	if (has('address_max_failures')) out.address_max_failures = Math.round(v.address_max_failures);
	if (has('require_second_factor')) out.require_second_factor = v.require_second_factor;
	if (has('passkey_sign_in')) out.passkey_sign_in = v.passkey_sign_in;
	if (has('pictures_from_sign_in')) out.pictures_from_sign_in = v.pictures_from_sign_in;
	if (has('console_allow_from'))
		out.console_allow_from = v.console_allow_from.map((e) => e.trim()).filter(Boolean);
	return out;
}
