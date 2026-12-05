<!--
  Settings › Sign-in (server.config): sessions, the lockout after wrong
  passwords, the mandatory second factor, the sign-in with a passkey alone
  and the network allow list
  (GET and PATCH /api/settings/accounts, docs/accounts.md "Sessions").
  The page shows times in minutes, hours and days; the server keeps
  seconds. One save for the tab; it asks for the password again
  (step-up), and the values apply within seconds. A saved value wins over
  the server's environment variable. An allow list without this browser's
  own address is refused, so nobody locks themselves out.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		getAccountSettings,
		saveAccountSettings,
		type AccountSettings,
		type AccountSettingsChange
	} from '#lib/api/accountSettings.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { withStepUp } from '#lib/people/step-up.svelte.ts';
	import Input from '#lib/ui/Input.svelte';
	import States from '#lib/ui/States.svelte';
	import ChangesBar from '#lib/ui/settings/ChangesBar.svelte';
	import ListEditor from '#lib/ui/settings/ListEditor.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { SettingsDraft, saveAndConfirm } from '#lib/ui/settings/draft.svelte.ts';
	import { toSettings, toValues, type NumberField, type SignInValues } from './signin.ts';

	const draft = new SettingsDraft<SignInValues>(toValues(null), {
		idle_minutes: {
			label: t('settings.idle'),
			format: (v) => tn('settings.minutes_one', 'settings.minutes_other', Number(v))
		},
		max_age_hours: {
			label: t('settings.max_age'),
			format: (v) => tn('settings.hours_one', 'settings.hours_other', Number(v))
		},
		remember_days: {
			label: t('settings.remember'),
			format: (v) => tn('settings.days_one', 'settings.days_other', Number(v))
		},
		sessions_per_account: { label: t('settings.per_account') },
		login_max_failures: { label: t('settings.max_failures') },
		lockout_minutes: {
			label: t('settings.lockout'),
			format: (v) => tn('settings.minutes_one', 'settings.minutes_other', Number(v))
		},
		address_max_failures: { label: t('settings.address_failures') },
		require_second_factor: { label: t('settings.require_factor') },
		passkey_sign_in: { label: t('settings.passkey_sign_in') },
		console_allow_from: { label: t('settings.allow_from') }
	});
	$effect(() => draft.track());

	let current = $state.raw<AccountSettings | null>(null);
	let error = $state<string | null>(null);

	async function load() {
		try {
			current = await getAccountSettings();
			draft.load(toValues(current));
			error = null;
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('settings.load_failed');
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	async function save() {
		await saveAndConfirm(draft, async (changes) => {
			const body: AccountSettingsChange = toSettings(
				draft.values,
				changes.map((c) => c.field)
			);
			current = await withStepUp(() => saveAccountSettings(body));
			draft.load(toValues(current));
		});
	}

	const numberRow = (field: NumberField) => ({
		value: draft.values[field],
		set: (v: string) => draft.set(field, Number(v))
	});

	/** A single address or a network in CIDR form, IPv4 or IPv6 */
	function checkEntry(entry: string): string {
		return /^[0-9a-fA-F.:]+(\/\d{1,3})?$/.test(entry.trim()) ? '' : t('settings.allow_from_invalid');
	}
</script>

{#snippet number(
	field: NumberField,
	min: number,
	max: number,
	f: { id: string; describedby: string | undefined }
)}
	{@const row = numberRow(field)}
	<Input
		id={f.id}
		describedby={f.describedby}
		type="number"
		width="short"
		{min}
		{max}
		value={row.value}
		oninput={(e) => row.set(e.currentTarget.value)}
	/>
{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !current}
	<States kind="loading" />
{:else}
	<SettingsBody>
		<SettingsGroup
			id="sessions-group"
			title={t('settings.sessions')}
			description={t('settings.sessions_desc')}
			consequence={t('settings.applies_now')}
		>
			<SettingRow
				id="session-idle"
				label={t('settings.idle')}
				help={t('settings.idle_help')}
				keyName="NEOPBX_SESSION_IDLE_SECONDS"
				changed={draft.isChanged('idle_minutes')}
			>
				{#snippet control(f)}{@render number('idle_minutes', 0, 527040, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="session-max-age"
				label={t('settings.max_age')}
				help={t('settings.max_age_help')}
				keyName="NEOPBX_SESSION_MAX_SECONDS"
				changed={draft.isChanged('max_age_hours')}
			>
				{#snippet control(f)}{@render number('max_age_hours', 0, 8784, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="session-remember"
				label={t('settings.remember')}
				help={t('settings.remember_help')}
				keyName="NEOPBX_REMEMBER_ME_SECONDS"
				changed={draft.isChanged('remember_days')}
			>
				{#snippet control(f)}{@render number('remember_days', 1, 366, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="sessions-per-account"
				label={t('settings.per_account')}
				help={t('settings.per_account_help')}
				keyName="NEOPBX_SESSIONS_PER_ACCOUNT"
				changed={draft.isChanged('sessions_per_account')}
			>
				{#snippet control(f)}{@render number('sessions_per_account', 1, 1000, f)}{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="lockout-group"
			title={t('settings.lockout_title')}
			description={t('settings.lockout_desc')}
			consequence={t('settings.applies_now')}
		>
			<SettingRow
				id="login-max-failures"
				label={t('settings.max_failures')}
				help={t('settings.max_failures_help')}
				keyName="NEOPBX_LOGIN_MAX_FAILURES"
				changed={draft.isChanged('login_max_failures')}
			>
				{#snippet control(f)}{@render number('login_max_failures', 1, 1000, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="login-lockout"
				label={t('settings.lockout')}
				help={t('settings.lockout_help')}
				keyName="NEOPBX_LOGIN_LOCKOUT_SECONDS"
				changed={draft.isChanged('lockout_minutes')}
			>
				{#snippet control(f)}{@render number('lockout_minutes', 1, 1440, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="address-max-failures"
				label={t('settings.address_failures')}
				help={t('settings.address_failures_help')}
				keyName="NEOPBX_ADDRESS_MAX_FAILURES"
				changed={draft.isChanged('address_max_failures')}
			>
				{#snippet control(f)}{@render number('address_max_failures', 1, 100000, f)}{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="factor-group"
			title={t('settings.factor_title')}
			description={t('settings.factor_desc')}
			consequence={t('settings.factor_consequence')}
		>
			<SettingRow
				id="require-second-factor"
				label={t('settings.require_factor')}
				help={t('settings.require_factor_help')}
				keyName="auth.require_second_factor"
				checked={draft.values.require_second_factor}
				changed={draft.isChanged('require_second_factor')}
				onchange={(on) => draft.set('require_second_factor', on)}
			/>
			<SettingRow
				id="passkey-sign-in"
				label={t('settings.passkey_sign_in')}
				help={t('settings.passkey_sign_in_help')}
				keyName="auth.passkey_sign_in"
				checked={draft.values.passkey_sign_in}
				changed={draft.isChanged('passkey_sign_in')}
				onchange={(on) => draft.set('passkey_sign_in', on)}
			/>
		</SettingsGroup>

		<SettingsGroup
			id="network-group"
			title={t('settings.network_title')}
			description={t('settings.network_desc')}
			consequence={t('settings.applies_now')}
		>
			<SettingRow
				id="console-allow-from"
				label={t('settings.allow_from')}
				help={t('settings.allow_from_help', { address: current.your_address })}
				keyName="console.allow_from"
				changed={draft.isChanged('console_allow_from')}
			>
				{#snippet control(f)}
					<ListEditor
						id={f.id}
						describedby={f.describedby}
						items={draft.values.console_allow_from}
						onchange={(items) => draft.set('console_allow_from', items)}
						itemLabel={(n) => t('settings.allow_from_entry', { n: formatNumber(n) })}
						check={checkEntry}
						addLabel={t('settings.allow_from_add')}
						quick={current?.your_address
							? [{ value: current.your_address, label: t('settings.allow_from_mine') }]
							: []}
					/>
				{/snippet}
			</SettingRow>
		</SettingsGroup>
		{#snippet bar()}<ChangesBar {draft} onsave={save} />{/snippet}
	</SettingsBody>
	<StepUpHost />
{/if}
