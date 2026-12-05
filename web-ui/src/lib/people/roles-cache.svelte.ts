/**
 * The role list for pickers and names, loaded once per page visit by the
 * pages that need it. Without role.view the list stays empty and the
 * pages fall back to the built-in roles (lib/people/people.ts).
 */

import { listRoles, type Role } from '#lib/api/roles.ts';
import { can } from '#lib/state/session.svelte.ts';

class RoleList {
	list = $state.raw<Role[]>([]);
	#loading: Promise<void> | null = null;

	load(force = false): Promise<void> {
		if (!can('role.view')) return Promise.resolve();
		if (this.#loading && !force) return this.#loading;
		this.#loading = listRoles().then(
			(list) => {
				this.list = list;
			},
			() => {
				this.#loading = null;
			}
		);
		return this.#loading;
	}
}

export const roleList = new RoleList();
