/**
 * The roles and departments the group map and the defaults offer, loaded
 * once by the provider sheet and the directory tab. Department roles for
 * everyone who edits; system roles (never the owner) only for the owner,
 * since only the owner gives them (the server refuses anyone else).
 */

import { allDepartments, type Department } from '#lib/api/departments.ts';
import type { Role } from '#lib/api/roles.ts';
import { t } from '#lib/i18n/i18n.svelte.ts';
import { DEPARTMENT_ROLES } from '#lib/people/labels.ts';
import { roleName, sortRoles } from '#lib/people/people.ts';
import { roleList } from '#lib/people/roles-cache.svelte.ts';
import { can, session } from '#lib/state/session.svelte.ts';

export interface Option {
	value: string;
	label: string;
}

/** The department roles and, for the owner, the system roles but owner; in rank order */
export function ruleRoleOptions(roles: readonly Role[], isOwner: boolean): Option[] {
	const list = roles.length
		? sortRoles(roles).filter((r) => r.key !== 'owner' && (r.scope === 'department' || isOwner))
		: DEPARTMENT_ROLES.map((key) => ({ key }));
	return list.map((r) => ({ value: r.key, label: roleName(r.key, roles, t) }));
}

/** The keys of the system roles: they take no department */
export function systemRoleKeys(roles: readonly Role[]): string[] {
	const keys = roles.filter((r) => r.scope === 'system').map((r) => r.key);
	return keys.length ? keys : ['owner', 'system_admin'];
}

class Choices {
	departments = $state.raw<Department[]>([]);
	loaded = $state(false);

	/** Loads what the account may read: without department.view or role.view that list stays empty */
	async load(): Promise<void> {
		const [depts] = await Promise.all([
			can('department.view') ? allDepartments() : Promise.resolve([]),
			can('role.view') ? roleList.load() : Promise.resolve()
		]);
		this.departments = depts;
		this.loaded = true;
	}

	get roles(): Option[] {
		return ruleRoleOptions(roleList.list, session.isOwner);
	}

	/** Department roles only: the default role of people no rule matches */
	get defaultRoles(): Option[] {
		const system = this.systemRoles;
		return this.roles.filter((r) => !system.includes(r.value));
	}

	get systemRoles(): string[] {
		return systemRoleKeys(roleList.list);
	}

	get departmentOptions(): Option[] {
		return this.departments.map((d) => ({ value: d.id, label: d.name }));
	}

	/** The default department's id, '' while none is known */
	get defaultDepartment(): string {
		return this.departments.find((d) => d.is_default)?.id ?? this.departments[0]?.id ?? '';
	}
}

export const choices = new Choices();
