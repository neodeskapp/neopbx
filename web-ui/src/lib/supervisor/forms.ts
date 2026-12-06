/**
 * Small pieces of the supervisor pages without DOM: the departments a
 * wallboard can be made in, a department's queues, and the labels of
 * listen-in modes.
 */

import type { Department } from '#lib/api/departments.ts';
import type { QueueListItem } from '#lib/api/queues.ts';
import type { Mode } from '#lib/api/supervisor.ts';

/** The departments that have queues, by name; a department's id when its name is unknown */
export function boardDepartments(
	queues: readonly QueueListItem[],
	departments: readonly Department[]
): { value: string; label: string }[] {
	const names = new Map(departments.map((d) => [d.id, d.name]));
	const ids = [...new Set(queues.map((q) => q.department_id))];
	return ids
		.map((id) => ({ value: id, label: names.get(id) ?? id }))
		.sort((a, b) => a.label.localeCompare(b.label));
}

/** A department's queues by number */
export function queuesOf(queues: readonly QueueListItem[], departmentId: string): QueueListItem[] {
	return queues
		.filter((q) => q.department_id === departmentId)
		.sort((a, b) => a.number.length - b.number.length || a.number.localeCompare(b.number));
}

/** Literal keys, so the language test finds them */
export const MODE_KEY: Record<Mode, string> = {
	listen: 'supervisor.mode_listen',
	whisper: 'supervisor.mode_whisper',
	barge: 'supervisor.mode_barge'
};

export const MODE_ACTION_KEY: Record<Mode, string> = {
	listen: 'supervisor.listen',
	whisper: 'supervisor.whisper',
	barge: 'supervisor.barge'
};

export const MODE_DONE_KEY: Record<Mode, string> = {
	listen: 'supervisor.listen_started',
	whisper: 'supervisor.whisper_started',
	barge: 'supervisor.barge_started'
};

export const MODE_ICON: Record<Mode, string> = {
	listen: 'volume_up',
	whisper: 'mic',
	barge: 'call'
};
