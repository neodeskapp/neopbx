/**
 * The bridge of the app's own windows (setup, settings, incoming call, link
 * confirmation, HID chooser and screen picker), served from neopbx-app://pages/.
 * The main process answers these channels only from tracked app-page windows.
 */

import { contextBridge, ipcRenderer } from 'electron';
import { CHANNEL, readIncomingAction, readSystemId } from './bridge.ts';

if (window === window.top && location.protocol === 'neopbx-app:' && location.host === 'pages') {
	contextBridge.exposeInMainWorld('neopbxApp', {
		texts: (): Promise<unknown> => ipcRenderer.invoke('neopbx:texts'),
		check: (address: unknown): Promise<unknown> =>
			ipcRenderer.invoke('neopbx:check', String(address).slice(0, 2048)),
		connect: (origin: unknown, name?: unknown): Promise<unknown> =>
			ipcRenderer.invoke(
				'neopbx:connect',
				String(origin).slice(0, 2048),
				typeof name === 'string' ? name.slice(0, 120) : ''
			),
		settings: (): Promise<unknown> => ipcRenderer.invoke('neopbx:settings'),
		saveSettings: (v: unknown): Promise<unknown> => ipcRenderer.invoke('neopbx:save-settings', v),
		switchSystem: (id: unknown): Promise<unknown> => {
			const sid = readSystemId(id);
			return sid ? ipcRenderer.invoke('neopbx:system-switch', sid) : Promise.resolve({ ok: false });
		},
		renameSystem: (id: unknown, name: unknown): Promise<unknown> => {
			const sid = readSystemId(id);
			return sid
				? ipcRenderer.invoke('neopbx:system-rename', sid, String(name ?? '').slice(0, 120))
				: Promise.resolve({ ok: false, error: 'not_found' });
		},
		moveSystem: (id: unknown, delta: unknown): Promise<unknown> => {
			const sid = readSystemId(id);
			return sid && (delta === -1 || delta === 1)
				? ipcRenderer.invoke('neopbx:system-move', sid, delta)
				: Promise.resolve({ ok: false });
		},
		removeSystem: (id: unknown): Promise<unknown> => {
			const sid = readSystemId(id);
			return sid ? ipcRenderer.invoke('neopbx:system-remove', sid) : Promise.resolve({ ok: false });
		},
		saveDiagnostics: (): Promise<unknown> => ipcRenderer.invoke('neopbx:save-diagnostics'),
		faxPrinterSetup: (): Promise<unknown> => ipcRenderer.invoke('neopbx:fax-printer-setup'),
		onRinging(listener: unknown): void {
			if (typeof listener !== 'function') return;
			ipcRenderer.on(CHANNEL.incomingShow, (_e, v: unknown) => {
				if (Array.isArray(v)) (listener as (r: unknown) => void)(v);
			});
		},
		callAction(v: unknown): void {
			const a = readIncomingAction(v);
			if (a) ipcRenderer.send(CHANNEL.incomingAction, a);
		},
		onLinkPrompt(listener: unknown): void {
			if (typeof listener !== 'function') return;
			ipcRenderer.on(CHANNEL.linkShow, (_e, v: unknown) => {
				if (v && typeof v === 'object') (listener as (p: unknown) => void)(v);
			});
		},
		linkDecision(d: unknown): void {
			if (!d || typeof d !== 'object') return;
			ipcRenderer.send(CHANNEL.linkAction, d);
		},
		onHidDevices(listener: unknown): void {
			if (typeof listener !== 'function') return;
			ipcRenderer.on(CHANNEL.hidDevices, (_e, v: unknown) => {
				if (v && typeof v === 'object') (listener as (p: unknown) => void)(v);
			});
		},
		pickHidDevice(deviceId: unknown): void {
			ipcRenderer.send(CHANNEL.hidPick, typeof deviceId === 'string' ? deviceId.slice(0, 256) : null);
		},
		onScreenSources(listener: unknown): void {
			if (typeof listener !== 'function') return;
			ipcRenderer.on(CHANNEL.screenSources, (_e, v: unknown) => {
				if (v && typeof v === 'object') (listener as (p: unknown) => void)(v);
			});
		},
		pickScreenSource(choice: unknown): void {
			ipcRenderer.send(CHANNEL.screenPick, choice && typeof choice === 'object' ? choice : null);
		}
	});
}

// The fax window's bridge: the main process answers it only from the fax window
if (window === window.top && location.protocol === 'neopbx-app:' && location.host === 'pages' && location.pathname === '/fax.html') {
	const str = (v: unknown, max: number) => (typeof v === 'string' ? v.slice(0, max) : '');
	contextBridge.exposeInMainWorld('neopbxFax', {
		texts: (): Promise<unknown> => ipcRenderer.invoke('neopbx:texts'),
		onShow(listener: unknown): void {
			if (typeof listener !== 'function') return;
			ipcRenderer.on('neopbx:fax-show', (_e, v: unknown) => {
				if (v && typeof v === 'object') (listener as (p: unknown) => void)(v);
			});
		},
		send: (v: unknown): Promise<unknown> => {
			const o = (v && typeof v === 'object' ? v : {}) as Record<string, unknown>;
			return ipcRenderer.invoke('neopbx:fax-send', {
				printoutId: str(o.printoutId, 64),
				systemId: str(o.systemId, 64),
				boxId: str(o.boxId, 20),
				number: str(o.number, 200),
				cover: str(o.cover, 4000)
			});
		},
		cancel: (id: unknown): Promise<unknown> => ipcRenderer.invoke('neopbx:fax-cancel', str(id, 64)),
		join: (systemId: unknown): Promise<unknown> => ipcRenderer.invoke('neopbx:fax-join', str(systemId, 64)),
		signIn: (systemId: unknown): Promise<unknown> => ipcRenderer.invoke('neopbx:fax-sign-in', str(systemId, 64)),
		system: (systemId: unknown): Promise<unknown> => ipcRenderer.invoke('neopbx:fax-system', str(systemId, 64)),
		contacts: (systemId: unknown, q: unknown): Promise<unknown> =>
			ipcRenderer.invoke('neopbx:fax-contacts', str(systemId, 64), str(q, 80))
	});
}
