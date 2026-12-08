/**
 * Settings › Certificates: the logic without the DOM, on answers recorded
 * from a real server, and the tab itself with the real English texts
 * against a mocked server.
 */
import { fireEvent, render, screen, waitFor, within } from '@testing-library/svelte';
import * as v from 'valibot';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import { CertificateStatus } from '../../../src/lib/api/certificates.ts';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import { stepUpRequest } from '../../../src/lib/people/step-up.svelte.ts';
import CertificatesTab from '../../../src/lib/settings/tabs/CertificatesTab.svelte';
import {
	acmeBlocker,
	acmeLine,
	certificateState,
	checkDirectory,
	checkHost,
	checkPath,
	keepPolling,
	toChange,
	toValues
} from '../../../src/lib/settings/tabs/certificates.ts';
import { TABS, parseTab, placeHref, tabDescKey } from '../../../src/lib/settings/tabs.ts';
import selfSignedFixture from '../../fixtures/accounts/certificates-self-signed.json';
import uploadedFixture from '../../fixtures/accounts/certificates-uploaded.json';
import me from '../../fixtures/accounts/me.json';
import stepUp from '../../fixtures/accounts/step-up.json';

type Strings = Parameters<typeof setStrings>[2];

const selfSigned = v.parse(CertificateStatus, selfSignedFixture.data);
const uploaded = v.parse(CertificateStatus, uploadedFixture.data);

describe('Settings › Certificates values', () => {
	test('come from the server and go back for the changed fields only, settings before the source', () => {
		const values = toValues(uploaded);
		expect(values).toMatchObject({
			source: 'uploaded',
			public_host: 'pbx.fernhill.example',
			acme_email: 'it@fernhill.example',
			acme_directory: 'letsencrypt',
			acme_url: '',
			acme_challenge: 'auto',
			warn_days: 21,
			sip_tls: true
		});
		const next = {
			...values,
			public_host: ' pbx2.fernhill.example ',
			source: 'acme' as const,
			warn_days: 30.4
		};
		expect(toChange(next, ['public_host', 'warn_days', 'source'])).toEqual({
			settings: { public_host: 'pbx2.fernhill.example', warn_days: 30 },
			source: 'acme'
		});
		expect(toChange(next, ['source'])).toEqual({ settings: null, source: 'acme' });
	});

	test('a custom directory goes back as its address, a named one as its name', () => {
		const values = {
			...toValues(selfSigned),
			acme_directory: 'custom' as const,
			acme_url: 'https://acme.example.com/dir'
		};
		expect(toChange(values, ['acme_directory']).settings).toEqual({
			acme_directory: 'https://acme.example.com/dir'
		});
		expect(
			toChange({ ...values, acme_directory: 'letsencrypt-staging' }, ['acme_directory']).settings
		).toEqual({
			acme_directory: 'letsencrypt-staging'
		});
	});

	test('the state of the certificate in use has a tone and a word for each warning', () => {
		expect(certificateState(selfSigned)).toEqual({ tone: 'warning', label: 'certs.state_self_signed' });
		expect(certificateState(uploaded)).toEqual({ tone: 'warning', label: 'certs.state_untrusted' });
		expect(certificateState({ ...uploaded, warning: null })).toEqual({
			tone: 'good',
			label: 'certs.state_trusted'
		});
		expect(certificateState({ ...uploaded, warning: 'fallback' }).label).toBe('certs.state_fallback');
		expect(certificateState({ ...uploaded, warning: 'expiring' }).label).toBe('certs.state_expiring');
		expect(certificateState({ ...uploaded, active: { ...uploaded.active!, days_left: 0 } })).toEqual({
			tone: 'danger',
			label: 'certs.state_expired'
		});
		expect(certificateState({ ...uploaded, active: null }).tone).toBe('danger');
	});

	test('the ACME line says what runs, what failed and when it renews', () => {
		const a = selfSigned.acme;
		expect(acmeLine(a)).toEqual({ key: 'certs.acme_none' });
		expect(acmeLine({ ...a, ordering: true }).key).toBe('certs.acme_ordering');
		expect(acmeLine({ ...a, renew_at: '2027-02-01T00:00:00.000Z' })).toEqual({
			key: 'certs.acme_renews',
			at: '2027-02-01T00:00:00.000Z'
		});
		expect(
			acmeLine({
				...a,
				last_error_code: 'challenge_failed',
				last_error: 'Not reached.',
				next_attempt_at: 'x'
			})
		).toEqual({ key: 'certs.acme_failed', at: 'x', reason: 'Not reached.' });
		expect(
			acmeLine({ ...a, rate_limited: true, next_attempt_at: 'y', last_error_code: 'rate_limited' })
		).toEqual({
			key: 'certs.acme_rate_limited',
			at: 'y'
		});
		expect(keepPolling(selfSigned)).toBe(false);
		expect(keepPolling({ ...selfSigned, acme: { ...a, ordering: true } })).toBe(true);
	});

	test('ACME needs a host name and a listener for a challenge', () => {
		const values = toValues(uploaded);
		expect(acmeBlocker(uploaded, values)).toBe('certs.acme_needs_https');
		expect(acmeBlocker(uploaded, { ...values, public_host: '' })).toBe('certs.acme_needs_host');
		expect(acmeBlocker({ ...uploaded, acme: { ...uploaded.acme, http_challenges: true } }, values)).toBe('');
	});

	test('the checks take what the server takes', () => {
		for (const ok of ['', 'pbx.example.com', 'PBX.Example.com.', '192.0.2.10', '2001:db8::1'])
			expect(checkHost(ok), ok).toBe('');
		for (const bad of ['-pbx.example.com', 'pbx..example.com', 'pbx_1.example.com', 'a/b', 'pbx.exämple.com'])
			expect(checkHost(bad), bad).toBe('certs.host_invalid');
		expect(checkPath('/etc/ssl/a.pem')).toBe('');
		expect(checkPath('etc/ssl/a.pem')).toBe('certs.path_invalid');
		const v0 = toValues(selfSigned);
		expect(checkDirectory(v0)).toBe('');
		expect(checkDirectory({ ...v0, acme_directory: 'custom', acme_url: 'http://acme.example.com/' })).toBe(
			'certs.directory_invalid'
		);
		expect(
			checkDirectory({ ...v0, acme_directory: 'custom', acme_url: 'https://acme.example.com/dir' })
		).toBe('');
	});

	test('is a tab of Settings', () => {
		expect(TABS).toContain('certificates');
		expect(parseTab('Certificates')).toBe('certificates');
		expect(placeHref('certificates', 'cert-public-host')).toBe(
			'/admin/settings/network/certificates#cert-public-host'
		);
		expect(tabDescKey('certificates')).toBe('settings.page.certificates_desc');
	});
});

const json = (body: unknown, status = 200) =>
	new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

describe('the Certificates tab', () => {
	beforeEach(() => {
		setStrings('en', 'ltr', en as unknown as Strings);
		setCsrfToken('t0k');
	});
	afterEach(() => {
		vi.unstubAllGlobals();
		stepUpRequest.finish(false);
	});

	test('shows the certificate in use with its state and the warning, and no key', async () => {
		vi.stubGlobal(
			'fetch',
			vi.fn(async () => json(uploadedFixture))
		);
		render(CertificatesTab);
		expect(await screen.findByText('Not trusted')).toBeInTheDocument();
		expect(screen.getByText(uploaded.warning_text!)).toBeInTheDocument();
		const facts = document.querySelector<HTMLElement>('dl[aria-label="Certificate in use"]')!;
		expect(within(facts).getByText('pbx.fernhill.example')).toBeInTheDocument();
		expect(within(facts).getByText('CN=Fernhill IT Test CA,O=Fernhill IT')).toBeInTheDocument();
		expect(document.body.textContent).not.toContain('PRIVATE KEY');
		// The chosen source's own block shows, the others stay hidden
		expect(screen.getByRole('button', { name: 'Upload certificate…' })).toBeVisible();
		expect(document.getElementById('cert-files-fields')).not.toBeVisible();
	});

	test('saves a new host name and source after a step-up, settings first', async () => {
		const calls: { method: string; url: string; body: unknown }[] = [];
		let stepped = false;
		vi.stubGlobal(
			'fetch',
			vi.fn(async (url: string, init?: RequestInit) => {
				const method = init?.method ?? 'GET';
				const body = init?.body ? JSON.parse(String(init.body)) : undefined;
				calls.push({ method, url, body });
				if (url === '/api/me') return json({ ...me, data: { ...me.data, second_factor: '' } });
				if (url.endsWith('/api/auth/step-up')) {
					stepped = true;
					return json(stepUp);
				}
				if (method !== 'GET' && !stepped)
					return json({ success: false, error: 'Prove your password again.', code: 'step_up_required' }, 403);
				return json(uploadedFixture);
			})
		);
		render(CertificatesTab);
		const host = await screen.findByLabelText('Public host name');
		await fireEvent.input(host, { target: { value: 'pbx2.fernhill.example' } });
		await fireEvent.click(screen.getByRole('radio', { name: /Files on the server/ }));
		await fireEvent.click(await screen.findByRole('button', { name: 'Save changes' }));
		const dialog = await screen.findByRole('dialog', { name: 'Confirm it is you' });
		await fireEvent.input(within(dialog).getByLabelText(/Your password/), { target: { value: 'pw' } });
		await fireEvent.click(within(dialog).getByRole('button', { name: 'Confirm' }));
		await waitFor(() => expect(calls.some((c) => c.url.endsWith('/api/certificates/source'))).toBe(true));
		const writes = calls.filter((c) => c.method !== 'GET' && c.url.includes('/api/certificates'));
		expect(writes.map((c) => `${c.method} ${c.url.replace(/^.*\/api/, '/api')}`)).toEqual([
			'PATCH /api/certificates/settings',
			'PATCH /api/certificates/settings',
			'POST /api/certificates/source'
		]);
		expect(writes[1]!.body).toEqual({ public_host: 'pbx2.fernhill.example' });
		expect(writes[2]!.body).toEqual({ source: 'files' });
	});

	test('a host name the server would refuse is marked and nothing is sent', async () => {
		const fetch = vi.fn(async () => json(uploadedFixture));
		vi.stubGlobal('fetch', fetch);
		render(CertificatesTab);
		const host = await screen.findByLabelText('Public host name');
		await fireEvent.input(host, { target: { value: 'pbx_1.example' } });
		expect(
			await screen.findByText('Use a host name such as pbx.example.com, or an IP address.')
		).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('button', { name: 'Save changes' }));
		expect(await screen.findByText(/Correct the marked fields first\./)).toBeInTheDocument();
		const writes = (fetch.mock.calls as unknown as [string, RequestInit | undefined][]).filter(
			([, init]) => (init?.method ?? 'GET') !== 'GET'
		);
		expect(writes).toEqual([]);
	});

	test('an order the server refuses says why next to the button', async () => {
		const acme = { ...uploadedFixture, data: { ...uploadedFixture.data, source: 'acme' } };
		acme.data.acme = { ...acme.data.acme, http_challenges: true };
		vi.stubGlobal(
			'fetch',
			vi.fn(async (url: string, init?: RequestInit) => {
				if (url.endsWith('/api/certificates/acme/order'))
					return json(
						{ success: false, error: 'The ACME directory limits orders for now.', code: 'acme_rate_limited' },
						429
					);
				return init?.method === 'POST' ? json({ success: true, data: {} }) : json(acme);
			})
		);
		render(CertificatesTab);
		await fireEvent.click(await screen.findByRole('button', { name: 'Order certificate' }));
		expect(await screen.findByText('The ACME directory limits orders for now.')).toBeInTheDocument();
	});
});
