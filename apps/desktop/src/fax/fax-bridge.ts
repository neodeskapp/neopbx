/**
 * The main process's side of the bridge's printout calls (preload.ts:
 * onFaxPrintouts, takeFaxPrintout, faxPrintoutDone). Every call first asks
 * which phone system's page made it (main.ts, validatedBridgeHost: the main
 * frame of that system's window, on that system's own origin, checked at
 * the moment of the call). A frame, another origin or another window gets
 * nothing and changes nothing, and the page never names the system.
 */

import type { IpcMainEvent, IpcMainInvokeEvent } from 'electron';
import { CHANNEL } from '../bridge.ts';
import type { PrintoutForPage, PrintoutsEvent } from './fax-handoff.ts';

export interface FaxBridgeIpc {
	handle(channel: string, fn: (e: IpcMainInvokeEvent) => unknown): void;
	on(channel: string, fn: (e: IpcMainEvent, ids: unknown, result: unknown) => void): void;
}

export interface FaxBridgeTarget {
	handoff: {
		listen(systemId: string): Promise<PrintoutsEvent>;
		unlisten(systemId: string): void;
		take(systemId: string): Promise<PrintoutForPage | null>;
	};
	pageDone(systemId: string, ids: unknown, result: unknown): Promise<boolean>;
}

/**
 * @param systemOf the phone system whose page sent the call, null for
 *   anything else
 */
export function registerFaxBridge(
	ipc: FaxBridgeIpc,
	systemOf: (e: IpcMainInvokeEvent | IpcMainEvent) => string | null,
	target: () => FaxBridgeTarget | null
): void {
	ipc.handle(CHANNEL.faxPrintoutListen, async (e) => {
		const id = systemOf(e);
		const t = target();
		if (!id || !t) return null;
		// A page that navigates listens again when it is back
		e.sender.once('did-navigate', () => target()?.handoff.unlisten(id));
		return t.handoff.listen(id).catch(() => null);
	});
	ipc.handle(CHANNEL.faxPrintoutTake, async (e) => {
		const id = systemOf(e);
		const t = target();
		if (!id || !t) return null;
		return t.handoff.take(id).catch(() => null);
	});
	ipc.on(CHANNEL.faxPrintoutDone, (e, ids, result) => {
		const id = systemOf(e);
		const t = target();
		if (id && t) void t.pageDone(id, ids, result);
	});
}
