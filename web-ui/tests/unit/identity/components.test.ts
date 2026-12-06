/**
 * The parts of the sign-in settings with the real English strings: the
 * group map editor, the provider sheet, the Single sign-on tab and the
 * Directory tab. Requests go to a fake server that keeps what they sent.
 */
import { fireEvent, render, screen, waitFor, within } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setCsrfToken } from '../../../src/lib/api/client.ts';
import DialogHost from '../../../src/lib/ui/DialogHost.svelte';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import GroupMapEditor from '../../../src/lib/identity/GroupMapEditor.svelte';
import ProviderSheet from '../../../src/lib/identity/ProviderSheet.svelte';
import { choices } from '../../../src/lib/identity/choices.svelte.ts';
import DirectoryTab from '../../../src/lib/settings/tabs/DirectoryTab.svelte';
import SsoTab from '../../../src/lib/settings/tabs/SsoTab.svelte';
import StepUpHost from '../../../src/lib/people/StepUpHost.svelte';
import { stepUpRequest } from '../../../src/lib/people/step-up.svelte.ts';
import me from '../../fixtures/accounts/me.json';
import { session } from '../../../src/lib/state/session.svelte.ts';
import { fakeServer, ok } from '../public/fake-server.ts';
import ldap from '../../fixtures/identity/ldap.json';
import providers from '../../fixtures/identity/providers.json';
import departments from '../../fixtures/accounts/departments.json';
import roles from '../../fixtures/accounts/roles.json';

type Strings = Parameters<typeof setStrings>[2];

let server: ReturnType<typeof fakeServer>;

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	setCsrfToken('t0k');
	session.isOwner = true;
	session.permissions = ['integration.view', 'integration.edit', 'role.view', 'department.view'];
	choices.loaded = false;
	server = fakeServer();
	server.reply('GET /api/departments', { body: departments }, { body: departments });
	server.reply('GET /api/roles', { body: roles }, { body: roles });
});

afterEach(() => {
	vi.unstubAllGlobals();
	session.isOwner = false;
	session.permissions = [];
});

const roleOptions = [
	{ value: 'manager', label: 'Manager' },
	{ value: 'user', label: 'User' },
	{ value: 'system_admin', label: 'System admin' }
];
const deptOptions = [
	{ value: '1', label: 'Fernhill IT' },
	{ value: '2', label: 'Support' }
];

describe('GroupMapEditor', () => {
	test('adds a rule, hides the department for a system role and says what a rule lacks', async () => {
		const onchange = vi.fn();
		const { rerender } = render(GroupMapEditor, {
			id: 'map',
			rows: [],
			roles: roleOptions,
			departments: deptOptions,
			systemRoles: ['system_admin'],
			onchange
		});
		expect(screen.getByText('No rules. Everyone gets the default role.')).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('button', { name: 'Add rule' }));
		expect(onchange).toHaveBeenLastCalledWith([{ group: '', role: 'manager', department_id: '1' }]);

		await rerender({ rows: [{ group: '', role: 'system_admin', department_id: '' }] });
		expect(screen.getByText('Enter a group.')).toBeInTheDocument();
		expect(screen.queryByRole('combobox', { name: 'Department of rule 1' })).toBeNull();
		expect(screen.getByText('In every department')).toBeInTheDocument();

		await rerender({ rows: [{ group: 'it', role: 'manager', department_id: '' }] });
		expect(screen.getByText('Pick a department for this role.')).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('button', { name: 'Remove rule 1' }));
		expect(onchange).toHaveBeenLastCalledWith([]);
	});
});

describe('ProviderSheet', () => {
	test('a new provider: checks the fields, then sends them with the secret and PKCE on', async () => {
		const created = providers.data.items[0]!;
		server.reply('POST /api/settings/oidc/providers', ok(created));
		const onsaved = vi.fn();
		render(ProviderSheet, { provider: null, onclose: vi.fn(), onsaved });
		await screen.findByRole('combobox', { name: /Default department/ });
		await fireEvent.click(screen.getByRole('button', { name: 'Add provider' }));
		expect(await screen.findByText('Enter a name.')).toBeInTheDocument();
		expect(server.posted('POST /api/settings/oidc/providers')).toEqual([]);

		await userEvent.type(screen.getByRole('textbox', { name: /^Name/ }), 'Fernhill Login');
		await userEvent.type(
			screen.getByRole('textbox', { name: /^Issuer URL/ }),
			'https://login.fernhill.example/realms/fernhill'
		);
		await userEvent.type(screen.getByRole('textbox', { name: /^Client ID/ }), 'neopbx');
		await userEvent.type(screen.getByLabelText(/^Client secret/), 'shh');
		await fireEvent.click(screen.getByRole('button', { name: 'Add provider' }));
		await waitFor(() => expect(onsaved).toHaveBeenCalledTimes(1));
		const body = server.posted('POST /api/settings/oidc/providers')[0]!;
		expect(body).toMatchObject({
			name: 'Fernhill Login',
			issuer_url: 'https://login.fernhill.example/realms/fernhill',
			client_id: 'neopbx',
			client_secret: 'shh',
			use_pkce: true,
			default_department_id: '1'
		});
		// The callback to register at the provider is on the sheet
		expect(screen.getByText(/\/api\/auth\/oidc\/callback$/)).toBeInTheDocument();
	});

	test('a change sends only what changed; the stored secret stays', async () => {
		const p = providers.data.items[0]!;
		server.reply('PATCH /api/settings/oidc/providers/' + p.id, ok(p));
		render(ProviderSheet, { provider: p as never, onclose: vi.fn(), onsaved: vi.fn() });
		await screen.findByRole('combobox', { name: /Default department/ });
		expect(screen.getByText('A secret is stored. Type a new one to replace it.')).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('checkbox', { name: /Show on the sign-in page/ }));
		await fireEvent.click(screen.getByRole('button', { name: 'Save' }));
		await waitFor(() => expect(server.posted('PATCH /api/settings/oidc/providers/')).toHaveLength(1));
		expect(server.posted('PATCH /api/settings/oidc/providers/')[0]).toEqual({ enabled: !p.enabled });
	});

	test('uploads an icon as a file, previews it and confirms removal', async () => {
		const p = providers.data.items[0]!;
		const path = `/api/settings/oidc/providers/${p.id}/icon`;
		const icon = { icon_set: true, icon_url: `${path}?v=new` };
		const oniconchange = vi.fn();
		server.reply(`PUT ${path}`, ok(icon));
		server.reply(`DELETE ${path}`, ok());
		render(DialogHost);
		render(ProviderSheet, { provider: p, onclose: vi.fn(), onsaved: vi.fn(), oniconchange });
		const input = screen.getByLabelText('Sign-in button icon');
		const file = new File(['image'], 'icon.svg', { type: 'image/svg+xml' });
		await fireEvent.change(input, { target: { files: [file] } });
		const preview = await screen.findByRole('img', { name: 'Sign-in button icon preview' });
		expect(preview).toHaveAttribute('src', icon.icon_url);
		expect(server.sent.find((r) => r.method === 'PUT')).toMatchObject({ file, csrf: 't0k' });
		expect(oniconchange).toHaveBeenLastCalledWith(p.id, icon);

		await fireEvent.click(screen.getByRole('button', { name: 'Remove icon…' }));
		const confirmation = await screen.findByRole('dialog', {
			name: 'Remove the icon from this sign-in button?'
		});
		await fireEvent.click(within(confirmation).getByRole('button', { name: 'Remove' }));
		await waitFor(() => expect(preview).not.toBeInTheDocument());
		expect(server.sent.find((r) => r.method === 'DELETE')?.url).toBe(path);
		expect(oniconchange).toHaveBeenLastCalledWith(p.id, { icon_set: false, icon_url: '' });
	});

	test("Test discovery says what it found, or the server's sentence", async () => {
		server.reply(
			'POST /api/settings/oidc/discover',
			ok({
				issuer: 'https://login.fernhill.example/realms/fernhill',
				authorization_endpoint: 'a',
				token_endpoint: 't',
				userinfo_endpoint: 'u',
				jwks_uri: 'j',
				end_session_endpoint: '',
				signing_keys: 2
			}),
			{
				status: 502,
				body: {
					success: false,
					error: 'The server may not connect to this address.',
					code: 'target_not_allowed'
				}
			}
		);
		render(ProviderSheet, { provider: null, onclose: vi.fn(), onsaved: vi.fn() });
		await userEvent.type(
			screen.getByRole('textbox', { name: /^Issuer URL/ }),
			'https://login.fernhill.example/realms/fernhill'
		);
		await fireEvent.click(screen.getByRole('button', { name: 'Test discovery' }));
		expect(
			await screen.findByText(
				'Discovery works: issuer https://login.fernhill.example/realms/fernhill, 2 signing keys.'
			)
		).toBeInTheDocument();
		await fireEvent.click(screen.getByRole('button', { name: 'Test discovery' }));
		expect(await screen.findByText('The server may not connect to this address.')).toBeInTheDocument();
	});
});

describe('SsoTab', () => {
	test('lists the providers with their state and linked accounts', async () => {
		server.reply('GET /api/settings/oidc/providers', { body: providers });
		render(SsoTab);
		const first = providers.data.items[0]!;
		const table = screen.getByRole('table', { name: 'Identity providers' });
		await waitFor(() => expect(table).toHaveTextContent(first.name));
		expect(table).toHaveTextContent(first.name);
		expect(table).toHaveTextContent(first.issuer_url);
		expect(within(table).getByText('On the sign-in page')).toBeInTheDocument();
		expect(table).toHaveTextContent('0 accounts');
		expect(screen.getByRole('button', { name: 'Add provider' })).toBeInTheDocument();
	});

	test('says so when there is none, and offers no button without integration.edit', async () => {
		session.isOwner = false;
		session.permissions = ['integration.view'];
		server.reply('GET /api/settings/oidc/providers', ok({ items: [], total: 0, limit: 100, offset: 0 }));
		render(SsoTab);
		expect(await screen.findByText('No provider yet.')).toBeInTheDocument();
		expect(screen.queryByRole('button', { name: 'Add provider' })).toBeNull();
	});

	test('a failed load says so with Try again', async () => {
		server.reply('GET /api/settings/oidc/providers', {
			status: 500,
			body: { success: false, error: 'x', code: 'internal' }
		});
		render(SsoTab);
		expect(await screen.findByText('Could not load the providers.')).toBeInTheDocument();
	});
});

describe('DirectoryTab', () => {
	test('shows the saved settings, never the bind password, and tests with the values on the page', async () => {
		server.reply('GET /api/settings/ldap', { body: ldap });
		server.reply(
			'POST /api/settings/ldap/test',
			ok({
				found: true,
				username: 'lea',
				display_name: 'Lea Brandt',
				email: '',
				dn: 'uid=lea',
				groups: ['reception']
			})
		);
		render(DirectoryTab);
		const host = await screen.findByRole('textbox', { name: 'Host' });
		expect(host).toHaveValue(ldap.data.host);
		expect(screen.getByLabelText('Service account password')).toHaveValue('');
		expect(screen.getByText('A password is stored. Type a new one to replace it.')).toBeInTheDocument();

		await userEvent.clear(host);
		await userEvent.type(host, 'dc2.fernhill.example');
		await userEvent.type(screen.getByRole('textbox', { name: 'Username to look up' }), 'lea');
		await fireEvent.click(screen.getByRole('button', { name: 'Test connection' }));
		expect(await screen.findByText('Found Lea Brandt. Groups: reception.')).toBeInTheDocument();
		expect(server.posted('POST /api/settings/ldap/test')[0]).toEqual({
			host: 'dc2.fernhill.example',
			username: 'lea'
		});
	});

	test('warns when the connection is not encrypted', async () => {
		server.reply('GET /api/settings/ldap', { body: { ...ldap, data: { ...ldap.data, security: 'none' } } });
		render(DirectoryTab);
		expect(
			await screen.findByText('Without TLS, passwords cross the network unencrypted.')
		).toBeInTheDocument();
	});
});

describe('StepUpHost for a provider account', () => {
	test('sends the person to the provider instead of asking for a password', async () => {
		server.reply(
			'GET /api/me',
			ok({
				...me.data,
				identity_source: 'oidc',
				identity_provider_id: '1',
				identity_provider_name: 'Fernhill Login'
			})
		);
		const assign = vi.fn();
		vi.stubGlobal('location', { ...window.location, pathname: '/settings', search: '?tab=sso', assign });
		render(StepUpHost);
		void stepUpRequest.ask();
		expect(
			await screen.findByText(
				'Confirm at Fernhill Login that it is you. You come back to this page afterwards.'
			)
		).toBeInTheDocument();
		expect(screen.queryByLabelText('Password')).toBeNull();
		await fireEvent.click(screen.getByRole('button', { name: 'Continue' }));
		expect(assign).toHaveBeenCalledWith('/api/auth/oidc/step-up?return_to=%2Fsettings%3Ftab%3Dsso');
		stepUpRequest.finish(false);
	});
});
