/** What the tray says about the phone, from the state the web caller reports. */

import type { DesktopState } from './bridge.ts';

export type TrayStatus = 'ready' | 'connecting' | 'offline' | 'in_call' | 'ringing';

export function trayStatus(s: DesktopState | null): TrayStatus {
	if (!s) return 'offline';
	if (s.ringing.length) return 'ringing';
	if (s.in_call) return 'in_call';
	if (s.registration === 'registered') return 'ready';
	if (['fetching_credentials', 'connecting', 'registering', 'reconnecting'].includes(s.registration))
		return 'connecting';
	return 'offline';
}

export const TRAY_STATUS_KEY: Record<TrayStatus, string> = {
	ready: 'desktop.tray_ready',
	connecting: 'desktop.tray_connecting',
	offline: 'desktop.tray_offline',
	in_call: 'desktop.tray_in_call',
	ringing: 'desktop.tray_ringing'
};
