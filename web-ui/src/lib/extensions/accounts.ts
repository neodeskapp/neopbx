/**
 * Accounts as the extension pages need them: every account the person may
 * see, for the account picker, the CSV import's matching by address and
 * the export's addresses; and which of them may still get an extension.
 */

import type { Extension } from '#lib/api/extensions.ts';
import { listUsers, type User } from '#lib/api/users.ts';

/** Every account account.view reaches, of one department with departmentId (the server caps a page at 500) */
export async function allUsers(departmentId = '', signal?: AbortSignal): Promise<User[]> {
	const out: User[] = [];
	for (let offset = 0; ; offset += 500) {
		const page = await listUsers({ department_id: departmentId, limit: 500, offset }, signal);
		out.push(...page.items);
		if (!page.items.length || out.length >= page.total) return out;
	}
}

/**
 * The accounts an extension of the department may link to: active ones
 * that belong to it or hold a system role, without an extension of their
 * own (the one being edited aside), by name.
 */
export function linkable(
	users: readonly User[],
	departmentId: string,
	linked: readonly Pick<Extension, 'id' | 'account_id'>[],
	editing: string | null
): User[] {
	const taken = new Set(linked.filter((x) => x.id !== editing && x.account_id).map((x) => x.account_id));
	return users
		.filter(
			(u) =>
				u.status === 'active' &&
				!taken.has(u.id) &&
				(u.system_role !== '' || u.memberships.some((m) => m.department_id === departmentId))
		)
		.sort((a, b) => a.display_name.localeCompare(b.display_name));
}

/** Accounts by address in lower case, for the CSV import */
export function byEmail(users: readonly User[]): Map<string, { id: string; name: string }> {
	const out = new Map<string, { id: string; name: string }>();
	for (const u of users) if (u.email) out.set(u.email.toLowerCase(), { id: u.id, name: u.display_name });
	return out;
}
