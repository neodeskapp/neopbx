import { describe, expect, it } from 'vitest';
import { readFaxPrintout } from '../../src/bridge.ts';
import { PrintoutHandoff, readPrintoutDone, type PrintoutForPage } from '../../src/fax/fax-handoff.ts';
import type { PrintoutView } from '../../src/fax/fax-printer-link.ts';

function printout(id: string, pages = 2): PrintoutView {
	return { id, name: `Invoice ${id}`, pages, bytes: 1000, received_at: '2026-12-14T09:00:00.000Z' };
}

function setup(active = 'sys-a') {
	let list: PrintoutView[] = [];
	const dropped: string[] = [];
	const shown: string[] = [];
	const pages: { systemId: string; p: PrintoutForPage }[] = [];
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
		toPage: (systemId, p) => pages.push({ systemId, p }),
		sent: (systemId, faxId, n) => sent.push({ systemId, faxId, pages: n })
	});
	return {
		h,
		set: (l: PrintoutView[]) => (list = l),
		get list() {
			return list;
		},
		dropped,
		shown,
		pages,
		sent
	};
}

describe('a printout for the web caller\'s fax sender', () => {
	it('goes to the page on screen that listens, which comes up from the tray', async () => {
		const t = setup();
		expect(await t.h.listen('sys-a')).toBeNull();
		t.set([printout('p1', 3)]);
		expect(await t.h.changed(t.list)).toBe('page');
		expect(t.shown).toEqual(['sys-a']);
		expect(t.pages).toHaveLength(1);
		expect(t.pages[0]!.p).toMatchObject({ id: 'p1', name: 'Invoice p1', pages: 3, waiting: 0 });
		expect(Buffer.from(t.pages[0]!.p.file).toString()).toBe('II*\0p1');
	});

	it('goes to the app\'s own window when the page does not listen', async () => {
		const t = setup();
		t.set([printout('p1')]);
		expect(await t.h.changed(t.list)).toBe('window');
		expect(t.pages).toHaveLength(0);
	});

	it('a second printout waits, and joins the same fax when the person adds it', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		t.set([printout('p1')]);
		await t.h.changed(t.list);
		t.set([printout('p1'), printout('p2', 4)]);
		expect(await t.h.changed(t.list)).toBe('page');
		expect(t.pages).toHaveLength(1);
		const next = await t.h.take('sys-a');
		expect(next).toMatchObject({ id: 'p2', pages: 4, waiting: 0 });
		expect(await t.h.take('sys-a')).toBeNull();
		expect(await t.h.take('sys-b')).toBeNull();
	});

	it('sent: the printouts go, the fax is followed with all its pages, and the next printout comes', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		t.set([printout('p1', 2), printout('p2', 4), printout('p3', 1)]);
		await t.h.changed(t.list);
		await t.h.take('sys-a');
		expect(await t.h.done('sys-a', ['p1', 'p2'], true, '41')).toBe(true);
		expect(t.dropped).toEqual(['p1', 'p2']);
		expect(t.sent).toEqual([{ systemId: 'sys-a', faxId: '41', pages: 6 }]);
		expect(t.pages.at(-1)!.p.id).toBe('p3');
	});

	it('closed: the printouts go unsent', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		t.set([printout('p1')]);
		await t.h.changed(t.list);
		expect(await t.h.done('sys-a', ['p1'], false, '')).toBe(true);
		expect(t.dropped).toEqual(['p1']);
		expect(t.sent).toEqual([]);
	});

	it('another system or printouts it does not hold change nothing', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		t.set([printout('p1'), printout('p2')]);
		await t.h.changed(t.list);
		expect(await t.h.done('sys-b', ['p1'], true, '41')).toBe(false);
		expect(await t.h.done('sys-a', ['p2'], true, '41')).toBe(false);
		expect(t.dropped).toEqual([]);
	});

	it('a page that loads again gets the printout it held', async () => {
		const t = setup();
		await t.h.listen('sys-a');
		t.set([printout('p1')]);
		await t.h.changed(t.list);
		t.h.unlisten('sys-a');
		const again = await t.h.listen('sys-a');
		expect(again?.id).toBe('p1');
		expect(t.pages).toHaveLength(1);
	});

	it('a printout that came while no page listened goes to the page when it listens', async () => {
		const t = setup();
		t.set([printout('p1')]);
		const p = await t.h.listen('sys-a');
		expect(p?.id).toBe('p1');
		expect(t.shown).toEqual(['sys-a']);
		expect(await setup('sys-b').h.listen('sys-a')).toBeNull();
	});
});

describe('the bridge\'s values', () => {
	it('faxPrintoutDone takes printout ids and a result, nothing else', () => {
		expect(readPrintoutDone(['p1', 'p2'], { sent: true, faxId: '41' })).toEqual({ ids: ['p1', 'p2'], sent: true, faxId: '41' });
		expect(readPrintoutDone(['p1'], { sent: false })).toEqual({ ids: ['p1'], sent: false, faxId: '' });
		expect(readPrintoutDone([], { sent: true })).toBeNull();
		expect(readPrintoutDone(['../x'], { sent: true })).toBeNull();
		expect(readPrintoutDone(['p1'], { sent: 'yes' })).toBeNull();
		expect(readPrintoutDone('p1', { sent: true })).toBeNull();
		expect(readPrintoutDone(['p1'], { sent: true, faxId: '4a' })?.faxId).toBe('');
	});

	it('a printout for the page is checked before the page sees it', () => {
		const file = new Uint8Array([73, 73, 42, 0]);
		expect(readFaxPrintout({ id: 'p1', name: 'Invoice', pages: 2, file, waiting: 0 })).toMatchObject({ id: 'p1', pages: 2 });
		expect(readFaxPrintout({ id: 'p1', name: 'Invoice', pages: 0, file, waiting: 0 })).toBeNull();
		expect(readFaxPrintout({ id: 'p1', name: 'Invoice', pages: 2, file: 'x', waiting: 0 })).toBeNull();
		expect(readFaxPrintout({ id: 'p 1', name: 'Invoice', pages: 2, file, waiting: 0 })).toBeNull();
		expect(readFaxPrintout({ id: 'p1', name: 'Invoice', pages: 2, file: new Uint8Array(), waiting: 0 })).toBeNull();
	});
});
