/**
 * Your account › Profile and the email address (#962): a new address is
 * sent after a step-up and waits for the mailed link; a waiting change can
 * be sent again or cancelled; an unconfirmed address offers a link. Real
 * English strings, a stubbed fetch.
 */
import { fireEvent, render, screen, waitFor } from '@testing-library/svelte';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import type { Me } from '../../../src/lib/api/me.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import Profile from '../../../src/lib/account/Profile.svelte';
import { stepUpRequest } from '../../../src/lib/people/step-up.svelte.ts';
import meFixture from '../../fixtures/accounts/me.json';

type Strings = Parameters<typeof setStrings>[2];

const json = (body: unknown, status = 200) =>
	new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

const me = (over: Partial<Me> = {}): Me => ({ ...(meFixture.data as Me), ...over });

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
});

afterEach(() => {
	vi.unstubAllGlobals();
	stepUpRequest.finish(false);
});

describe('the email address on Your account', () => {
	test('a new address asks for the password first and then waits for its link', async () => {
		const calls: string[] = [];
		let stepped = false;
		vi.stubGlobal(
			'fetch',
			vi.fn(async (url: string, init?: RequestInit) => {
				calls.push(`${init?.method ?? 'GET'} ${url}`);
				if (url === '/api/me' && init?.method === 'PATCH') {
					if (!stepped)
						return json(
							{ success: false, error: 'Confirm your password first.', code: 'step_up_required' },
							403
						);
					return json({ success: true, data: me({ email_pending: 'erika.new@fernhill-it.example' }) });
				}
				return json({ success: false, error: 'unexpected', code: 'x' }, 500);
			})
		);
		const changed = vi.fn();
		render(Profile, { me: me(), onchange: changed });
		const field = screen.getByLabelText('Email');
		await fireEvent.input(field, { target: { value: 'erika.new@fernhill-it.example' } });
		await fireEvent.submit(field.closest('form')!);
		await waitFor(() => expect(stepUpRequest.open).toBe(true));
		stepped = true;
		stepUpRequest.finish(true);
		await waitFor(() => expect(changed).toHaveBeenCalled());
		expect(calls.filter((c) => c === 'PATCH /api/me')).toHaveLength(2);
		expect(changed).toHaveBeenCalledWith(
			expect.objectContaining({
				email: 'erika@fernhill-it.example',
				email_pending: 'erika.new@fernhill-it.example'
			})
		);
	});

	test('names only, with the address as it is, need no step-up', async () => {
		const fetchMock = vi.fn(async () => json({ success: true, data: me({ first_name: 'Eri' }) }));
		vi.stubGlobal('fetch', fetchMock);
		const changed = vi.fn();
		render(Profile, { me: me(), onchange: changed });
		const field = screen.getByLabelText('First name');
		await fireEvent.input(field, { target: { value: 'Eri' } });
		await fireEvent.submit(field.closest('form')!);
		await waitFor(() => expect(changed).toHaveBeenCalled());
		expect(stepUpRequest.open).toBe(false);
		expect(fetchMock).toHaveBeenCalledTimes(1);
	});

	test('a waiting change is named, and can be sent again or cancelled', async () => {
		const calls: string[] = [];
		vi.stubGlobal(
			'fetch',
			vi.fn(async (url: string, init?: RequestInit) => {
				calls.push(`${init?.method ?? 'GET'} ${url}`);
				return json({ success: true, data: me() });
			})
		);
		render(Profile, { me: me({ email_pending: 'erika.new@fernhill-it.example' }), onchange: () => {} });
		expect(
			screen.getByText(
				'erika.new@fernhill-it.example becomes your address when you open the link mailed to it.'
			)
		).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('button', { name: 'Send again' }));
		await fireEvent.click(screen.getByRole('button', { name: 'Cancel change' }));
		await waitFor(() =>
			expect(calls).toEqual(['POST /api/me/email-confirmation', 'DELETE /api/me/email-confirmation'])
		);
	});

	test('an unconfirmed address is marked and offers a confirmation link; a confirmed one is not', async () => {
		vi.stubGlobal(
			'fetch',
			vi.fn(async () => json({ success: true, data: me({ email_pending: 'erika@fernhill-it.example' }) }))
		);
		const { unmount } = render(Profile, { me: me({ email_confirmed: false }), onchange: () => {} });
		expect(screen.getByText('This address is not confirmed yet.')).toBeInTheDocument();
		expect(screen.getByRole('button', { name: 'Send a confirmation link' })).toBeInTheDocument();
		unmount();
		render(Profile, { me: me({ email_confirmed: true }), onchange: () => {} });
		expect(screen.queryByText('This address is not confirmed yet.')).toBeNull();
	});
});
