/**
 * Multiple NeoPBX phone systems in one desktop app. Each system keeps its own
 * origin, display name and isolated Electron session partition so all systems
 * stay signed in and registered at once.
 */

import crypto from 'node:crypto';
import type { TrayStatus } from './tray-model.ts';

export interface PhoneSystem {
	/** Stable identifier, lowercase letters, digits, underscores and hyphens */
	id: string;
	/** User-visible name shown in menus, tray, title and notifications */
	name: string;
	/** Server origin, e.g. https://pbx.example.com */
	origin: string;
	/** Electron session partition name, isolated per system */
	partition: string;
}

/**
 * Safe summary exposed to web caller pages over the preload bridge.
 * Origins and partition names stay in the main process so a page on one
 * system never learns the addresses or storage of another system.
 */
export interface SystemSummary {
	id: string;
	name: string;
	active: boolean;
	status: TrayStatus;
	in_call: boolean;
	ringing_count: number;
	unread_count: number;
}

export interface SystemsSnapshot {
	activeId: string;
	systems: SystemSummary[];
}

export const SYSTEM_ID_RE = /^[a-z0-9_-]{1,32}$/;
export const LEGACY_SYSTEM_ID = 'default';
export const LEGACY_PARTITION = 'persist:neopbx';
export const MAX_SYSTEM_NAME_LEN = 60;

/** Validates and trims a system display name; null when empty, too long or with control characters. */
export function validateSystemName(input: string): string | null {
	const name = input.trim();
	if (!name || [...name].length > MAX_SYSTEM_NAME_LEN) return null;
	if (/[\u0000-\u001f\u007f]/.test(name)) return null;
	return name;
}

/** Default display name derived from a server origin. */
export function defaultSystemName(origin: string): string {
	try {
		return new URL(origin).host;
	} catch {
		return origin;
	}
}

/** Partition name for a system id; the migrated first system keeps the original partition. */
export function partitionForSystem(id: string): string {
	if (id === LEGACY_SYSTEM_ID) return LEGACY_PARTITION;
	return `persist:neopbx-${id}`;
}

/** Generates a unique system id that does not collide with existing systems. */
export function makeSystemId(existing: readonly PhoneSystem[], randomHex?: () => string): string {
	const used = new Set(existing.map((s) => s.id));
	const nextHex = randomHex ?? (() => crypto.randomBytes(6).toString('hex'));
	for (let i = 0; i < 32; i++) {
		const id = `sys_${nextHex().toLowerCase().replace(/[^a-z0-9]/g, '').slice(0, 12)}`;
		if (id.length > 4 && SYSTEM_ID_RE.test(id) && !used.has(id)) return id;
	}
	let n = existing.length + 1;
	while (used.has(`sys_${n}`)) n++;
	return `sys_${n}`;
}

export type AddSystemResult =
	| { ok: true; system: PhoneSystem; systems: PhoneSystem[] }
	| { ok: false; error: 'duplicate' | 'invalid_name' | 'invalid_origin' };

/** Adds a new phone system; rejects duplicate origins and invalid names. */
export function addSystem(
	systems: readonly PhoneSystem[],
	input: { origin: string; name?: string; id?: string; partition?: string },
	randomHex?: () => string
): AddSystemResult {
	let origin: string;
	try {
		const u = new URL(input.origin);
		origin = u.origin;
	} catch {
		return { ok: false, error: 'invalid_origin' };
	}
	if (systems.some((s) => s.origin === origin)) return { ok: false, error: 'duplicate' };
	const rawName = input.name !== undefined && input.name.trim() !== '' ? input.name : defaultSystemName(origin);
	const name = validateSystemName(rawName);
	if (!name) return { ok: false, error: 'invalid_name' };
	const id = input.id && SYSTEM_ID_RE.test(input.id) ? input.id : makeSystemId(systems, randomHex);
	if (systems.some((s) => s.id === id)) return { ok: false, error: 'duplicate' };
	const partition = input.partition || partitionForSystem(id);
	const system: PhoneSystem = { id, name, origin, partition };
	return { ok: true, system, systems: [...systems, system] };
}

/** Renames one phone system in the list. */
export function renameSystem(
	systems: readonly PhoneSystem[],
	id: string,
	newName: string
): { ok: true; systems: PhoneSystem[] } | { ok: false; error: 'not_found' | 'invalid_name' } {
	const name = validateSystemName(newName);
	if (!name) return { ok: false, error: 'invalid_name' };
	const index = systems.findIndex((s) => s.id === id);
	if (index < 0) return { ok: false, error: 'not_found' };
	const next = systems.map((s) => (s.id === id ? { ...s, name } : s));
	return { ok: true, systems: next };
}

/** Moves a system to a target index (clamped to valid range). */
export function reorderSystem(
	systems: readonly PhoneSystem[],
	id: string,
	toIndex: number
): PhoneSystem[] | null {
	const from = systems.findIndex((s) => s.id === id);
	if (from < 0) return null;
	const clamped = Math.max(0, Math.min(systems.length - 1, Math.trunc(toIndex)));
	if (from === clamped) return [...systems];
	const next = [...systems];
	const [item] = next.splice(from, 1);
	next.splice(clamped, 0, item!);
	return next;
}

/** Moves a system one step up (-1) or down (+1). */
export function moveSystem(systems: readonly PhoneSystem[], id: string, delta: -1 | 1): PhoneSystem[] | null {
	const from = systems.findIndex((s) => s.id === id);
	if (from < 0) return null;
	return reorderSystem(systems, id, from + delta);
}

export interface RemoveSystemResult {
	systems: PhoneSystem[];
	activeSystemId: string;
	defaultLinkSystemId: string;
	removed: PhoneSystem | null;
}

/** Removes a system and adjusts activeSystemId and defaultLinkSystemId if needed. */
export function removeSystem(
	systems: readonly PhoneSystem[],
	id: string,
	activeSystemId: string,
	defaultLinkSystemId: string
): RemoveSystemResult {
	const removed = systems.find((s) => s.id === id) ?? null;
	if (!removed) return { systems: [...systems], activeSystemId, defaultLinkSystemId, removed: null };
	const next = systems.filter((s) => s.id !== id);
	const nextActive =
		activeSystemId === id ? (next[0]?.id ?? '') : next.some((s) => s.id === activeSystemId) ? activeSystemId : (next[0]?.id ?? '');
	const nextDefault = defaultLinkSystemId === id ? '' : defaultLinkSystemId;
	return { systems: next, activeSystemId: nextActive, defaultLinkSystemId: nextDefault, removed };
}

/** Resolves the active system, falling back to the first configured system. */
export function activeSystem(systems: readonly PhoneSystem[], activeSystemId: string): PhoneSystem | null {
	return systems.find((s) => s.id === activeSystemId) ?? systems[0] ?? null;
}

export interface SystemRuntimeInfo {
	status: TrayStatus;
	inCall: boolean;
	ringingCount: number;
	unreadCount?: number;
}

/** Builds the sanitized system snapshot sent to web callers through the bridge. */
export function buildSystemsSnapshot(
	systems: readonly PhoneSystem[],
	activeSystemId: string,
	runtime: ReadonlyMap<string, SystemRuntimeInfo>
): SystemsSnapshot {
	const active = activeSystem(systems, activeSystemId);
	const activeId = active?.id ?? '';
	return {
		activeId,
		systems: systems.map((s) => {
			const info = runtime.get(s.id);
			return {
				id: s.id,
				name: s.name,
				active: s.id === activeId,
				status: info?.status ?? 'offline',
				in_call: info?.inCall ?? false,
				ringing_count: info?.ringingCount ?? 0,
				unread_count: info?.unreadCount ?? 0
			};
		})
	};
}

export interface TitleTexts {
	incomingOn: (system: string) => string;
	inCallOn: (system: string) => string;
}

/**
 * Computes the main window title. Names the active system, and when any
 * system has a ringing or live call, states which system that call is on.
 */
export function windowTitle(
	systems: readonly PhoneSystem[],
	activeSystemId: string,
	runtime: ReadonlyMap<string, SystemRuntimeInfo>,
	texts: TitleTexts
): string {
	const active = activeSystem(systems, activeSystemId);
	if (!active) return 'NeoPBX';
	const ringing = systems.find((s) => (runtime.get(s.id)?.ringingCount ?? 0) > 0);
	if (ringing) {
		const callPart = texts.incomingOn(ringing.name);
		return ringing.id === active.id ? `${callPart} - NeoPBX` : `${callPart} - ${active.name} - NeoPBX`;
	}
	const inCall = systems.find((s) => runtime.get(s.id)?.inCall);
	if (inCall) {
		const callPart = texts.inCallOn(inCall.name);
		return inCall.id === active.id ? `${callPart} - NeoPBX` : `${callPart} - ${active.name} - NeoPBX`;
	}
	return `${active.name} - NeoPBX`;
}
