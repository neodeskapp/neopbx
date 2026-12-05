/**
 * The key sheet and the presence rules of a department, rendered with the
 * real English strings and the recorded server answers.
 */
import { fireEvent, render, screen, waitFor } from '@testing-library/svelte';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { ApiError, setCsrfToken } from '../../../src/lib/api/client.ts';
import type { KeyInput } from '../../../src/lib/api/presence.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import KeySheet from '../../../src/lib/presence/KeySheet.svelte';
import PresenceRules from '../../../src/lib/presence/PresenceRules.svelte';
import { session } from '../../../src/lib/state/session.svelte.ts';
import departments from '../../fixtures/accounts/departments.json';
import department from '../../fixtures/accounts/department.json';
import targets from '../../fixtures/presence/key-targets.json';
import rules from '../../fixtures/presence/presence-rules.json';

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
});

afterEach(() => {
	vi.unstubAllGlobals();
	session.isOwner = false;
	session.permissions = [];
});

const json = (body: unknown, status = 200) =>
	new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

describe('KeySheet', () => {
	const list = targets.data.items;

	test('adds a BLF key on an extension the device may show', async () => {
		const onsave = vi.fn(async (_k: KeyInput) => {});
		const onclose = vi.fn();
		render(KeySheet, { key: null, targets: list, onsave, onclose });
		const target = await screen.findByRole('combobox', { name: /Extension/ });
		await fireEvent.change(target, { target: { value: list[1]!.extension_id } });
		await fireEvent.input(screen.getByRole('textbox', { name: /Label/ }), { target: { value: ' Jonas ' } });
		await fireEvent.click(screen.getByRole('button', { name: 'Add key' }));
		await waitFor(() => expect(onsave).toHaveBeenCalledTimes(1));
		expect(onsave.mock.calls[0]?.[0]).toEqual({
			kind: 'blf',
			label: 'Jonas',
			extension_id: list[1]!.extension_id,
			value: '',
			line: 1
		});
		await waitFor(() => expect(onclose).toHaveBeenCalled());
	});

	test('a speed dial with letters is refused before it is sent', async () => {
		const onsave = vi.fn(async () => {});
		render(KeySheet, { key: null, targets: list, onsave, onclose: () => {} });
		await fireEvent.change(await screen.findByRole('combobox', { name: /Kind/ }), {
			target: { value: 'speed_dial' }
		});
		expect(screen.queryByRole('combobox', { name: /^Extension/ })).toBeNull();
		await fireEvent.input(screen.getByRole('textbox', { name: /Value/ }), { target: { value: 'call me' } });
		await fireEvent.click(screen.getByRole('button', { name: 'Add key' }));
		expect(await screen.findByText(en.api_errors.key_value_invalid)).toBeInTheDocument();
		expect(onsave).not.toHaveBeenCalled();
	});

	test("the server's refusal of a hidden extension stays in the sheet", async () => {
		const onsave = vi.fn(async () => {
			throw new ApiError(en.api_errors.key_target_hidden, 400, { code: 'key_target_hidden' });
		});
		const onclose = vi.fn();
		render(KeySheet, {
			key: { kind: 'blf', label: '', extension_id: list[0]!.extension_id, value: '', line: 1 },
			targets: list,
			onsave,
			onclose
		});
		await fireEvent.click(await screen.findByRole('button', { name: 'Save key' }));
		expect(await screen.findAllByText(en.api_errors.key_target_hidden)).not.toHaveLength(0);
		expect(onclose).not.toHaveBeenCalled();
	});
});

describe('PresenceRules', () => {
	const dep = department.data;

	function stub(saved: unknown[]) {
		vi.stubGlobal(
			'fetch',
			vi.fn(async (url: string, init?: RequestInit) => {
				if (url.includes('/presence') && init?.method === 'PATCH') {
					const body = JSON.parse(String(init.body)) as Record<string, unknown>;
					saved.push(body);
					return json({ success: true, data: { ...rules.data, ...body } });
				}
				if (url.includes('/presence')) return json(rules);
				if (url.includes('/api/departments')) return json(departments);
				return json({ success: false, error: 'unexpected' }, 404);
			})
		);
	}

	test('saves the pickup rule, and the shares only when they changed', async () => {
		session.isOwner = true;
		const saved: unknown[] = [];
		stub(saved);
		render(PresenceRules, { department: dep as never });
		const permission = await screen.findByRole('radio', { name: /Only people with call control/ });
		await fireEvent.click(permission);
		await fireEvent.click(screen.getByRole('button', { name: 'Save presence rules' }));
		await waitFor(() => expect(saved).toHaveLength(1));
		expect(saved[0]).toEqual({ pickup: 'permission' });
		expect(await screen.findByText('Presence rules saved.')).toBeInTheDocument();

		const other = departments.data.items.find(
			(d) => d.id !== dep.id && !rules.data.shared_with.includes(d.id)
		)!;
		await fireEvent.click(screen.getByRole('checkbox', { name: new RegExp(other.name) }));
		await fireEvent.click(screen.getByRole('button', { name: 'Save presence rules' }));
		await waitFor(() => expect(saved).toHaveLength(2));
		expect((saved[1] as { shared_with: string[] }).shared_with).toContain(other.id);
	});

	test('without department.edit the rules are facts and nothing can be saved', async () => {
		session.permissions = ['department.view'];
		stub([]);
		render(PresenceRules, { department: dep as never });
		expect(await screen.findByText('Colleagues of the department')).toBeInTheDocument();
		expect(screen.queryByRole('button', { name: 'Save presence rules' })).toBeNull();
		expect(screen.queryByRole('radio')).toBeNull();
	});

	test('in multi-company mode the shares are off', async () => {
		session.isOwner = true;
		stub([]);
		render(PresenceRules, { department: dep as never, multiCompany: true });
		expect(await screen.findByText(en.presence.shared_companies)).toBeInTheDocument();
		expect(screen.queryByRole('checkbox')).toBeNull();
	});
});
