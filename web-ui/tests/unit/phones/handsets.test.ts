/**
 * The handsets of a DECT base on its page: one row per handset the model
 * pairs, handset 1 the base's own extension, and removing a handset's
 * extension sends DELETE for that handset only.
 */
import { fireEvent, render, screen, waitFor } from '@testing-library/svelte';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import type { Phone, PhoneModel } from '../../../src/lib/api/phones.ts';
import { setStrings } from '#lib/i18n/i18n.svelte.ts';
import HandsetList from '../../../src/lib/phones/HandsetList.svelte';
import models from '../../fixtures/phones/models.json';
import phoneFixture from '../../fixtures/phones/phone.json';

vi.mock('#lib/ui/dialogs.svelte.ts', () => ({ confirm: vi.fn(async () => true) }));

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
});
afterEach(() => vi.unstubAllGlobals());

const base: Phone = {
	...(phoneFixture.data as unknown as Phone),
	model: 'grandstream-dp752',
	vendor: 'grandstream',
	handsets: [
		{
			slot: 3,
			device_id: '9',
			device_name: 'Handset 3',
			extension_number: '203',
			extension_name: 'Ben Krause'
		}
	]
};
const dp752: PhoneModel = {
	...(models.data.items[0] as unknown as PhoneModel),
	id: 'grandstream-dp752',
	dect_handsets: 5
};

describe('HandsetList', () => {
	test('one row per handset, handset 1 is the base and only the others can change', () => {
		render(HandsetList, { phone: base, model: dp752, canEdit: true, onchanged: () => {} });
		const rows = screen.getAllByRole('listitem');
		expect(rows).toHaveLength(5);
		expect(rows[0]).toHaveTextContent('Handset 1');
		expect(rows[0]).toHaveTextContent('202');
		expect(rows[0]!.querySelector('button')).toBeNull();
		expect(rows[1]).toHaveTextContent(en.phones.handset_empty);
		expect(rows[1]).toHaveTextContent(en.phones.handset_assign);
		expect(rows[2]).toHaveTextContent('203');
		expect(rows[2]).toHaveTextContent(en.phones.handset_remove);
	});

	test("each row's buttons name their handset to a screen reader", () => {
		render(HandsetList, { phone: base, model: dp752, canEdit: true, onchanged: () => {} });
		const remove = screen.getByRole('button', { name: en.phones.handset_remove });
		const slot = document.getElementById(remove.getAttribute('aria-describedby') ?? '');
		expect(slot?.textContent).toBe(en.phones.handset_line.replace('{slot}', '3'));
		for (const b of screen.getAllByRole('button'))
			expect(b.getAttribute('aria-describedby')).toMatch(/^handset-slot-\d$/);
	});

	test('a handset whose extension moved to another department can be freed (#1118)', async () => {
		const moved: Phone = {
			...base,
			handsets: [{ slot: 4, device_id: '12', device_name: '', extension_number: '', extension_name: '' }]
		};
		const calls: string[] = [];
		vi.stubGlobal(
			'fetch',
			vi.fn(async (url: string, init?: RequestInit) => {
				calls.push(`${init?.method} ${url}`);
				return new Response(
					JSON.stringify({ success: true, data: { ...moved, handsets: [], resync_error: 'asterisk_off' } }),
					{ status: 200, headers: { 'Content-Type': 'application/json' } }
				);
			})
		);
		render(HandsetList, { phone: moved, model: dp752, canEdit: true, onchanged: () => {} });
		const row = screen.getAllByRole('listitem')[3]!;
		expect(row).toHaveTextContent(en.phones.handset_other_department);
		await fireEvent.click(screen.getByRole('button', { name: en.phones.handset_remove }));
		await waitFor(() => expect(calls).toEqual(['DELETE /api/phones/1/handsets/4']));
	});

	test('without device.edit nothing can be changed', () => {
		render(HandsetList, { phone: base, model: dp752, canEdit: false, onchanged: () => {} });
		expect(screen.queryAllByRole('button')).toHaveLength(0);
	});

	test('removing a handset sends DELETE for that handset and hands the new phone on', async () => {
		const calls: string[] = [];
		vi.stubGlobal(
			'fetch',
			vi.fn(async (url: string, init?: RequestInit) => {
				calls.push(`${init?.method} ${url}`);
				return new Response(JSON.stringify({ success: true, data: { ...base, handsets: [] } }), {
					status: 200,
					headers: { 'Content-Type': 'application/json' }
				});
			})
		);
		const changed = vi.fn();
		render(HandsetList, { phone: base, model: dp752, canEdit: true, onchanged: changed });
		await fireEvent.click(screen.getByRole('button', { name: en.phones.handset_remove }));
		await waitFor(() => expect(changed).toHaveBeenCalledOnce());
		expect(calls).toEqual(['DELETE /api/phones/1/handsets/3']);
		expect(changed.mock.calls[0]![0].handsets).toEqual([]);
	});
});
