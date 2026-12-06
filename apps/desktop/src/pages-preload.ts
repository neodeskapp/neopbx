/**
 * The bridge of the app's own pages (the first start, the settings and
 * the incoming call window), which come from the app itself through its
 * scheme. The main process answers only these pages.
 */

import { contextBridge, ipcRenderer } from 'electron';
import { CHANNEL, readCallAction, readState } from './bridge.ts';

if (location.protocol === 'neopbx-app:') {
	contextBridge.exposeInMainWorld('neopbxApp', {
		/** The texts of the system's language, its code and direction */
		texts: (): Promise<unknown> => ipcRenderer.invoke('neopbx:texts'),
		/** Checks an address: { ok, origin, version } or { ok: false, error } */
		check: (address: unknown): Promise<unknown> =>
			ipcRenderer.invoke('neopbx:check', String(address).slice(0, 2048)),
		/** Uses the checked server and opens it */
		connect: (origin: unknown): Promise<unknown> =>
			ipcRenderer.invoke('neopbx:connect', String(origin).slice(0, 2048)),
		/** The settings and what the app is */
		settings: (): Promise<unknown> => ipcRenderer.invoke('neopbx:settings'),
		/** Saves some settings; answers { ok } or { ok: false, error } */
		saveSettings: (v: unknown): Promise<unknown> => ipcRenderer.invoke('neopbx:save-settings', v),
		/** The incoming call window: the calls that ring */
		onRinging(listener: unknown): void {
			if (typeof listener !== 'function') return;
			ipcRenderer.on(CHANNEL.incomingShow, (_e, v: unknown) => {
				const s = readState({ registration: 'registered', in_call: false, ringing: v });
				if (s) (listener as (r: unknown) => void)(s.ringing);
			});
		},
		/** Answer or Decline in the incoming call window */
		callAction(v: unknown): void {
			const a = readCallAction(v);
			if (a) ipcRenderer.send(CHANNEL.incomingAction, a);
		}
	});
}
