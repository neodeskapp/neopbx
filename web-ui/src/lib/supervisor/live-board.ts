/**
 * Pure state, event, filtering and formatting helpers for Supervisor > Live
 * (/supervisor/live). Tested without DOM.
 */

import * as v from 'valibot';
import { LiveCall, type LiveParty } from '#lib/api/calls.ts';
import { formatPhone } from '#lib/i18n/format.ts';
import type {
	MonitorSession,
	SupervisorLiveAgent,
	SupervisorLiveBoard,
	SupervisorLiveCall,
	SupervisorLiveQueue,
	SwitchboardParty,
	SwitchboardWaiting
} from '#lib/api/supervisor.ts';
import type { ConsoleEvent } from '#lib/shell/live-events.svelte.ts';

export type AgentPresenceKind = 'available' | 'on-call' | 'away' | 'offline';

/** Seconds elapsed since an ISO timestamp, clamped at 0 */
export function secondsSince(iso: string | null | undefined, nowMs: number): number {
	if (!iso) return 0;
	const t = Date.parse(iso);
	return Number.isNaN(t) ? 0 : Math.max(0, Math.floor((nowMs - t) / 1000));
}

/** MM:SS (or H:MM:SS over an hour) for live timers and wait lengths */
export function formatTimer(totalSeconds: number): string {
	const s = Math.max(0, Math.floor(totalSeconds));
	const h = Math.floor(s / 3600);
	const m = Math.floor((s % 3600) / 60);
	const sec = s % 60;
	const mm = String(m).padStart(2, '0');
	const ss = String(sec).padStart(2, '0');
	return h > 0 ? `${h}:${mm}:${ss}` : `${mm}:${ss}`;
}

/** Display label for a call party: name when set, else extension or formatted phone number */
export function partyLabel(
	p: { name: string; extension?: string; number: string } | null | undefined
): string {
	if (!p) return '';
	return p.name || p.extension || formatPhone(p.number);
}

/** Formatted display number or extension for a party */
export function partyNumber(p: { extension?: string; number: string } | null | undefined): string {
	if (!p) return '';
	return p.extension || formatPhone(p.number);
}

/** Who is speaking with the caller on an active call (the agent/answered side) */
export function callCounterparty(c: SupervisorLiveCall): LiveParty {
	if (c.answered_by && (c.answered_by.name || c.answered_by.extension || c.answered_by.number)) {
		return c.answered_by;
	}
	return c.to;
}

/** The extension id to target when starting listen/whisper/barge or blind transfer */
export function callTargetExtension(c: SupervisorLiveCall, ownExtensionId = ''): string {
	if (c.answered_by?.extension_id && c.answered_by.extension_id !== ownExtensionId) {
		return c.answered_by.extension_id;
	}
	for (const p of c.parties) {
		if (p.extension_id && p.extension_id !== ownExtensionId) return p.extension_id;
	}
	if (c.answered_by?.extension_id) return c.answered_by.extension_id;
	return c.parties.find((p) => p.extension_id)?.extension_id ?? c.to.extension_id ?? c.from.extension_id;
}

/** Whether a console event concerns the live board */
export function isLiveBoardEvent(e: ConsoleEvent): boolean {
	return (
		e.type === 'resync' ||
		e.type === 'pbx.link' ||
		e.type === 'queue.changed' ||
		e.type === 'parking.changed' ||
		e.type === 'extension.presence' ||
		e.type === 'extension.status' ||
		e.type.startsWith('call.')
	);
}

/**
 * Whether an event warrants a debounced snapshot refresh from
 * GET /api/supervisor/live (for queue counters, parked slots, sessions, or
 * server-side permissions). Plain call.started/ringing/held/resumed bursts
 * update in-place without triggering extra requests.
 */
export function shouldRefreshBoard(e: ConsoleEvent): boolean {
	return (
		e.type === 'resync' ||
		e.type === 'pbx.link' ||
		e.type === 'queue.changed' ||
		e.type === 'parking.changed' ||
		e.type === 'call.answered' ||
		e.type === 'call.transferred' ||
		e.type === 'call.ended'
	);
}

function toSwitchboardParty(p: LiveParty): SwitchboardParty {
	return { extension_id: p.extension_id, number: p.extension || p.number, name: p.name };
}

/**
 * Applies a single console WebSocket event onto the current board snapshot
 * in-place, returning a new board object when changed (or the same reference
 * when unaffected). Keeps 200-call bursts smooth with zero reload storms.
 */
export function applyBoardEvent(
	board: SupervisorLiveBoard,
	event: ConsoleEvent,
	permissions: { canControl: boolean; canListen: boolean }
): SupervisorLiveBoard {
	if (event.type === 'pbx.link') {
		const link = event.link as { connected?: unknown } | undefined;
		if (typeof link?.connected === 'boolean') {
			return { ...board, live: link.connected };
		}
		return board;
	}

	if (event.type === 'extension.presence') {
		const ext = event.extension as
			{ id?: unknown; state?: unknown; registered_devices?: unknown } | undefined;
		if (typeof ext?.id !== 'string' || typeof ext.state !== 'string') return board;
		let changed = false;
		const agents = board.agents.map((a) => {
			if (a.extension_id !== ext.id) return a;
			changed = true;
			return {
				...a,
				line: ext.state as string,
				devices_online: typeof ext.registered_devices === 'number' ? ext.registered_devices : a.devices_online
			};
		});
		return changed ? { ...board, agents } : board;
	}

	if (event.type === 'extension.status') {
		const st = event.status as { extension_id?: unknown; status?: unknown; message?: unknown } | undefined;
		if (typeof st?.extension_id !== 'string' || typeof st.status !== 'string') return board;
		let changed = false;
		const agents = board.agents.map((a) => {
			if (a.extension_id !== st.extension_id) return a;
			changed = true;
			return {
				...a,
				status: st.status as string,
				status_message: typeof st.message === 'string' ? st.message : a.status_message
			};
		});
		return changed ? { ...board, agents } : board;
	}

	if (event.type === 'queue.changed') {
		const q = event.queue as { id?: unknown; waiting?: unknown } | undefined;
		if (typeof q?.id !== 'string' || typeof q.waiting !== 'number') return board;
		let changed = false;
		const queues = board.queues.map((item) => {
			if (item.id !== q.id) return item;
			changed = true;
			return { ...item, waiting: q.waiting as number };
		});
		return changed ? { ...board, queues } : board;
	}

	if (!event.type.startsWith('call.')) return board;
	const parsed = v.safeParse(LiveCall, event.call);
	if (!parsed.success) return board;
	const c = parsed.output;
	const ownId = board.own_extension?.extension_id ?? '';

	if (event.type === 'call.ended' || c.state === 'ended') {
		const calls = board.calls.filter((x) => x.id !== c.id);
		const waiting = board.waiting.filter((x) => x.call_id !== c.id);
		const sessions = board.sessions.filter((s) => s.call_id !== c.id && s.target_call_id !== c.id);
		const agents = board.agents.map((a) =>
			a.calls.some((ac) => ac.call_id === c.id)
				? { ...a, calls: a.calls.filter((ac) => ac.call_id !== c.id) }
				: a
		);
		return { ...board, calls, waiting, sessions, agents };
	}

	const prev = board.calls.find((x) => x.id === c.id);
	const prevWait = board.waiting.find((w) => w.call_id === c.id);
	const matchedQueue =
		prev?.queue ??
		prevWait?.queue ??
		(() => {
			if (c.to.extension_id) return null;
			const found = board.queues.find((q) => q.number === c.to.number);
			return found ? { id: found.id, number: found.number, name: found.name } : null;
		})();

	const isMine =
		!!ownId &&
		(c.from.extension_id === ownId ||
			c.to.extension_id === ownId ||
			c.answered_by?.extension_id === ownId ||
			c.parties.some((p) => p.extension_id === ownId));

	const targetExt = callTargetExtension(
		{ ...c, queue: matchedQueue, recording: false, may_control: false, may_listen: false, may_park: false },
		ownId
	);
	const wasTalking = prev?.state === 'talking';
	const updatedCall: SupervisorLiveCall = {
		...c,
		queue: matchedQueue,
		recording: prev?.recording ?? false,
		may_control: prev?.may_control ?? (permissions.canControl || isMine),
		may_listen:
			c.state === 'talking' && !c.emergency
				? wasTalking
					? (prev?.may_listen ?? false)
					: permissions.canListen && !!ownId && !!targetExt && targetExt !== ownId
				: false,
		may_park:
			c.state === 'talking' && !c.emergency
				? wasTalking
					? (prev?.may_park ?? false)
					: permissions.canControl && board.park_slots.length > 0
				: false
	};

	const calls = prev
		? board.calls.map((x) => (x.id === c.id ? updatedCall : x))
		: [updatedCall, ...board.calls];

	let waiting = board.waiting.filter((w) => w.call_id !== c.id);
	if (
		(c.state === 'ringing' || c.state === 'routing') &&
		!c.emergency &&
		c.direction !== 'outbound' &&
		matchedQueue !== null
	) {
		const entry: SwitchboardWaiting = {
			call_id: c.id,
			kind: 'queue',
			from: toSwitchboardParty(c.from),
			to: toSwitchboardParty(c.to),
			queue: matchedQueue,
			department_id: c.department_id,
			since: prevWait?.since ?? c.started_at,
			may_divert: prevWait?.may_divert ?? (permissions.canControl || (!!ownId && c.to.extension_id === ownId))
		};
		waiting = [...waiting, entry];
	}

	return { ...board, calls, waiting };
}

/** Active calls excluding calls currently waiting to be answered in Waiting in queue */
export function activeCallsForBoard(
	calls: readonly SupervisorLiveCall[],
	waiting: readonly SwitchboardWaiting[]
): SupervisorLiveCall[] {
	const waitIds = new Set(waiting.map((w) => w.call_id));
	return calls.filter((c) => !waitIds.has(c.id));
}

/** Filters active calls by caller, callee, number, extension, queue or trunk */
export function filterActiveCalls(calls: readonly SupervisorLiveCall[], query: string): SupervisorLiveCall[] {
	const q = query.trim().toLowerCase();
	if (!q) return [...calls];
	return calls.filter((c) => {
		const parts = [
			c.from.name,
			c.from.number,
			c.from.extension,
			c.to.name,
			c.to.number,
			c.to.extension,
			c.answered_by?.name ?? '',
			c.answered_by?.number ?? '',
			c.answered_by?.extension ?? '',
			c.queue?.name ?? '',
			c.trunk_name
		];
		return parts.some((p) => p.toLowerCase().includes(q));
	});
}

/** Filters waiting calls by caller, number, queue or target extension */
export function filterWaitingCalls(
	waiting: readonly SwitchboardWaiting[],
	query: string
): SwitchboardWaiting[] {
	const q = query.trim().toLowerCase();
	if (!q) return [...waiting];
	return waiting.filter((w) =>
		[w.from.name, w.from.number, w.to.name, w.to.number, w.queue?.name ?? ''].some((p) =>
			p.toLowerCase().includes(q)
		)
	);
}

/**
 * Callers waiting in a queue: the sum of the visible queues' own counts, the
 * one number the ribbon and every queue card show. Calls that ring a person
 * directly are calls up now, never waiting.
 */
export function boardWaitingCount(queues: readonly SupervisorLiveQueue[]): number {
	return queues.reduce((sum, q) => sum + q.waiting, 0);
}

/** Longest current wait in seconds across waiting calls and queue callers */
export function longestWaitSeconds(
	waiting: readonly SwitchboardWaiting[],
	queues: readonly SupervisorLiveQueue[],
	nowMs: number
): number {
	let longest = 0;
	for (const w of waiting) {
		longest = Math.max(longest, secondsSince(w.since, nowMs));
	}
	for (const q of queues) {
		if (q.longest_waiting_since) {
			longest = Math.max(longest, secondsSince(q.longest_waiting_since, nowMs));
		}
		for (const c of q.callers) {
			longest = Math.max(longest, secondsSince(c.waiting_since, nowMs));
		}
	}
	return longest;
}

/** Presence dot kind for an agent row */
export function agentPresenceKind(agent: SupervisorLiveAgent, queueId: string): AgentPresenceKind {
	if (
		agent.calls.length > 0 ||
		agent.line === 'on_call' ||
		agent.line === 'on_hold' ||
		agent.line === 'ringing'
	) {
		return 'on-call';
	}
	const qMem =
		queueId !== 'all'
			? agent.queues.find((q) => q.queue_id === queueId)
			: (agent.queues.find((q) => q.on_break) ?? agent.queues[0]);
	if (qMem?.on_break) return 'away';
	if (queueId !== 'all' && qMem && !qMem.logged_in) return 'offline';
	if (agent.line === 'offline') return 'offline';
	if (agent.status !== 'available') return 'away';
	return 'available';
}

/** Filters agents by queue chip ('all' or queue id) and optional search text */
export function filterBoardAgents(
	agents: readonly SupervisorLiveAgent[],
	queueFilter: string,
	query: string
): SupervisorLiveAgent[] {
	const q = query.trim().toLowerCase();
	return agents
		.filter((a) => {
			if (queueFilter !== 'all' && !a.queues.some((m) => m.queue_id === queueFilter)) {
				return false;
			}
			if (!q) return true;
			return (
				a.name.toLowerCase().includes(q) ||
				a.number.toLowerCase().includes(q) ||
				a.department_name.toLowerCase().includes(q)
			);
		})
		.sort((a, b) => a.number.length - b.number.length || a.number.localeCompare(b.number));
}

/**
 * Whether an agent is free to take a queue call right now (mirrors server
 * isAgentFree): online and idle, status available, not on a call, and logged
 * in (not on break) in the selected queue or at least one visible queue.
 */
export function isQueueAgentFree(agent: SupervisorLiveAgent, queueId: string): boolean {
	if (
		agent.calls.length > 0 ||
		agent.line !== 'idle' ||
		agent.status !== 'available'
	) {
		return false;
	}
	const memberReady = (q: SupervisorLiveAgent['queues'][number]) =>
		q.logged_in && !q.on_break && (q.state === null || q.state === 'available' || q.state === 'ready');
	if (queueId !== 'all') {
		const qm = agent.queues.find((q) => q.queue_id === queueId);
		return !!qm && memberReady(qm);
	}
	if (agent.queues.length === 0) return true;
	if (agent.queues.some((q) => q.on_break)) return false;
	return agent.queues.some(memberReady);
}

/**
 * Counts free vs total agents for the summary figure ribbon. When queues exist,
 * counts unique agents assigned to visible queues (or the selected queue) so
 * the ribbon and queue cards agree on what counts as an agent and as free.
 */
export function agentAvailability(
	agents: readonly SupervisorLiveAgent[],
	queues: readonly SupervisorLiveQueue[],
	queueFilter: string
): { free: number; total: number } {
	if (queueFilter !== 'all') {
		const q = queues.find((item) => item.id === queueFilter);
		if (q) return { free: q.free_agents, total: q.total_agents };
	}
	const pool = queues.length > 0 ? agents.filter((a) => a.queues.length > 0) : agents;
	let free = 0;
	for (const a of pool) {
		if (isQueueAgentFree(a, 'all')) free++;
	}
	return { free, total: pool.length };
}

/** Active listen-in sessions for a given call */
export function sessionsForCall(sessions: readonly MonitorSession[], callId: string): MonitorSession[] {
	return sessions.filter((s) => s.target_call_id === callId);
}

/** Candidate extensions for the transfer drawer: free first, then others, excluding current parties */
export function transferTargets(
	agents: readonly SupervisorLiveAgent[],
	excludeExtensionIds: readonly string[],
	query: string
): SupervisorLiveAgent[] {
	const excluded = new Set(excludeExtensionIds.filter(Boolean));
	const q = query.trim().toLowerCase();
	const list = agents.filter((a) => {
		if (excluded.has(a.extension_id)) return false;
		if (!q) return true;
		return a.name.toLowerCase().includes(q) || a.number.includes(q);
	});
	const rank = (a: SupervisorLiveAgent) => {
		const kind = agentPresenceKind(a, 'all');
		if (kind === 'available') return 0;
		if (kind === 'away') return 1;
		if (kind === 'on-call') return 2;
		return 3;
	};
	return list.sort(
		(a, b) => rank(a) - rank(b) || a.number.length - b.number.length || a.number.localeCompare(b.number)
	);
}
