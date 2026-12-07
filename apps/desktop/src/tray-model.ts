/**
 * Tray status, badge totals and redial list derived from the states reported
 * by every configured phone system.
 */

import type { DesktopState, RecentNumber } from './bridge.ts';
import type { PhoneSystem } from './systems.ts';

export type TrayStatus = 'ready' | 'connecting' | 'offline' | 'in_call' | 'ringing' | 'unread';

/** Status of one phone system from its reported state. */
export function trayStatus(s: DesktopState | null): TrayStatus {
	if (!s) return 'offline';
	if (s.ringing.length) return 'ringing';
	if (s.in_call) return 'in_call';
	const unread = (s.missed_calls ?? 0) + (s.unread_voicemails ?? 0) + (s.unread_chats ?? 0);
	if (s.registration === 'registered') return unread > 0 ? 'unread' : 'ready';
	if (['fetching_credentials', 'connecting', 'registering', 'reconnecting'].includes(s.registration))
		return 'connecting';
	return 'offline';
}

export const TRAY_STATUS_KEY: Record<TrayStatus, string> = {
	ready: 'desktop.tray_ready',
	connecting: 'desktop.tray_connecting',
	offline: 'desktop.tray_offline',
	in_call: 'desktop.tray_in_call',
	ringing: 'desktop.tray_ringing',
	unread: 'desktop.tray_unread'
};

/** Total missed calls, unread voicemails and unread chat messages across all systems. */
export function badgeTotal(states: Iterable<DesktopState | null | undefined>): number {
	let total = 0;
	for (const s of states) {
		if (!s) continue;
		total += (s.missed_calls ?? 0) + (s.unread_voicemails ?? 0) + (s.unread_chats ?? 0);
	}
	return Math.max(0, Math.min(9999, total));
}

/** Formats a badge count for macOS dock and tooltips. */
export function formatBadgeLabel(count: number): string {
	if (count <= 0) return '';
	if (count > 99) return '99+';
	return String(count);
}

export interface AggregateTrayState {
	status: TrayStatus;
	/** Name of the system that is ringing or in a call, "" when none */
	callSystemName: string;
	/** Id of the system that is ringing or in a call, "" when none */
	callSystemId: string;
	badgeCount: number;
}

/** Summarises tray state and badge count across all configured phone systems. */
export function aggregateTrayState(
	systems: readonly PhoneSystem[],
	states: ReadonlyMap<string, DesktopState | null>
): AggregateTrayState {
	const badgeCount = badgeTotal(systems.map((s) => states.get(s.id)));

	for (const sys of systems) {
		const s = states.get(sys.id);
		if (s && s.ringing.length > 0) {
			return { status: 'ringing', callSystemName: sys.name, callSystemId: sys.id, badgeCount };
		}
	}
	for (const sys of systems) {
		const s = states.get(sys.id);
		if (s?.in_call) {
			return { status: 'in_call', callSystemName: sys.name, callSystemId: sys.id, badgeCount };
		}
	}
	let hasReady = false;
	let hasConnecting = false;
	for (const sys of systems) {
		const st = trayStatus(states.get(sys.id) ?? null);
		if (st === 'ready' || st === 'unread') hasReady = true;
		else if (st === 'connecting') hasConnecting = true;
	}
	if (badgeCount > 0 && (hasReady || hasConnecting)) {
		return { status: 'unread', callSystemName: '', callSystemId: '', badgeCount };
	}
	if (hasReady) return { status: 'ready', callSystemName: '', callSystemId: '', badgeCount };
	if (hasConnecting) return { status: 'connecting', callSystemName: '', callSystemId: '', badgeCount };
	return { status: badgeCount > 0 ? 'unread' : 'offline', callSystemName: '', callSystemId: '', badgeCount };
}

/** Merges reported and local recent numbers into up to three unique entries for tray redial. */
export function mergeRecentNumbers(
	reported: readonly RecentNumber[],
	local: readonly RecentNumber[],
	limit = 3
): RecentNumber[] {
	const out: RecentNumber[] = [];
	const seen = new Set<string>();
	for (const item of [...local, ...reported]) {
		if (!item.number || seen.has(item.number)) continue;
		seen.add(item.number);
		out.push({ number: item.number, name: item.name });
		if (out.length >= limit) break;
	}
	return out;
}
