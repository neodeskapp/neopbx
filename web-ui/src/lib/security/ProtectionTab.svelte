<!--
  Security › Automatic blocks (server.config): how many failed SIP
  requests and sign-ins from one address within a window block it, for
  how long, whether known addresses are spared, and the mails to the
  admins (GET and PATCH /api/security/settings). The page shows minutes;
  the server keeps seconds. One save; it asks for the password again and
  applies right away.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { getSecuritySettings, saveSecuritySettings, type SecuritySettings } from '#lib/api/security.ts';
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
	import { toProtectionChange, toProtectionValues, type ProtectionValues } from './security.ts';

	const mins = (v: unknown) => tn('settings.minutes_one', 'settings.minutes_other', Number(v));
	const draft = new SettingsDraft<ProtectionValues>(toProtectionValues(null), {
		sip_password_failures: { label: t('security.sip_password_failures') },
		sip_unknown_users: { label: t('security.sip_unknown_users') },
		sip_bad_requests: { label: t('security.sip_bad_requests') },
		sip_window_minutes: { label: t('security.window'), format: mins },
		sip_block_minutes: { label: t('security.block_time'), format: mins },
		web_failures: { label: t('security.web_failures') },
		web_window_minutes: { label: t('security.window'), format: mins },
		web_block_minutes: { label: t('security.block_time'), format: mins },
		trust_known_addresses: { label: t('security.trust_known') },
		notify_mail: { label: t('security.notify_mail') },
		notify_interval_minutes: { label: t('security.notify_interval'), format: mins },
		notify_to: { label: t('security.notify_to') }
	});
	$effect(() => draft.track());

	let current = $state.raw<SecuritySettings | null>(null);
	let error = $state<string | null>(null);

	async function load() {
		try {
			current = await getSecuritySettings();
			draft.load(toProtectionValues(current));
			error = null;
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('security.settings_failed');
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	async function save() {
		await saveAndConfirm(draft, async (changes) => {
			const body = toProtectionChange(
				draft.values,
				changes.map((c) => c.field)
			);
			current = await withStepUp(() => saveSecuritySettings(body));
			draft.load(toProtectionValues(current));
		});
	}

	type NumberField =
		| 'sip_password_failures'
		| 'sip_unknown_users'
		| 'sip_bad_requests'
		| 'sip_window_minutes'
		| 'sip_block_minutes'
		| 'web_failures'
		| 'web_window_minutes'
		| 'web_block_minutes'
		| 'notify_interval_minutes';

	function checkMail(entry: string): string {
		return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(entry.trim()) ? '' : t('security.notify_to_invalid');
	}
</script>

{#snippet number(
	field: NumberField,
	min: number,
	max: number,
	f: { id: string; describedby: string | undefined }
)}
	<Input
		id={f.id}
		describedby={f.describedby}
		type="number"
		width="short"
		{min}
		{max}
		value={draft.values[field]}
		oninput={(e) => draft.set(field, Number(e.currentTarget.value))}
	/>
{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !current}
	<States kind="loading" />
{:else}
	<SettingsBody>
		<SettingsGroup
			id="sip-protection"
			title={t('security.sip_title')}
			description={t('security.sip_desc')}
			consequence={t('settings.applies_now')}
		>
			<SettingRow
				id="sip-password-failures"
				label={t('security.sip_password_failures')}
				help={t('security.threshold_help')}
				changed={draft.isChanged('sip_password_failures')}
			>
				{#snippet control(f)}{@render number('sip_password_failures', 0, 100000, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="sip-unknown-users"
				label={t('security.sip_unknown_users')}
				help={t('security.threshold_help')}
				changed={draft.isChanged('sip_unknown_users')}
			>
				{#snippet control(f)}{@render number('sip_unknown_users', 0, 100000, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="sip-bad-requests"
				label={t('security.sip_bad_requests')}
				help={t('security.threshold_help')}
				changed={draft.isChanged('sip_bad_requests')}
			>
				{#snippet control(f)}{@render number('sip_bad_requests', 0, 100000, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="sip-window"
				label={t('security.window')}
				help={t('security.window_help')}
				changed={draft.isChanged('sip_window_minutes')}
			>
				{#snippet control(f)}{@render number('sip_window_minutes', 1, 10080, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="sip-block"
				label={t('security.block_time')}
				help={t('security.block_help')}
				changed={draft.isChanged('sip_block_minutes')}
			>
				{#snippet control(f)}{@render number('sip_block_minutes', 0, 527040, f)}{/snippet}
			</SettingRow>
		</SettingsGroup>

		<SettingsGroup
			id="web-protection"
			title={t('security.web_title')}
			description={t('security.web_desc')}
			consequence={t('settings.applies_now')}
		>
			<SettingRow
				id="web-failures"
				label={t('security.web_failures')}
				help={t('security.threshold_help')}
				changed={draft.isChanged('web_failures')}
			>
				{#snippet control(f)}{@render number('web_failures', 0, 100000, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="web-window"
				label={t('security.window')}
				help={t('security.window_help')}
				changed={draft.isChanged('web_window_minutes')}
			>
				{#snippet control(f)}{@render number('web_window_minutes', 1, 10080, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="web-block"
				label={t('security.block_time')}
				help={t('security.block_help')}
				changed={draft.isChanged('web_block_minutes')}
			>
				{#snippet control(f)}{@render number('web_block_minutes', 0, 527040, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="trust-known"
				label={t('security.trust_known')}
				help={t('security.trust_known_help')}
				checked={draft.values.trust_known_addresses}
				onchange={(on) => draft.set('trust_known_addresses', on)}
				changed={draft.isChanged('trust_known_addresses')}
			/>
		</SettingsGroup>

		<SettingsGroup
			id="security-notices"
			title={t('security.notify_title')}
			description={t('security.notify_desc')}
			consequence={t('settings.applies_now')}
		>
			<SettingRow
				id="notify-mail"
				label={t('security.notify_mail')}
				help={t('security.notify_mail_help')}
				checked={draft.values.notify_mail}
				onchange={(on) => draft.set('notify_mail', on)}
				changed={draft.isChanged('notify_mail')}
			/>
			<SettingRow
				id="notify-interval"
				label={t('security.notify_interval')}
				help={t('security.notify_interval_help')}
				changed={draft.isChanged('notify_interval_minutes')}
			>
				{#snippet control(f)}{@render number('notify_interval_minutes', 1, 527040, f)}{/snippet}
			</SettingRow>
			<SettingRow
				id="notify-to"
				label={t('security.notify_to')}
				help={t('security.notify_to_help')}
				changed={draft.isChanged('notify_to')}
			>
				{#snippet control(f)}
					<ListEditor
						id={f.id}
						describedby={f.describedby}
						items={draft.values.notify_to}
						onchange={(items) => draft.set('notify_to', items)}
						itemLabel={(n) => t('security.notify_to_entry', { n: formatNumber(n) })}
						check={checkMail}
						addLabel={t('security.notify_to_add')}
						inputmode="email"
					/>
				{/snippet}
			</SettingRow>
		</SettingsGroup>
		{#snippet bar()}<ChangesBar {draft} onsave={save} />{/snippet}
	</SettingsBody>
	<StepUpHost />
{/if}
