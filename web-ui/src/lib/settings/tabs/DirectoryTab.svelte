<!--
  Settings › Directory (integration.view): sign-in with the password of an
  LDAP directory or Active Directory (GET and PATCH /api/settings/ldap).
  The connection (host, port, StartTLS or LDAPS with certificates verified
  by default, an extra CA), the service account (its password is
  write-only), where people and their groups are found, who gets an
  account and how groups become roles, and the private networks the
  server may reach the directory in.

  Test connection tries the values on the page, saved or not, and with a
  username also finds that person and their groups; nothing is saved. One
  save for the tab; it asks for the password again when the server wants
  a step-up. Without integration.edit the page only shows the values.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { getLdapSettings, saveLdapSettings, testLdap, type LdapSettings } from '#lib/api/identity.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import GroupMapEditor from '#lib/identity/GroupMapEditor.svelte';
	import { choices } from '#lib/identity/choices.svelte.ts';
	import {
		defaultPort,
		directoryBody,
		directoryProblems,
		directoryValues,
		networkProblem,
		type DirectoryValues
	} from '#lib/identity/identity.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import Textarea from '#lib/ui/Textarea.svelte';
	import ChangesBar from '#lib/ui/settings/ChangesBar.svelte';
	import ListEditor from '#lib/ui/settings/ListEditor.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { SettingsDraft, saveAndConfirm } from '#lib/ui/settings/draft.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';

	const canEdit = canWrite('integration.edit');
	const hidden = () => t('identity.secret_hidden');

	const draft = new SettingsDraft<DirectoryValues>(directoryValues(null), {
		enabled: { label: t('identity.ldap_enabled') },
		host: { label: t('identity.host') },
		port: { label: t('identity.port') },
		security: { label: t('identity.security') },
		skip_verify: { label: t('identity.skip_verify') },
		ca_certificate: {
			label: t('identity.ca_certificate'),
			format: (v) => (v ? t('identity.ca_set') : t('identity.ca_none'))
		},
		bind_dn: { label: t('identity.bind_dn') },
		bind_password: { label: t('identity.bind_password'), format: hidden },
		base_dn: { label: t('identity.base_dn') },
		user_filter: { label: t('identity.user_filter') },
		direct_bind_dn: { label: t('identity.direct_bind_dn') },
		attr_username: { label: t('identity.attr_username') },
		attr_email: { label: t('identity.attr_email') },
		attr_name: { label: t('identity.attr_name') },
		group_base_dn: { label: t('identity.group_base_dn') },
		group_filter: { label: t('identity.group_filter') },
		attr_group_name: { label: t('identity.attr_group_name') },
		timeout_seconds: { label: t('identity.timeout') },
		allowed_networks: { label: t('identity.allowed_networks') },
		auto_create: { label: t('identity.auto_create') },
		default_department_id: {
			label: t('identity.default_department'),
			format: (v) => choices.departmentOptions.find((d) => d.value === v)?.label ?? String(v)
		},
		default_role: {
			label: t('identity.default_role'),
			format: (v) => choices.roles.find((r) => r.value === v)?.label ?? String(v)
		},
		group_map: {
			label: t('identity.group_map'),
			format: (v) => tn('identity.rules_one', 'identity.rules_other', (v as unknown[]).length)
		}
	});
	$effect(() => draft.track());

	let current = $state.raw<LdapSettings | null>(null);
	let error = $state<string | null>(null);

	async function load() {
		try {
			const [s] = await Promise.all([getLdapSettings(), choices.load()]);
			current = s;
			draft.load(directoryValues(s));
			error = null;
		} catch (err) {
			error = failureText(err, t('identity.load_failed')) ?? t('identity.load_failed');
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	const v = $derived(draft.values);
	const problems = $derived(directoryProblems(v));
	const problem = (field: string) => (problems[field] ? t(problems[field]) : '');

	async function save() {
		if (Object.values(problems).some(Boolean)) {
			draft.error = t('identity.fix_marked');
			return;
		}
		await saveAndConfirm(draft, async (changes) => {
			const body = directoryBody(
				draft.values,
				changes.map((c) => c.field),
				choices.systemRoles
			);
			current = await withStepUp(() => saveLdapSettings(body));
			draft.load(directoryValues(current));
		});
	}

	function setSecurity(security: DirectoryValues['security']) {
		const followsDefault = v.port === defaultPort(v.security);
		draft.set('security', security);
		if (followsDefault) draft.set('port', defaultPort(security));
	}

	let testUser = $state('');
	let test = $state<{ message: string; tone: 'neutral' | 'ok' | 'error' }>({ message: '', tone: 'neutral' });
	let testing = $state(false);

	async function runTest() {
		if (testing) return;
		testing = true;
		test = { message: t('identity.testing'), tone: 'neutral' };
		try {
			const changed = Object.keys(draft.values).filter((f) => draft.isChanged(f));
			const r = await testLdap({
				...directoryBody(draft.values, changed, choices.systemRoles),
				username: testUser.trim()
			});
			if (!testUser.trim()) test = { message: t('identity.ldap_test_ok'), tone: 'ok' };
			else if (!r.found)
				test = { message: t('identity.ldap_test_not_found', { name: testUser.trim() }), tone: 'error' };
			else
				test = {
					message: t('identity.ldap_test_found', {
						name: r.display_name || r.username,
						groups: r.groups.length ? r.groups.join(', ') : t('identity.no_groups')
					}),
					tone: 'ok'
				};
		} catch (err) {
			test = { message: failureText(err, t('identity.ldap_test_failed')) ?? '', tone: 'error' };
		} finally {
			testing = false;
		}
	}

	const SECURITY = $derived([
		{ value: 'starttls' as const, label: t('identity.security_starttls') },
		{ value: 'ldaps' as const, label: t('identity.security_ldaps') },
		{ value: 'none' as const, label: t('identity.security_none') }
	]);
</script>

{#snippet text(
	field: keyof DirectoryValues & string,
	id: string,
	label: string,
	help: string,
	opts: { mono?: boolean; password?: boolean; number?: boolean } = {}
)}
	<SettingRow
		{id}
		{label}
		{help}
		keyName={`ldap.${field}`}
		changed={draft.isChanged(field)}
		error={problem(field)}
	>
		{#snippet control(f)}
			<Input
				id={f.id}
				describedby={f.describedby}
				invalid={f.invalid}
				class={opts.mono ? 'mono' : undefined}
				type={opts.password ? 'password' : opts.number ? 'number' : 'text'}
				width={opts.number ? 'short' : undefined}
				autocomplete={opts.password ? 'new-password' : 'off'}
				spellcheck={false}
				disabled={!canEdit}
				value={String(v[field] ?? '')}
				oninput={(e) => {
					const raw = (e.currentTarget as HTMLInputElement).value;
					draft.set(field, (opts.number ? Number(raw) : raw) as never);
				}}
			/>
		{/snippet}
	</SettingRow>
{/snippet}

{#snippet toggle(field: 'enabled' | 'skip_verify' | 'auto_create', id: string, label: string, help: string)}
	<SettingRow
		{id}
		{label}
		{help}
		keyName={`ldap.${field}`}
		checked={v[field]}
		disabled={!canEdit}
		changed={draft.isChanged(field)}
		onchange={(on) => draft.set(field, on)}
	/>
{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !current}
	<States kind="loading" />
{:else}
	<SettingsBody>
		<SettingsGroup
			id="ldap-connection"
			title={t('identity.ldap_connection')}
			description={t('identity.ldap_connection_desc')}
			consequence={t('identity.applies_next_sign_in')}
		>
			{#snippet actions()}
				{#if canEdit}
					<div class="test">
						<label class="test-label" for="ldap-test-user">{t('identity.test_username')}</label>
						<Input
							id="ldap-test-user"
							width="medium"
							small
							autocomplete="off"
							spellcheck={false}
							bind:value={testUser}
						/>
						<Button size="sm" icon={ICONS.refresh} busy={testing} onclick={() => void runTest()}
							>{t('identity.test_connection')}</Button
						>
					</div>
				{/if}
			{/snippet}
			{#snippet note()}
				{#if test.message}<div class="test-result">
						<FormStatus message={test.message} tone={test.tone} />
					</div>{/if}
				{#if v.security === 'none' || v.skip_verify}
					<Notice
						tone="warning"
						message={v.security === 'none' ? t('identity.plain_warning') : t('identity.skip_verify_warning')}
					/>
				{/if}
			{/snippet}
			{@render toggle('enabled', 'ldap-enabled', t('identity.ldap_enabled'), t('identity.ldap_enabled_help'))}
			{@render text('host', 'ldap-host', t('identity.host'), t('identity.host_help'), { mono: true })}
			<SettingRow
				id="ldap-security"
				label={t('identity.security')}
				help={t('identity.security_help')}
				keyName="ldap.security"
				changed={draft.isChanged('security')}
			>
				{#snippet control(f)}
					<Select
						id={f.id}
						describedby={f.describedby}
						options={SECURITY}
						disabled={!canEdit}
						value={v.security}
						onchange={(e) =>
							setSecurity((e.currentTarget as HTMLSelectElement).value as DirectoryValues['security'])}
					/>
				{/snippet}
			</SettingRow>
			{@render text('port', 'ldap-port', t('identity.port'), t('identity.port_help'), { number: true })}
			{@render toggle(
				'skip_verify',
				'ldap-skip-verify',
				t('identity.skip_verify'),
				t('identity.skip_verify_help')
			)}
			<SettingRow
				id="ldap-ca"
				label={t('identity.ca_certificate')}
				help={t('identity.ca_certificate_help')}
				keyName="ldap.ca_certificate"
				changed={draft.isChanged('ca_certificate')}
			>
				{#snippet control(f)}
					<Textarea
						id={f.id}
						describedby={f.describedby}
						class="mono"
						rows={4}
						spellcheck={false}
						disabled={!canEdit}
						value={v.ca_certificate}
						oninput={(e) => draft.set('ca_certificate', (e.currentTarget as HTMLTextAreaElement).value)}
					/>
				{/snippet}
			</SettingRow>
			{@render text('timeout_seconds', 'ldap-timeout', t('identity.timeout'), t('identity.timeout_help'), {
				number: true
			})}
			<SettingRow
				id="ldap-networks"
				label={t('identity.allowed_networks')}
				help={t('identity.allowed_networks_hint')}
				keyName="ldap.allowed_networks"
				changed={draft.isChanged('allowed_networks')}
				error={problem('allowed_networks')}
			>
				{#snippet control(f)}
					<ListEditor
						id={f.id}
						describedby={f.describedby}
						items={v.allowed_networks}
						disabled={!canEdit}
						onchange={(items) => draft.set('allowed_networks', items)}
						itemLabel={(n) => t('identity.network_n', { n: formatNumber(n) })}
						check={(s) => (networkProblem(s) ? t(networkProblem(s)) : '')}
						addLabel={t('identity.network_add')}
					/>
				{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="ldap-search"
			title={t('identity.ldap_search')}
			description={t('identity.ldap_search_desc')}
			consequence={t('identity.applies_next_sign_in')}
		>
			{@render text('bind_dn', 'ldap-bind-dn', t('identity.bind_dn'), t('identity.bind_dn_help'), {
				mono: true
			})}
			{@render text(
				'bind_password',
				'ldap-bind-password',
				t('identity.bind_password'),
				current.bind_password_set ? t('identity.bind_password_set_help') : t('identity.bind_password_help'),
				{ password: true }
			)}
			{@render text('base_dn', 'ldap-base-dn', t('identity.base_dn'), t('identity.base_dn_help'), {
				mono: true
			})}
			{@render text(
				'user_filter',
				'ldap-user-filter',
				t('identity.user_filter'),
				t('identity.user_filter_help'),
				{ mono: true }
			)}
			{@render text(
				'attr_username',
				'ldap-attr-username',
				t('identity.attr_username'),
				t('identity.attr_username_help'),
				{ mono: true }
			)}
			{@render text('attr_email', 'ldap-attr-email', t('identity.attr_email'), t('identity.attr_help'), {
				mono: true
			})}
			{@render text('attr_name', 'ldap-attr-name', t('identity.attr_name'), t('identity.attr_help'), {
				mono: true
			})}
			{@render text(
				'direct_bind_dn',
				'ldap-direct-bind',
				t('identity.direct_bind_dn'),
				t('identity.direct_bind_dn_help'),
				{ mono: true }
			)}
		</SettingsGroup>

		<SettingsGroup
			id="ldap-accounts"
			title={t('identity.ldap_accounts')}
			description={t('identity.roles_note')}
			consequence={t('identity.applies_next_sign_in')}
		>
			{@render toggle(
				'auto_create',
				'ldap-auto-create',
				t('identity.auto_create'),
				t('identity.auto_create_help')
			)}
			<SettingRow
				id="ldap-default-department"
				label={t('identity.default_department')}
				help={t('identity.default_department_help')}
				keyName="ldap.default_department_id"
				changed={draft.isChanged('default_department_id')}
			>
				{#snippet control(f)}
					<Select
						id={f.id}
						describedby={f.describedby}
						options={choices.departmentOptions}
						disabled={!canEdit}
						value={v.default_department_id}
						onchange={(e) => draft.set('default_department_id', (e.currentTarget as HTMLSelectElement).value)}
					/>
				{/snippet}
			</SettingRow>
			<SettingRow
				id="ldap-default-role"
				label={t('identity.default_role')}
				help={t('identity.default_role_hint')}
				keyName="ldap.default_role"
				changed={draft.isChanged('default_role')}
			>
				{#snippet control(f)}
					<Select
						id={f.id}
						describedby={f.describedby}
						options={choices.defaultRoles}
						disabled={!canEdit}
						value={v.default_role}
						onchange={(e) => draft.set('default_role', (e.currentTarget as HTMLSelectElement).value)}
					/>
				{/snippet}
			</SettingRow>
			{@render text(
				'group_base_dn',
				'ldap-group-base',
				t('identity.group_base_dn'),
				t('identity.group_base_dn_help'),
				{ mono: true }
			)}
			{@render text(
				'group_filter',
				'ldap-group-filter',
				t('identity.group_filter'),
				t('identity.group_filter_help'),
				{ mono: true }
			)}
			{@render text(
				'attr_group_name',
				'ldap-attr-group',
				t('identity.attr_group_name'),
				t('identity.attr_help'),
				{ mono: true }
			)}
			<SettingRow
				id="ldap-group-map"
				label={t('identity.group_map')}
				help={t('identity.ldap_group_map_hint')}
				keyName="ldap.group_map"
				group
				changed={draft.isChanged('group_map')}
			>
				{#snippet control(f)}
					<GroupMapEditor
						id={f.id}
						describedby={f.describedby}
						rows={v.group_map}
						roles={choices.roles}
						departments={choices.departmentOptions}
						systemRoles={choices.systemRoles}
						disabled={!canEdit}
						onchange={(rows) => draft.set('group_map', rows)}
					/>
				{/snippet}
			</SettingRow>
			<p class="linked">
				{tn('identity.linked_one', 'identity.linked_other', current.linked_accounts)}
			</p>
		</SettingsGroup>
		{#snippet bar()}{#if canEdit}<ChangesBar {draft} onsave={save} />{/if}{/snippet}
	</SettingsBody>
	<StepUpHost />
{/if}

<style>
	.test {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-2);
	}
	.test-label {
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.test-result {
		margin-block-end: var(--space-2);
		overflow-wrap: anywhere;
	}
	.linked {
		margin: var(--space-3) var(--row-pad-x, 0) 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	@media (pointer: coarse) {
		.test :global(.btn),
		.test :global(input) {
			min-height: 44px;
		}
	}
</style>
