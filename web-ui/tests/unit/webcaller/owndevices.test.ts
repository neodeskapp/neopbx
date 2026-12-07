/**
 * The parts of own devices with the real English strings
 * (docs/own-devices.md): the line about a call on another device with
 * Take it here, the call screen's Move this call, and Your devices.
 */
import { fireEvent, render, screen, waitFor, within } from '@testing-library/svelte';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import type { CallMove, OwnCall, OwnDevice } from '../../../src/lib/api/owndevices.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import { SoftphoneState } from '../../../src/lib/softphone/softphone.svelte.ts';
import CallScreen from '../../../src/lib/webcaller/CallScreen.svelte';
import ElsewhereBanner from '../../../src/lib/webcaller/ElsewhereBanner.svelte';
import { kindKey } from '../../../src/lib/webcaller/owndevices.ts';
import { rig } from '../softphone/fakes.ts';

const api = vi.hoisted(() => ({
	list: vi.fn(),
	rename: vi.fn(),
	remove: vi.fn()
}));
vi.mock('../../../src/lib/api/owndevices.ts', async (orig) => ({
	...(await orig<object>()),
	listMyDevices: api.list,
	renameMyDevice: api.rename,
	removeMyDevice: api.remove
}));
const dialogs = vi.hoisted(() => ({ confirm: vi.fn(), prompt: vi.fn() }));
vi.mock('../../../src/lib/ui/dialogs.svelte.ts', async (orig) => ({
	...(await orig<object>()),
	confirm: dialogs.confirm,
	prompt: dialogs.prompt
}));

const { default: OwnDevices } = await import('../../../src/lib/webcaller/OwnDevices.svelte');

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	api.list.mockReset();
	api.rename.mockReset();
	api.remove.mockReset();
	dialogs.confirm.mockReset();
	dialogs.prompt.mockReset();
});

afterEach(() => {
	vi.useRealTimers();
});

const ownCall: OwnCall = {
	id: 'c1',
	state: 'talking',
	direction: 'internal',
	device_id: '7',
	device_name: 'Desk phone',
	ringing_device_ids: [],
	remote: {
		extension_id: '9',
		extension: '202',
		name: 'Ben Kohl',
		device_id: '3',
		number: '202',
		trunk_id: ''
	},
	on_hold: false,
	emergency: false,
	movable: true,
	move: null,
	started_at: '2026-12-07T09:00:00.000Z',
	answered_at: '2026-12-07T09:00:02.000Z'
};

function move(change: Partial<CallMove>): CallMove {
	return {
		call_id: 'c1',
		extension_id: '1',
		from_device_id: '7',
		to_device_id: '12',
		to_mobile: false,
		take: true,
		state: 'ringing',
		reason: '',
		started_at: '2026-12-07T09:01:00.000Z',
		ended_at: null,
		...change
	};
}

describe('ElsewhereBanner', () => {
	test('says where the call is and takes it here', async () => {
		const ontake = vi.fn(async () => undefined);
		render(ElsewhereBanner, { call: ownCall, name: 'Ben Kohl', canTake: true, ontake });
		expect(screen.getByText('In a call with Ben Kohl on Desk phone.')).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('button', { name: 'Take it here' }));
		expect(ontake).toHaveBeenCalledOnce();
	});

	test('says that it takes the call while this device rings, and why not when it failed', async () => {
		const { rerender } = render(ElsewhereBanner, {
			call: ownCall,
			name: 'Ben Kohl',
			canTake: true,
			move: move({}),
			ontake: async () => undefined
		});
		expect(screen.getByRole('status')).toHaveTextContent('Taking the call…');
		expect(screen.getByRole('button', { name: 'Take it here' })).toBeDisabled();
		await rerender({ move: move({ state: 'failed', reason: 'no_answer' }) });
		expect(screen.getByRole('status')).toHaveTextContent(
			'The call could not be taken. It stays on Desk phone.'
		);
	});

	test("a refused take says the server's sentence", async () => {
		const { ApiError } = await import('../../../src/lib/api/client.ts');
		const ontake = vi.fn(async () => {
			throw new ApiError('This device is not connected, so the call cannot move there.', 409, {
				code: 'device_offline'
			});
		});
		render(ElsewhereBanner, { call: ownCall, name: 'Ben Kohl', canTake: true, ontake });
		await fireEvent.click(screen.getByRole('button', { name: 'Take it here' }));
		await waitFor(() => expect(screen.getByRole('status')).toHaveTextContent('This device is not connected'));
	});

	test('cannot take while this device is not registered', () => {
		render(ElsewhereBanner, {
			call: ownCall,
			name: 'Ben Kohl',
			canTake: false,
			ontake: async () => undefined
		});
		expect(screen.getByRole('button', { name: 'Take it here' })).toBeDisabled();
	});
});

async function phoneInCall() {
	const r = rig();
	const phone = new SoftphoneState(r.deps);
	phone.start();
	await waitFor(() => expect(r.uas.length).toBe(1));
	r.ua().up();
	await waitFor(() => expect(phone.snapshot.registration).toBe('registered'));
	await phone.phone.call('202');
	const s = r.ua().sessions.at(-1)!;
	s.emit('accepted');
	s.emit('confirmed');
	await waitFor(() => expect(phone.snapshot.calls[0]?.state).toBe('active'));
	return phone;
}

const screenProps = {
	nameOf: () => 'Ben Kohl',
	canMerge: false,
	consult: null,
	onadd: () => {},
	ontransfer: () => {},
	onmerge: () => {},
	oncompletetransfer: () => {}
};

describe('Move this call', () => {
	test('offers the other devices and the mobile, and moves the call there', async () => {
		const phone = await phoneInCall();
		const onmove = vi.fn();
		render(CallScreen, {
			phone,
			...screenProps,
			moveTargets: [{ id: '7', name: 'Desk phone' }],
			canMoveToMobile: true,
			onmove
		});
		await fireEvent.click(screen.getByRole('button', { name: 'Move this call' }));
		const menu = await screen.findByRole('menu');
		await fireEvent.click(within(menu).getByRole('menuitem', { name: 'Desk phone' }));
		expect(onmove).toHaveBeenCalledWith(expect.objectContaining({ state: 'active' }), { device_id: '7' });
		await fireEvent.click(screen.getByRole('button', { name: 'Move this call' }));
		await fireEvent.click(
			within(await screen.findByRole('menu')).getByRole('menuitem', { name: 'My mobile' })
		);
		expect(onmove).toHaveBeenLastCalledWith(expect.anything(), { to: 'mobile' });
	});

	test('says how the move goes', async () => {
		const phone = await phoneInCall();
		const props = { phone, ...screenProps, onmove: () => {}, deviceName: () => 'Desk phone' };
		const { rerender } = render(CallScreen, { ...props, move: move({ take: false }) });
		expect(screen.getByRole('status')).toHaveTextContent('Ringing on Desk phone…');
		expect(screen.getByRole('button', { name: 'Move this call' })).toBeDisabled();
		await rerender({ move: move({ take: false, state: 'failed', reason: 'busy' }) });
		expect(screen.getByRole('status')).toHaveTextContent('Desk phone is busy. The call stays here.');
		await rerender({ move: move({ take: false, state: 'failed', reason: 'unavailable', to_mobile: true }) });
		expect(screen.getByRole('status')).toHaveTextContent('My mobile cannot be reached. The call stays here.');
	});

	test('says when no other device is connected, and is not there without the engine', async () => {
		const phone = await phoneInCall();
		const { unmount } = render(CallScreen, { phone, ...screenProps, onmove: () => {} });
		await fireEvent.click(screen.getByRole('button', { name: 'Move this call' }));
		const item = within(await screen.findByRole('menu')).getByRole('menuitem', {
			name: 'None of your other devices is connected.'
		});
		expect(item).toHaveAttribute('aria-disabled', 'true');
		unmount();
		render(CallScreen, { phone, ...screenProps });
		expect(screen.queryByRole('button', { name: 'Move this call' })).toBeNull();
	});
});

function device(change: Partial<OwnDevice>): OwnDevice {
	return {
		id: '1',
		name: 'Desk phone',
		kind: 'desk_phone',
		client_kind: '',
		own: false,
		enabled: true,
		registered: true,
		last_seen_at: null,
		created_at: '2026-12-01T09:00:00.000Z',
		...change
	};
}

function page(items: OwnDevice[]) {
	return { items, total: items.length, limit: 500, offset: 0 };
}

describe('Your devices', () => {
	const devices = [
		device({}),
		device({
			id: '12',
			name: 'Chrome on Windows',
			kind: 'web',
			client_kind: 'web',
			own: true,
			registered: false,
			last_seen_at: new Date().toISOString()
		})
	];

	test("lists every device; only the person's own have actions", async () => {
		api.list.mockResolvedValue(page(devices));
		render(OwnDevices, { thisDevice: '12' });
		const list = await screen.findByRole('list', { name: 'Your devices' });
		const rows = within(list).getAllByRole('listitem');
		expect(rows).toHaveLength(2);
		expect(within(rows[0]!).getByText('Set up by an administrator')).toBeInTheDocument();
		expect(within(rows[0]!).queryByRole('button', { name: /Actions for/ })).toBeNull();
		expect(within(rows[1]!).getByText('This device')).toBeInTheDocument();
		expect(within(rows[1]!).getByText('Browser')).toBeInTheDocument();
		expect(within(rows[1]!).getByText('Not connected')).toBeInTheDocument();
		expect(within(rows[1]!).getByText(/Last used/)).toBeInTheDocument();
		expect(
			within(rows[1]!).getByRole('button', { name: 'Actions for Chrome on Windows' })
		).toBeInTheDocument();
	});

	test('renames a device and says so', async () => {
		api.list.mockResolvedValue(page(devices));
		api.rename.mockResolvedValue({ ...devices[1], name: 'Office PC' });
		dialogs.prompt.mockResolvedValue('Office PC');
		const onchange = vi.fn();
		render(OwnDevices, { thisDevice: '12', onchange });
		await fireEvent.click(await screen.findByRole('button', { name: 'Actions for Chrome on Windows' }));
		await fireEvent.click(within(await screen.findByRole('menu')).getByRole('menuitem', { name: 'Rename…' }));
		await waitFor(() => expect(api.rename).toHaveBeenCalledWith('12', 'Office PC'));
		await waitFor(() => expect(screen.getByText('The device is now called Office PC.')).toBeInTheDocument());
		expect(onchange).toHaveBeenCalled();
	});

	test('removes a device only after the question', async () => {
		api.list.mockResolvedValue(page(devices));
		api.remove.mockResolvedValue(undefined);
		dialogs.confirm.mockResolvedValueOnce(false).mockResolvedValueOnce(true);
		render(OwnDevices, {});
		const open = async () => {
			await fireEvent.click(await screen.findByRole('button', { name: 'Actions for Chrome on Windows' }));
			await fireEvent.click(
				within(await screen.findByRole('menu')).getByRole('menuitem', { name: 'Remove…' })
			);
		};
		await open();
		await waitFor(() => expect(dialogs.confirm).toHaveBeenCalledTimes(1));
		expect(api.remove).not.toHaveBeenCalled();
		await open();
		await waitFor(() => expect(api.remove).toHaveBeenCalledWith('12'));
		await waitFor(() => expect(screen.getByText('Chrome on Windows was removed.')).toBeInTheDocument());
		expect(dialogs.confirm.mock.calls[0]?.[0]).toMatchObject({
			title: 'Remove Chrome on Windows?',
			danger: true
		});
	});

	test('a refused removal says why', async () => {
		const { ApiError } = await import('../../../src/lib/api/client.ts');
		api.list.mockResolvedValue(page(devices));
		api.remove.mockRejectedValue(
			new ApiError('An administrator manages this device. Ask them to change or remove it.', 409, {
				code: 'device_not_own'
			})
		);
		dialogs.confirm.mockResolvedValue(true);
		render(OwnDevices, {});
		await fireEvent.click(await screen.findByRole('button', { name: 'Actions for Chrome on Windows' }));
		await fireEvent.click(within(await screen.findByRole('menu')).getByRole('menuitem', { name: 'Remove…' }));
		await waitFor(() => expect(screen.getByText(/An administrator manages this device/)).toBeInTheDocument());
	});

	test('loads again once this browser became a device', async () => {
		api.list.mockResolvedValueOnce(page([devices[0]!])).mockResolvedValue(page(devices));
		const { rerender } = render(OwnDevices, { thisDevice: null });
		await waitFor(() => expect(screen.getAllByRole('listitem')).toHaveLength(1));
		await rerender({ thisDevice: '12' });
		await waitFor(() => expect(screen.getAllByRole('listitem')).toHaveLength(2));
		expect(screen.getByText('This device')).toBeInTheDocument();
		expect(api.list).toHaveBeenCalledTimes(2);
	});

	test('loading, empty and error states each say one sentence', async () => {
		let resolve: (v: unknown) => void = () => {};
		api.list.mockReturnValue(new Promise((r) => (resolve = r)));
		const { unmount } = render(OwnDevices, {});
		expect(screen.getByText('Loading your devices…')).toBeInTheDocument();
		resolve(page([]));
		await waitFor(() => expect(screen.getByText('No device is set up for you yet.')).toBeInTheDocument());
		unmount();
		api.list.mockRejectedValueOnce(new Error('down')).mockResolvedValueOnce(page(devices));
		render(OwnDevices, {});
		await waitFor(() => expect(screen.getByText('Your devices could not be loaded.')).toBeInTheDocument());
		await fireEvent.click(screen.getByRole('button', { name: 'Retry' }));
		await waitFor(() => expect(screen.getAllByRole('listitem')).toHaveLength(2));
	});
});

test('kindKey names a device by what made it, else by what it is', () => {
	expect(kindKey({ kind: 'web', client_kind: 'desktop' })).toBe('own_devices.kind_desktop');
	expect(kindKey({ kind: 'app', client_kind: 'mobile' })).toBe('own_devices.kind_app');
	expect(kindKey({ kind: 'web', client_kind: 'web' })).toBe('own_devices.kind_web');
	expect(kindKey({ kind: 'desk_phone', client_kind: '' })).toBe('own_devices.kind_desk_phone');
	expect(kindKey({ kind: 'adapter', client_kind: '' })).toBe('own_devices.kind_other');
});
