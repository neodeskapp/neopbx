/**
 * The phone system page: what the status of the link to Asterisk means in
 * words and tones (unit tested, no DOM). The page shows one of three
 * states: Asterisk switched off on this server, not reachable, or
 * connected; then the configuration, a restart that is owed and the last
 * failed apply.
 */

import type { PBXStatus } from '#lib/api/pbx.ts';

export type LinkState = 'off' | 'down' | 'up';

export function linkState(s: PBXStatus): LinkState {
	if (!s.enabled) return 'off';
	return s.link?.connected ? 'up' : 'down';
}

/** The status word and its tone (Status component) */
export function linkStatus(s: PBXStatus): { tone: string; key: string } {
	switch (linkState(s)) {
		case 'off':
			return { tone: 'neutral', key: 'pbx.state_off' };
		case 'down':
			return { tone: 'danger', key: 'pbx.state_down' };
		default:
			return { tone: 'good', key: 'pbx.state_up' };
	}
}

/** Whether the files on disk differ from the applied revision */
export function hasDrift(s: PBXStatus): boolean {
	return (s.config?.drift.length ?? 0) > 0;
}

/** Whether Asterisk needs a restart, and no restart is on its way */
export function restartOwed(s: PBXStatus): boolean {
	return !!s.restart?.needed && !s.restart.scheduled;
}

/** The files of the drift as one line, missing ones marked */
export function driftFiles(s: PBXStatus, missingWord: (file: string) => string): string[] {
	return (s.config?.drift ?? []).map((d) => (d.kind === 'missing' ? missingWord(d.file) : d.file));
}

/** How often the page asks: often while a restart is on its way or the link is down, else calmly */
export function pollEvery(s: PBXStatus | null): number {
	if (!s) return 5_000;
	if (s.restart?.scheduled || linkState(s) === 'down') return 3_000;
	return 10_000;
}
