/**
 * One e2e account per built-in role, as cmd/devseed seeds them. They share
 * one password: the test stack (.github/test-stack/up.sh) writes it into
 * its secrets folder, and the runs get it from E2E_PASSWORD_FILE,
 * E2E_PASSWORD or E2E_SECRETS_DIR (never from the repository).
 */
import fs from 'node:fs';
import path from 'node:path';

export const ROLES = {
	owner: 'e2e_owner',
	system_admin: 'e2e_system_admin',
	manager: 'e2e_manager',
	group_admin: 'e2e_group_admin',
	receptionist: 'e2e_receptionist',
	user: 'e2e_user'
} as const;

export type Role = keyof typeof ROLES;

/** More seeded accounts: one with TOTP (secret in the secrets folder) and one the lockout test locks */
export const SECOND_FACTOR_USER = 'e2e_second_factor';
export const LOCKOUT_USER = 'e2e_lockout';

export const authFile = (role: Role) => `e2e/.auth/${role}.json`;

/** Where the console lives: the root, or the base the build was made for */
export const UI = process.env.NEOPBX_UI_BASE ?? '';

/** A file of the test stack's secrets folder (E2E_SECRETS_DIR), trimmed; '' when there is none */
export function stackSecret(name: string, dir = process.env.E2E_SECRETS_DIR ?? ''): string {
	if (!dir) return '';
	try {
		return fs.readFileSync(path.join(dir, name), 'utf8').trim();
	} catch {
		return '';
	}
}

/** The password of the e2e accounts */
export function e2ePassword(): string {
	if (process.env.E2E_PASSWORD) return process.env.E2E_PASSWORD;
	const file = process.env.E2E_PASSWORD_FILE;
	if (file) return fs.readFileSync(file, 'utf8').trim();
	return stackSecret('e2e_password');
}
