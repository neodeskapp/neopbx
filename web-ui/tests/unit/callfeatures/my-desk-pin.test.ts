/**
 * My status › PIN for shared phones, with the real English strings and the
 * hot desking API stubbed.
 */
import { fireEvent, render, screen } from '@testing-library/svelte';
import { beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import type { HotDeskUser } from '../../../src/lib/api/hotdesk.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';

const getDeskUser = vi.fn<(id: string) => Promise<HotDeskUser>>();
const updateDeskUser = vi.fn<(id: string, body: { pin?: string }) => Promise<HotDeskUser>>();
vi.mock('../../../src/lib/api/hotdesk.ts', () => ({
	getDeskUser: (id: string) => getDeskUser(id),
	updateDeskUser: (id: string, body: { pin?: string }) => updateDeskUser(id, body)
}));

const { default: MyDeskPin } = await import('../../../src/lib/callfeatures/MyDeskPin.svelte');

type Strings = Parameters<typeof setStrings>[2];

const user = (over: Partial<HotDeskUser> = {}): HotDeskUser => ({
	extension_id: '4',
	allowed: true,
	has_pin: false,
	locked_until: null,
	...over
});

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	getDeskUser.mockReset();
	updateDeskUser.mockReset();
});

describe('MyDeskPin', () => {
	test('an extension that may not log in reads one sentence and gets no field', async () => {
		getDeskUser.mockResolvedValue(user({ allowed: false }));
		render(MyDeskPin, { extensionId: '4' });
		expect(await screen.findByText(/may not log in at shared phones/)).toBeInTheDocument();
		expect(screen.queryByLabelText('PIN')).toBeNull();
		expect(getDeskUser).toHaveBeenCalledWith('4');
	});

	test('a simple PIN is refused before it is sent, a good one is saved and said', async () => {
		getDeskUser.mockResolvedValue(user());
		updateDeskUser.mockResolvedValue(user({ has_pin: true }));
		render(MyDeskPin, { extensionId: '4' });
		const field = await screen.findByLabelText('PIN');
		expect(screen.getByText(/You have no PIN yet/)).toBeInTheDocument();
		await fireEvent.input(field, { target: { value: '1234' } });
		await fireEvent.click(screen.getByRole('button', { name: 'Save PIN' }));
		expect(await screen.findByText(/This PIN is too simple/)).toBeInTheDocument();
		expect(updateDeskUser).not.toHaveBeenCalled();
		await fireEvent.input(field, { target: { value: '8264' } });
		await fireEvent.click(screen.getByRole('button', { name: 'Save PIN' }));
		expect(await screen.findByText('Your PIN was saved.')).toBeInTheDocument();
		expect(updateDeskUser).toHaveBeenCalledWith('4', { pin: '8264' });
		// The field is empty again and now asks for a new PIN
		expect(screen.getByLabelText('New PIN')).toHaveValue('');
	});

	test('a locked extension is told until when', async () => {
		getDeskUser.mockResolvedValue(user({ has_pin: true, locked_until: '2026-12-07T09:15:00.000Z' }));
		render(MyDeskPin, { extensionId: '4' });
		expect(await screen.findByText(/logging in is locked until/)).toBeInTheDocument();
	});

	test('a failed load says so and offers to try again', async () => {
		getDeskUser.mockRejectedValue(new Error(''));
		render(MyDeskPin, { extensionId: '4' });
		expect(await screen.findByText('Your hot desking could not be loaded.')).toBeInTheDocument();
	});
});
