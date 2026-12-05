/**
 * Settings › Mail with the real English strings and recorded answers: the
 * form shows the saved settings without the password, the outbox lists
 * the mails with their status, and the test mail says where it went or
 * what the mail server answered.
 */
import { fireEvent, render, screen, waitFor } from '@testing-library/svelte';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import MailTab from '../../../src/lib/settings/tabs/MailTab.svelte';
import settings from '../../fixtures/mail/mail-settings.json';
import outbox from '../../fixtures/mail/outbox.json';

type Strings = Parameters<typeof setStrings>[2];

const json = (body: unknown, status = 200) =>
	new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

let test_reply: Response;
const fetchMock = vi.fn(async (url: string) => {
	if (url.startsWith('/api/settings/mail/outbox')) return json(outbox);
	if (url === '/api/settings/mail/test') return test_reply;
	if (url === '/api/settings/mail') return json(settings);
	return json({ success: false, error: 'not found', code: 'not_found' }, 404);
});

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
	fetchMock.mockClear();
	vi.stubGlobal('fetch', fetchMock);
});

afterEach(() => vi.unstubAllGlobals());

describe('Settings › Mail', () => {
	test('shows the saved settings, and the password only as stored', async () => {
		render(MailTab);
		expect(await screen.findByLabelText('Host name')).toHaveValue('smtp.fernhill.example');
		expect(screen.getByLabelText('Password')).toHaveValue('');
		expect(screen.getByText('A password is stored. Type a new one to replace it.')).toBeInTheDocument();
		expect(screen.getByRole('checkbox', { name: 'API token made' })).not.toBeChecked();
		expect(screen.getByRole('checkbox', { name: 'Sign-in from a new browser' })).toBeChecked();
	});

	test('lists the outbox with each status and why a mail failed', async () => {
		render(MailTab);
		expect(await screen.findByText('550 5.1.1 no such user here')).toBeInTheDocument();
		expect(screen.getByText('Failed')).toBeInTheDocument();
		expect(screen.getByText('Waiting')).toBeInTheDocument();
		expect(screen.getByText('Sent')).toBeInTheDocument();
		expect(screen.getByText('lea.brandt@fernhill.example')).toBeInTheDocument();
	});

	test('the test mail says where it went, or what the mail server answered', async () => {
		test_reply = json({ success: true, data: { to: 'it@fernhill.example' } });
		render(MailTab);
		const to = await screen.findByLabelText(/Send to/);
		await fireEvent.input(to, { target: { value: 'it@fernhill.example' } });
		await fireEvent.click(screen.getByRole('button', { name: 'Send test mail' }));
		expect(await screen.findByText('The test mail went to it@fernhill.example.')).toBeInTheDocument();
		const sent = fetchMock.mock.calls.find(([u]) => u === '/api/settings/mail/test') as unknown as [
			string,
			RequestInit
		];
		expect(JSON.parse(String(sent[1].body))).toEqual({ to: 'it@fernhill.example' });

		test_reply = json(
			{
				success: false,
				error: 'The test mail did not go out: 535 5.7.8 authentication failed',
				code: 'mail_test_failed'
			},
			502
		);
		await fireEvent.click(screen.getByRole('button', { name: 'Send test mail' }));
		await waitFor(() =>
			expect(
				screen.getByText('The test mail did not go out: 535 5.7.8 authentication failed')
			).toBeInTheDocument()
		);
	});
});
