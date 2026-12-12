import { describe, expect, it } from 'vitest';
import { readFaxPrintoutsEvent } from '../../src/bridge.ts';
import {
	BACKLOG_MS,
	BACKLOG_NEXT_MS,
	PrintoutHandoff,
	readPrintoutDone,
	type PrintoutsEvent
} from '../../src/fax/fax-handoff.ts';
import type { PrintoutView } from '../../src/fax/fax-printer-link.ts';

function printout(id: string, pages = 2, at = '2026-12-14T09:00:00.000Z'): PrintoutView {
	return { id, name: `Invoice ${id}`, pages, bytes: 1000, received_at: at };
}

function setup(active = 'sys-a') {
	let list: PrintoutView[] = [];
	const clock = { now: 1_000_000 };
	const dropped: string[] = [];
	const shown: string[] = [];
	const events: { systemId: string; e: PrintoutsEvent }[] = [];
	const sent: { systemId: string; faxId: string; pages: number }[] = [];
	const h = new PrintoutHandoff({
		printouts: async () => list,
		tiff: async (id) => Buffer.from(`II*\0${id}`),
		drop: async (id) => {
			dropped.push(id);
			list = list.filter((p) => p.id !== id);
		},
		activeSystem: () => active,
		bringUp: (id) => shown.push(id),
		toPage: (systemId, e) => events.push({ systemId, e }),
		sent: (systemId, faxId, n) => sent.push({ systemId, faxId, pages: n }),
		now: () => clock.now
	});
	const print = async (p: PrintoutView) => {
		list = [...list, p];
		await h.changed(list);
	};
	return {
		h,
		print,
		clock,
		list: () => list,
		dropped,
		shown,
		events,
		sent,
		opened: () => events.filter((x) => x.e.open).map((x) => x.e.open!.id)
	};
}

describe("a printout for the web caller's fax sender", () => {
	it('made while the page listens: the sender opens with its pages, the window comes up from the tray', async () => {
		const t = setup();
		expect(await t.h.listen('sys-a')).toEqual({ open: null, waiting: 0, since: '' });
		await t.print(printout('p1', 3));
		expect(t.shown).toEqual(['sys-a']);
		const e = t.events.at(-1)!.e;
		expect(e.open).toMatchObject({ id: 'p1', name: 'Invoice p1', pages: 3 });
		expect(Buffer.from(e.open!.file).toString()).toBe('II*\0p1');
		expect(e.waiting).toBe(0);
	});

	it('made while no page listens: it waits, is offered with how many and since when, and never opens by itself (P93)', async () => {
		const t = setup();
		await t.print(printout('p1', 1, '2026-12-14T08:15:00.000Z'));
		await t.print(printout('p2', 1, '2026-12-14T08:40:00.000Z'));
		expect(t.events).toEqual([]);
		expect(t.shown).toEqual([]);
		// The person signs in: the page hears what waits, and nothing opens
		expect(await t.h.listen('sys-a')).toEqual({ open: null, waiting: 2, since: '2026-12-14T08:15:00.000Z' });
		expect(t.shown).toEqual([]);
		// Only when asked: the oldest first
		expect((await t.h.take('sys-a'))?.id).toBe('p1');
		expect(t.dropped).toEqual([]);
	});

	it('printed while the app was closed: the print system hands them over once the program runs, and they are offered, not opened', async () => {
		const t = setup();
		t.h.programStarted();
		await t.h.listen('sys-a');
		// CUPS retries the first job a while after the start; the next follows it
		t.clock.now += BACKLOG_MS - 5_000;
		await t.print(printout('p1', 1, '2026-12-14T08:15:00.000Z'));
		t.clock.now += BACKLOG_NEXT_MS - 1_000;
		await t.print(printout('p2', 1, '2026-12-14T08:15:20.000Z'));
		expect(t.opened()).toEqual([]);
		expect(t.shown).toEqual([]);
		expect(t.events.at(-1)!.e).toEqual({ open: null, waiting: 2, since: '2026-12-14T08:15:00.000Z' });
		// Printed now, once the print system is through: it opens
		t.clock.now += BACKLOG_NEXT_MS + 1;
		await t.print(printout('p3'));
		expect(t.opened()).toEqual(['p3']);
		expect(t.shown).toEqual(['sys-a']);
	});

	it('a second printout while the sender holds one waits, and joins the same fax when asked', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		await t.print(printout('p1'));
		await t.print(printout('p2', 4));
		expect(t.opened()).toEqual(['p1']);
		expect(t.events.at(-1)!.e).toMatchObject({ open: null, waiting: 1 });
		expect(await t.h.take('sys-a')).toMatchObject({ id: 'p2', pages: 4 });
		expect(await t.h.take('sys-a')).toBeNull();
		expect(await t.h.take('sys-b')).toBeNull();
	});

	it('sent: the printouts go, the fax is followed with all its pages, and one printed meanwhile comes next', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		await t.print(printout('p1', 2));
		await t.print(printout('p2', 4));
		await t.h.take('sys-a');
		await t.print(printout('p3', 1));
		expect(await t.h.done('sys-a', ['p1', 'p2'], true, '41')).toBe(true);
		expect(t.dropped).toEqual(['p1', 'p2']);
		expect(t.sent).toEqual([{ systemId: 'sys-a', faxId: '41', pages: 6 }]);
		expect(t.opened()).toEqual(['p1', 'p3']);
	});

	it('closed: the printouts go unsent, and waiting ones from before stay offered', async () => {
		const t = setup();
		await t.print(printout('old', 1, '2026-12-14T07:00:00.000Z'));
		await t.h.listen('sys-a');
		await t.print(printout('p1'));
		expect(t.opened()).toEqual(['p1']);
		expect(await t.h.done('sys-a', ['p1'], false, '')).toBe(true);
		expect(t.dropped).toEqual(['p1']);
		expect(t.sent).toEqual([]);
		expect(t.opened()).toEqual(['p1']);
		expect(t.events.at(-1)!.e).toEqual({ open: null, waiting: 1, since: '2026-12-14T07:00:00.000Z' });
	});

	it('another system, or printouts it does not hold, change nothing', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		await t.print(printout('p1'));
		await t.print(printout('p2'));
		expect(await t.h.done('sys-b', ['p1'], true, '41')).toBe(false);
		expect(await t.h.done('sys-a', ['p2'], true, '41')).toBe(false);
		expect(t.dropped).toEqual([]);
	});

	it('a page that loads again gets the printout its sender held', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		await t.print(printout('p1'));
		t.h.unlisten('sys-a');
		expect((await t.h.listen('sys-a')).open?.id).toBe('p1');
	});

	it('a system in the background takes nothing, though its page listens', async () => {
		const t = setup('sys-a');
		await t.h.listen('sys-a');
		await t.h.listen('sys-b');
		await t.print(printout('old'));
		t.h.unlisten('sys-a');
		await t.h.done('sys-a', ['old'], false, '');
		await t.print(printout('p1'));
		expect(await t.h.take('sys-b')).toBeNull();
		expect(t.events.filter((x) => x.systemId === 'sys-b')).toEqual([]);
		// The system on screen still can
		await t.h.listen('sys-a');
		expect((await t.h.take('sys-a'))?.id).toBe('p1');
	});

	it('a page that loads again gets the first printout it held; one joined to it is not let go unseen', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		await t.print(printout('p1', 2));
		await t.print(printout('p2', 3));
		await t.h.take('sys-a');
		// The page loads again: its sender gets p1's pages, not p2's
		t.h.unlisten('sys-a');
		expect((await t.h.listen('sys-a')).open?.id).toBe('p1');
		expect(await t.h.done('sys-a', ['p1'], true, '41')).toBe(true);
		expect(t.dropped).toEqual(['p1']);
		expect(t.sent).toEqual([{ systemId: 'sys-a', faxId: '41', pages: 2 }]);
		expect(t.events.at(-1)!.e).toMatchObject({ open: null, waiting: 1 });
		expect((await t.h.take('sys-a'))?.id).toBe('p2');
	});

	it('a page that does not listen gets nothing, also when asked', async () => {
		const t = setup();
		await t.print(printout('p1'));
		expect(await t.h.take('sys-a')).toBeNull();
		expect(t.events).toEqual([]);
	});
});

describe("the bridge's values", () => {
	it('faxPrintoutDone takes printout ids and a result, nothing else', () => {
		expect(readPrintoutDone(['p1', 'p2'], { sent: true, faxId: '41' })).toEqual({
			ids: ['p1', 'p2'],
			sent: true,
			faxId: '41'
		});
		expect(readPrintoutDone(['p1'], { sent: false })).toEqual({ ids: ['p1'], sent: false, faxId: '' });
		expect(readPrintoutDone([], { sent: true })).toBeNull();
		expect(readPrintoutDone(['../x'], { sent: true })).toBeNull();
		expect(readPrintoutDone(['p1'], { sent: 'yes' })).toBeNull();
		expect(readPrintoutDone('p1', { sent: true })).toBeNull();
		expect(readPrintoutDone(['p1'], { sent: true, faxId: '4a' })?.faxId).toBe('');
	});

	it('what reaches the page is checked first', () => {
		const file = new Uint8Array([73, 73, 42, 0]);
		const open = { id: 'p1', name: 'Invoice', pages: 2, file };
		expect(readFaxPrintoutsEvent({ open, waiting: 0, since: '' })).toMatchObject({ open: { id: 'p1' } });
		expect(
			readFaxPrintoutsEvent({ open: null, waiting: 2, since: '2026-12-14T08:15:00.000Z' })
		).toMatchObject({ waiting: 2 });
		expect(readFaxPrintoutsEvent({ open: { ...open, pages: 0 }, waiting: 0, since: '' })).toBeNull();
		expect(
			readFaxPrintoutsEvent({ open: { ...open, file: 'C:/Users/x.tif' }, waiting: 0, since: '' })
		).toBeNull();
		expect(readFaxPrintoutsEvent({ open: { ...open, id: 'p 1' }, waiting: 0, since: '' })).toBeNull();
		expect(
			readFaxPrintoutsEvent({ open: { ...open, file: new Uint8Array() }, waiting: 0, since: '' })
		).toBeNull();
		expect(readFaxPrintoutsEvent({ open: null, waiting: -1, since: '' })).toBeNull();
		expect(readFaxPrintoutsEvent({ open: null, waiting: 0, since: 'yesterday' })).toBeNull();
	});
});
