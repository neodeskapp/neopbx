/**
 * The bridge the web caller sees as window.neopbxDesktop (docs/apps.md).
 * It exists only on the configured server's own pages: the origin is
 * compared with the server the main process names in the arguments, so
 * an identity provider's page during a sign-in gets nothing. Every value
 * is checked here and again in the main process.
 */

import { contextBridge, ipcRenderer } from 'electron';
import {
	CHANNEL,
	deviceNameHint,
	readCallAction,
	readDial,
	readState,
	type CallAction,
	type DialRequest
} from './bridge.ts';

const server =
	process.argv.find((a) => a.startsWith('--neopbx-server='))?.slice('--neopbx-server='.length) ?? '';

const deviceName = deviceNameHint(
	process.argv.find((a) => a.startsWith('--neopbx-device-name='))?.slice('--neopbx-device-name='.length) ?? ''
);

if (server && location.origin === server) {
	const dialListeners = new Set<(r: DialRequest) => void>();
	const actionListeners = new Set<(a: CallAction) => void>();
	// A phone link can arrive before the web caller listens: keep the last few
	const waiting: DialRequest[] = [];

	ipcRenderer.on(CHANNEL.dial, (_e, v: unknown) => {
		const r = readDial(v);
		if (!r) return;
		if (dialListeners.size) for (const l of dialListeners) l(r);
		else if (waiting.push(r) > 3) waiting.shift();
	});
	ipcRenderer.on(CHANNEL.callAction, (_e, v: unknown) => {
		const a = readCallAction(v);
		if (a) for (const l of actionListeners) l(a);
	});

	contextBridge.exposeInMainWorld('neopbxDesktop', {
		version: 1,
		deviceName,
		onDial(listener: unknown): () => void {
			if (typeof listener !== 'function') return () => undefined;
			const l = listener as (r: DialRequest) => void;
			dialListeners.add(l);
			for (const r of waiting.splice(0)) l(r);
			return () => dialListeners.delete(l);
		},
		onCallAction(listener: unknown): () => void {
			if (typeof listener !== 'function') return () => undefined;
			const l = listener as (a: CallAction) => void;
			actionListeners.add(l);
			return () => actionListeners.delete(l);
		},
		reportState(state: unknown): void {
			const s = readState(state);
			if (s) ipcRenderer.send(CHANNEL.state, s);
		}
	});
}
