/**
 * The parts of the settings and phone system pages that act: the restart
 * of Asterisk (asks first for "now", step-up when the server wants one,
 * says what happened), and the theme sheet (names the pairs that break
 * the contrast rule and keeps the save off while there are any). They run
 * with the real English strings and the recorded answers.
 */
import { fireEvent, render, screen, waitFor, within } from '@testing-library/svelte';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import RestartActions from '../../../src/lib/pbx/RestartActions.svelte';
import StepUpHost from '../../../src/lib/people/StepUpHost.svelte';
import { stepUpRequest } from '../../../src/lib/people/step-up.svelte.ts';
import ThemeSheet from '../../../src/lib/settings/ThemeSheet.svelte';
import DialogHost from '../../../src/lib/ui/DialogHost.svelte';
import { closeDialogs } from '../../../src/lib/ui/dialogs.svelte.ts';
import me from '../../fixtures/accounts/me.json';
import stepUp from '../../fixtures/accounts/step-up.json';
import appearance from '../../fixtures/settings/appearance.json';

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
});

afterEach(() => {
	vi.unstubAllGlobals();
	stepUpRequest.finish(false);
	closeDialogs();
});

const json = (body: unknown, status = 200) =>
	new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

const restarted = (when: string) =>
	json({ success: true, data: { when, requested_at: '2026-12-05T12:40:00.000Z' } }, 202);

describe('RestartActions', () => {
	test('once idle: sent at once, and the line says when it happens', async () => {
		const fetchMock = vi.fn(async () => restarted('idle'));
		vi.stubGlobal('fetch', fetchMock);
		const onrestarted = vi.fn();
		render(RestartActions, { onrestarted });
		await fireEvent.click(screen.getByRole('button', { name: 'Restart when no call is up' }));
		expect(await screen.findByText('Asterisk restarts once no call is up.')).toBeInTheDocument();
		const [url, init] = fetchMock.mock.calls[0] as unknown as [string, RequestInit];
		expect(url).toBe('/api/pbx/restart');
		expect(JSON.parse(String(init.body))).toEqual({ when: 'idle' });
		expect(onrestarted).toHaveBeenCalledTimes(1);
	});

	test('now: asks first; No sends nothing', async () => {
		const fetchMock = vi.fn(async () => restarted('now'));
		vi.stubGlobal('fetch', fetchMock);
		render(DialogHost);
		render(RestartActions);
		await fireEvent.click(screen.getByRole('button', { name: 'Restart now…' }));
		const dialog = await screen.findByRole('dialog', { name: 'Restart Asterisk now?' });
		expect(within(dialog).getByText(/Every call that is up ends/)).toBeInTheDocument();
		await fireEvent.click(within(dialog).getByRole('button', { name: 'Cancel' }));
		await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull());
		expect(fetchMock).not.toHaveBeenCalled();
	});

	test('now: after the yes the server wants the password, then restarts', async () => {
		let stepped = false;
		const fetchMock = vi.fn(async (url: string, init?: RequestInit) => {
			if (url === '/api/me') return json({ ...me, data: { ...me.data, second_factor: '' } });
			if (url === '/api/auth/step-up') {
				stepped = JSON.parse(String(init?.body)).password === 'right';
				return json(stepUp);
			}
			if (url === '/api/pbx/restart')
				return stepped
					? restarted('now')
					: json({ success: false, error: 'Confirm your password first.', code: 'step_up_required' }, 403);
			return json({ success: false, error: 'not found' }, 404);
		});
		vi.stubGlobal('fetch', fetchMock);
		render(DialogHost);
		render(StepUpHost);
		render(RestartActions);
		await fireEvent.click(screen.getByRole('button', { name: 'Restart now…' }));
		const ask = await screen.findByRole('button', { name: 'End calls and restart' });
		await fireEvent.click(ask);
		const dialog = await screen.findByRole('dialog', { name: 'Confirm it is you' });
		await fireEvent.input(within(dialog).getByLabelText(/Your password/), { target: { value: 'right' } });
		await fireEvent.click(within(dialog).getByRole('button', { name: 'Confirm' }));
		expect(await screen.findByText('Asterisk is restarting.')).toBeInTheDocument();
		const calls = fetchMock.mock.calls.filter(([u]) => u === '/api/pbx/restart');
		expect(calls).toHaveLength(2);
	});

	test("a refusal shows the server's sentence", async () => {
		vi.stubGlobal(
			'fetch',
			vi.fn(async () =>
				json(
					{
						success: false,
						error: 'Asterisk does not answer on its control socket. Check that it runs.',
						code: 'asterisk_not_running'
					},
					503
				)
			)
		);
		render(RestartActions);
		await fireEvent.click(screen.getByRole('button', { name: 'Restart when no call is up' }));
		expect(await screen.findByText(/does not answer on its control socket/)).toBeInTheDocument();
	});
});

describe('ThemeSheet', () => {
	const start = appearance.data.builtin;

	test('a pale colour is named with its pair and keeps the save off; fixing it saves the theme', async () => {
		const sent: unknown[] = [];
		vi.stubGlobal(
			'fetch',
			vi.fn(async (_url: string, init?: RequestInit) => {
				const body = JSON.parse(String(init?.body));
				sent.push(body);
				return json({ success: true, data: { ...appearance.data.themes[0], ...body, id: '7' } }, 201);
			})
		);
		const onsaved = vi.fn();
		render(ThemeSheet, { theme: null, start, name: 'My theme', onclose: () => {}, onsaved });
		const sheet = await screen.findByRole('dialog', { name: /New theme/ });
		const muted = within(sheet).getAllByRole('textbox', { name: 'Secondary text' })[0]!;
		await fireEvent.input(muted, { target: { value: '#b0b6b8' } });
		expect(
			(await within(sheet).findAllByText(/Secondary text on Page background reaches/)).length
		).toBeGreaterThan(0);
		const save = within(sheet).getByRole('button', { name: 'Make theme' });
		expect(save).toBeDisabled();
		await fireEvent.input(muted, { target: { value: '#566064' } });
		await waitFor(() => expect(save).toBeEnabled());
		await fireEvent.click(save);
		await waitFor(() => expect(onsaved).toHaveBeenCalledTimes(1));
		expect(sent[0]).toMatchObject({ name: 'My theme', light: { textSecondary: '#566064' } });
	});
});
