/**
 * /api/roles and /api/permissions: built-in and custom roles, their
 * permissions and panel access, and the catalog of permissions and panel
 * sections. Shapes as in openapi.json (Role, RolePage, PermissionCatalog,
 * PanelAccess). A role is changed only by the owner or a system role that
 * outranks it; the owner role is fixed.
 */

import * as v from 'valibot';
import { Ok, api, wrapped } from './client.ts';
import { PanelAccessRows, pageOf, type Level } from './users.ts';

export const Role = v.object({
	key: v.string(),
	custom: v.boolean(),
	/** In the console language for a built-in role; a custom role's own name */
	name: v.string(),
	description: v.string(),
	/** A custom role's base; a built-in role's own key */
	base_role: v.string(),
	/** system: valid in every department; department: per membership */
	scope: v.picklist(['system', 'department']),
	rank: v.number(),
	permissions: v.array(v.string()),
	/** The permissions the role may ever hold */
	ceiling: v.array(v.string()),
	/** How many accounts hold the role */
	accounts: v.number(),
	created_at: v.nullable(v.string()),
	updated_at: v.nullable(v.string())
});
export type Role = v.InferOutput<typeof Role>;

export const RolePage = pageOf(Role);

export const CatalogPermission = v.object({
	name: v.string(),
	/** The panel section it belongs to; '' for none */
	section: v.string(),
	/** Counts only from a system role */
	system: v.boolean(),
	/** In English, for the docs; the console shows its own words */
	about: v.string()
});
export type CatalogPermission = v.InferOutput<typeof CatalogPermission>;

export const CatalogSection = v.object({
	key: v.string(),
	read: v.nullable(v.string()),
	write: v.nullable(v.string())
});
export type CatalogSection = v.InferOutput<typeof CatalogSection>;

export const PermissionCatalog = v.object({
	permissions: v.array(CatalogPermission),
	sections: v.array(CatalogSection)
});
export type PermissionCatalog = v.InferOutput<typeof PermissionCatalog>;

export function listRoles(signal?: AbortSignal): Promise<Role[]> {
	return api(wrapped(RolePage), '/api/roles', { signal }).then((p) => p.items);
}

export function getRole(key: string, signal?: AbortSignal): Promise<Role> {
	return api(wrapped(Role), `/api/roles/${encodeURIComponent(key)}`, { signal });
}

export function getCatalog(signal?: AbortSignal): Promise<PermissionCatalog> {
	return api(wrapped(PermissionCatalog), '/api/permissions', { signal });
}

export interface NewRole {
	key: string;
	name: string;
	description?: string;
	base_role: string;
	permissions?: string[];
}

export function createRole(body: NewRole): Promise<Role> {
	return api(wrapped(Role), '/api/roles', { method: 'POST', body });
}

/** Custom roles only */
export function updateRole(key: string, body: { name: string; description?: string }): Promise<Role> {
	return api(wrapped(Role), `/api/roles/${encodeURIComponent(key)}`, { method: 'PATCH', body });
}

/** Custom roles no account holds */
export function deleteRole(key: string): Promise<unknown> {
	return api(Ok, `/api/roles/${encodeURIComponent(key)}`, { method: 'DELETE' });
}

/** The role's permissions as a whole: a built-in role keeps the difference to its defaults as overrides */
export function setRolePermissions(key: string, permissions: string[]): Promise<Role> {
	return api(wrapped(Role), `/api/roles/${encodeURIComponent(key)}/permissions`, {
		method: 'PUT',
		body: { permissions }
	});
}

export function getRolePanelAccess(key: string, signal?: AbortSignal): Promise<PanelAccessRows> {
	return api(wrapped(PanelAccessRows), `/api/roles/${encodeURIComponent(key)}/panel-access`, { signal });
}

export function setRolePanelAccess(key: string, sections: Record<string, Level>): Promise<PanelAccessRows> {
	return api(wrapped(PanelAccessRows), `/api/roles/${encodeURIComponent(key)}/panel-access`, {
		method: 'PUT',
		body: { sections }
	});
}
