/**
 * Unified draft model for Settings > Sign-in and security.
 * Combines account sign-in settings, LDAP directory settings, password rules,
 * automatic-block thresholds and server call limits under one SettingsDraft so
 * the section has one Save bar while still sending only the changed endpoints.
 */

import type { AccountSettings } from '#lib/api/accountSettings.ts';
import type { LdapSettings } from '#lib/api/identity.ts';
import type { CallLimits, PasswordPolicy, SecuritySettings } from '#lib/api/security.ts';
import { directoryValues, type DirectoryValues } from '#lib/identity/identity.ts';
import {
	toLimitValues,
	toProtectionValues,
	type LimitValues,
	type ProtectionValues
} from '#lib/security/security.ts';
import { toValues as toSignInValues, type SignInValues } from '#lib/settings/tabs/signin.ts';

/** The named members of a values type, without its string index signature */
type Known<T> = keyof { [K in keyof T as string extends K ? never : K]: T[K] } & string;

export type SecurityDraftValues = {
	[K in Known<SignInValues> as `acct_${K}`]: SignInValues[K];
} & {
	[K in Known<DirectoryValues> as `ldap_${K}`]: DirectoryValues[K];
} & {
	pwd_min_length: number;
	pwd_require_mixed_case: boolean;
	pwd_require_digit: boolean;
	pwd_require_symbol: boolean;
	pwd_refuse_common: boolean;
	pwd_refuse_username: boolean;
} & {
	[K in Known<ProtectionValues> as `prot_${K}`]: ProtectionValues[K];
} & {
	[K in Known<LimitValues> as `lim_${K}`]: LimitValues[K];
};

function prefix<T extends Record<string, unknown>>(p: string, obj: T): Record<string, unknown> {
	const out: Record<string, unknown> = {};
	for (const [k, v] of Object.entries(obj)) out[`${p}${k}`] = v;
	return out;
}

export function extractPrefixed<T extends Record<string, unknown>>(p: string, all: SecurityDraftValues): T {
	const out: Record<string, unknown> = {};
	for (const [k, v] of Object.entries(all)) {
		if (k.startsWith(p)) out[k.slice(p.length)] = v;
	}
	return out as T;
}

export function changedFieldsWithPrefix(fields: readonly string[], p: string): string[] {
	return fields.filter((f) => f.startsWith(p)).map((f) => f.slice(p.length));
}

export function buildSecurityDraftValues(parts: {
	account: AccountSettings | null;
	ldap: LdapSettings | null;
	password: PasswordPolicy | null;
	protection: SecuritySettings | null;
	limits: CallLimits | null;
}): SecurityDraftValues {
	const acct = toSignInValues(parts.account);
	const ldap = directoryValues(parts.ldap);
	const pwd = parts.password ?? {
		min_length: 8,
		require_mixed_case: false,
		require_digit: false,
		require_symbol: false,
		refuse_common: false,
		refuse_username: false
	};
	const prot = toProtectionValues(parts.protection);
	const lim = toLimitValues(parts.limits);
	return {
		...prefix('acct_', acct),
		...prefix('ldap_', ldap),
		pwd_min_length: pwd.min_length,
		pwd_require_mixed_case: pwd.require_mixed_case,
		pwd_require_digit: pwd.require_digit,
		pwd_require_symbol: pwd.require_symbol,
		pwd_refuse_common: pwd.refuse_common,
		pwd_refuse_username: pwd.refuse_username,
		...prefix('prot_', prot),
		...prefix('lim_', lim)
	} as SecurityDraftValues;
}
