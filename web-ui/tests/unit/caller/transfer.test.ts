/**
 * Completing a transfer that asked first: through the call engine
 * (POST /api/calls/{id}/transfer with the other call's id) when the server
 * says it can, else through the softphone's REFER with Replaces.
 */
import { beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import type { CallSnapshot } from '../../../src/lib/softphone/types.ts';

const calls = vi.hoisted(() => ({
	liveCalls: vi.fn(),
	transferCall: vi.fn()
}));
const phone = vi.hoisted(() => ({ attendedTransfer: vi.fn() }));
const caller = vi.hoisted(() => ({
	profile: { features: { transfer: true } } as { features: { transfer: boolean } } | null,
	deviceId: 'dev-1' as string | null,
	phone: { phone: phone, snapshot: { calls: [] as unknown[] } },
	nameOf: (_n: string, f: string) => f
}));

vi.mock('#lib/api/calls.ts', () => calls);
vi.mock('#lib/webcaller/caller.svelte.ts', () => ({ caller }));
vi.mock('#lib/webcaller/callmatch.ts', () => ({
	engineCallFor: (c: CallSnapshot) => (c.id === 'sip-a' ? 'eng-a' : c.id === 'sip-b' ? 'eng-b' : null)
}));

const { ui } = await import('../../../src/lib/caller/ui.svelte.ts');

type Strings = Parameters<typeof setStrings>[2];

function sip(id: string, number: string, name: string): CallSnapshot {
	return { id, state: 'active', remote: { number, name } } as unknown as CallSnapshot;
}

describe('a transfer that asked first', () => {
	beforeEach(() => {
		setStrings('en', 'ltr', en as unknown as Strings);
		vi.clearAllMocks();
		calls.liveCalls.mockResolvedValue({ items: [] });
		calls.transferCall.mockResolvedValue(undefined);
		caller.phone.snapshot.calls = [
			sip('sip-a', '+493023125234', 'Lea Brandt'),
			sip('sip-b', '204', 'Mira Novak')
		];
		ui.consult = { original: 'sip-a', consult: 'sip-b' };
	});

	test('is carried out by the engine with the other call when the server offers it', async () => {
		caller.profile = { features: { transfer: true } };
		await ui.completeTransfer();
		expect(calls.transferCall).toHaveBeenCalledWith('eng-a', { call_id: 'eng-b' });
		expect(phone.attendedTransfer).not.toHaveBeenCalled();
		expect(ui.consult).toBeNull();
	});

	test('falls back to the softphone without the engine', async () => {
		caller.profile = { features: { transfer: false } };
		await ui.completeTransfer();
		expect(calls.transferCall).not.toHaveBeenCalled();
		expect(phone.attendedTransfer).toHaveBeenCalledWith('sip-a', 'sip-b');
		expect(ui.consult).toBeNull();
	});

	test('keeps both calls when the engine does not know one of them', async () => {
		caller.profile = { features: { transfer: true } };
		caller.phone.snapshot.calls = [
			sip('sip-a', '+493023125234', 'Lea Brandt'),
			sip('sip-x', '204', 'Mira Novak')
		];
		ui.consult = { original: 'sip-a', consult: 'sip-x' };
		await ui.completeTransfer();
		expect(calls.transferCall).not.toHaveBeenCalled();
		expect(ui.consult).not.toBeNull();
		expect(ui.notice).toBe(en.webcaller.merge_not_found);
	});
});
