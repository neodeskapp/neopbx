/**
 * One e2e account per built-in role. They share one password: the test
 * server is seeded with it, and the runs get it from E2E_PASSWORD_FILE or
 * E2E_PASSWORD (never from the repository).
 */
export const ROLES = {
	owner: 'e2e_owner',
	system_admin: 'e2e_system_admin',
	manager: 'e2e_manager',
	group_admin: 'e2e_group_admin',
	receptionist: 'e2e_receptionist',
	user: 'e2e_user'
} as const;

export type Role = keyof typeof ROLES;

export const authFile = (role: Role) => `e2e/.auth/${role}.json`;

/** Where the console lives: the root, or the base the build was made for */
export const UI = process.env.NEOPBX_UI_BASE ?? '';
