/**
 * The fax store and the events socket: the socket tells a fax's change to
 * its box's readers and to whoever manages the box (fax.edit, fax.view),
 * but the Fax tab lists only the boxes a person reads (mine=true). A fax
 * of a colleague's box is neither loaded nor told there.
 */
import { beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setStrings } from '#lib/i18n/i18n.svelte.ts';

const api = vi.hoisted(() => ({
	listBoxes: vi.fn(),
	listFaxes: vi.fn(),
	getFax: vi.fn(),
	getLimits: vi.fn()
}));

vi.mock('#lib/api/fax.ts', async (original) => ({ ...(await original<object>()), ...api }));

const { FaxStore } = await import('../../../src/lib/fax/store.svelte.ts');

type Strings = Parameters<typeof setStrings>[2];

const box = (id: string) => ({ id, kind: 'shared', extension_id: null, name: `Box ${id}`, unread: 0 });
const page = <T>(items: T[]) => ({ items, total: items.length, limit: 100, offset: 0 });

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	vi.resetAllMocks();
	api.listBoxes.mockResolvedValue(page([box('2')]));
	api.listFaxes.mockResolvedValue(page([]));
	api.getLimits.mockResolvedValue({ pdf: true });
	api.getFax.mockImplementation((id: string) =>
		Promise.resolve({ id, box_id: '9', direction: 'in', pages: 1 })
	);
});

describe('a fax.changed message', () => {
	test('of a box outside the scope is not loaded or told, even when the server would answer it', async () => {
		const arrived = vi.fn();
		const store = new FaxStore({ mine: true, onArrived: arrived });
		await store.load();
		const before = api.listFaxes.mock.calls.length;
		// A colleague's personal box the person reaches only by fax.edit: getFax answers it
		await store.changed({ id: '77', box_id: '9', event: 'received', direction: 'in', status: 'received' });
		expect(arrived).not.toHaveBeenCalled();
		expect(api.getFax).not.toHaveBeenCalled();
		expect(api.listFaxes.mock.calls.length).toBe(before);
		// Its pages going over load nothing at all
		const boxesBefore = api.listBoxes.mock.calls.length;
		await store.changed({ id: '78', box_id: '9', event: 'progress', stage: 'receiving', page: 1 });
		expect(api.listBoxes.mock.calls.length).toBe(boxesBefore);
	});

	test("of the scope's own box is loaded and told", async () => {
		const arrived = vi.fn();
		const store = new FaxStore({ mine: true, onArrived: arrived });
		await store.load();
		api.getFax.mockImplementation((id: string) =>
			Promise.resolve({ id, box_id: '2', direction: 'in', pages: 1 })
		);
		await store.changed({ id: '80', box_id: '2', event: 'received', direction: 'in', status: 'received' });
		expect(arrived).toHaveBeenCalledWith(expect.objectContaining({ id: '80' }));
	});

	test('of a box the person was just given is loaded with the boxes', async () => {
		const arrived = vi.fn();
		const store = new FaxStore({ mine: true, onArrived: arrived });
		await store.load();
		api.listBoxes.mockResolvedValue(page([box('2'), box('5')]));
		api.getFax.mockImplementation((id: string) =>
			Promise.resolve({ id, box_id: '5', direction: 'in', pages: 1 })
		);
		await store.changed({ id: '81', box_id: '5', event: 'received', direction: 'in', status: 'received' });
		expect(arrived).toHaveBeenCalledWith(expect.objectContaining({ id: '81' }));
	});
});
