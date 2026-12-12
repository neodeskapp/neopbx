import { describe, expect, it } from 'vitest';
import { CHANNEL } from '../../src/bridge.ts';
import { registerFaxBridge, type FaxBridgeTarget } from '../../src/fax/fax-bridge.ts';

type Handler = (e: unknown, ...a: unknown[]) => unknown;

/** The three calls as the main process registers them, with a sender that is or is not a system's page */
function setup() {
	const handlers = new Map<string, Handler>();
	const calls: string[] = [];
	const target: FaxBridgeTarget = {
		handoff: {
			listen: async (id) => {
				calls.push(`listen ${id}`);
				return { open: null, waiting: 1, since: '' };
			},
			unlisten: (id) => void calls.push(`unlisten ${id}`),
			take: async (id) => {
				calls.push(`take ${id}`);
				return { id: 'p1', name: 'Invoice', pages: 1, file: new Uint8Array([1]) };
			}
		},
		pageDone: async (id, ids) => {
			calls.push(`done ${id} ${String(ids)}`);
			return true;
		}
	};
	registerFaxBridge(
		{
			handle: (ch, fn) => handlers.set(ch, fn as Handler),
			on: (ch, fn) => handlers.set(ch, fn as Handler)
		},
		// The main process's check: only the page of sys-a's own window, its main frame, on its origin
		(e) => ((e as { page?: string }).page === 'sys-a top frame' ? 'sys-a' : null),
		() => target
	);
	const navigated: (() => void)[] = [];
	const from = (page: string) => ({
		page,
		sender: { once: (_ev: string, fn: () => void) => navigated.push(fn) }
	});
	const call = (ch: string, page: string, ...a: unknown[]) => handlers.get(ch)!(from(page), ...a);
	return { call, calls, navigated };
}

describe("the bridge's printout calls in the main process", () => {
	it('answer only the page of the system, and act for that system only', async () => {
		const t = setup();
		expect(await t.call(CHANNEL.faxPrintoutListen, 'sys-a top frame')).toMatchObject({ waiting: 1 });
		expect(await t.call(CHANNEL.faxPrintoutTake, 'sys-a top frame')).toMatchObject({ id: 'p1' });
		t.call(CHANNEL.faxPrintoutDone, 'sys-a top frame', ['p1'], { sent: false });
		expect(t.calls).toEqual(['listen sys-a', 'take sys-a', 'done sys-a p1']);
		// It navigates: it listens again once it is back
		t.navigated.forEach((fn) => fn());
		expect(t.calls.at(-1)).toBe('unlisten sys-a');
	});

	it('a frame, another origin or another window gets nothing and changes nothing', async () => {
		const t = setup();
		for (const page of ['sys-a subframe', 'https://idp.example.com', 'neopbx-app://pages/setup.html']) {
			expect(await t.call(CHANNEL.faxPrintoutListen, page)).toBeNull();
			expect(await t.call(CHANNEL.faxPrintoutTake, page)).toBeNull();
			t.call(CHANNEL.faxPrintoutDone, page, ['p1'], { sent: true, faxId: '41' });
		}
		expect(t.calls).toEqual([]);
		expect(t.navigated).toEqual([]);
	});
});
