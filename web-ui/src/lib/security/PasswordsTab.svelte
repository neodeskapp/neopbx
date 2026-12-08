<!--
  Security › Passwords (server.config): the rules a new password of a
  local account must meet (GET and PUT /api/security/password-policy), and
  the accounts whose password broke them at their last sign-in
  (GET /api/security/weak-passwords). One save for the rules; it asks for
  the password again. Admins send such an account a password link from
  Users.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		getPasswordPolicy,
		listWeakPasswords,
		savePasswordPolicy,
		type PasswordPolicy,
		type WeakPassword
	} from '#lib/api/security.ts';
	import { formatWords } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { withStepUp } from '#lib/people/step-up.svelte.ts';
	import Input from '#lib/ui/Input.svelte';
	import States from '#lib/ui/States.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import ChangesBar from '#lib/ui/settings/ChangesBar.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { SettingsDraft, saveAndConfirm } from '#lib/ui/settings/draft.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { REASON_KEY } from './security.ts';

	interface PolicyValues extends PasswordPolicy {
		[field: string]: unknown;
	}
	const fallback: PolicyValues = {
		min_length: 8,
		require_mixed_case: false,
		require_digit: false,
		require_symbol: false,
		refuse_common: false,
		refuse_username: false
	};
	const draft = new SettingsDraft<PolicyValues>(
		{ ...fallback },
		{
			min_length: { label: t('security.min_length') },
			require_mixed_case: { label: t('security.require_mixed_case') },
			require_digit: { label: t('security.require_digit') },
			require_symbol: { label: t('security.require_symbol') },
			refuse_common: { label: t('security.refuse_common') },
			refuse_username: { label: t('security.refuse_username') }
		}
	);
	$effect(() => draft.track());

	let current = $state.raw<PasswordPolicy | null>(null);
	let error = $state<string | null>(null);
	let weak = $state.raw<WeakPassword[]>([]);
	let weakLoading = $state(true);
	let weakError = $state<string | null>(null);

	async function load() {
		try {
			current = await getPasswordPolicy();
			draft.load({ ...current });
			error = null;
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('security.policy_failed');
		}
	}

	async function loadWeak() {
		weakLoading = true;
		try {
			weak = (await listWeakPasswords()).items;
			weakError = null;
		} catch (err) {
			weakError = err instanceof ApiError && err.status === 403 ? err.message : t('security.weak_failed');
		} finally {
			weakLoading = false;
		}
	}

	$effect(() => {
		untrack(() => {
			void load();
			void loadWeak();
		});
	});

	async function save() {
		await saveAndConfirm(draft, async () => {
			const v = draft.values;
			const body: PasswordPolicy = {
				min_length: Math.round(Number(v.min_length)),
				require_mixed_case: v.require_mixed_case,
				require_digit: v.require_digit,
				require_symbol: v.require_symbol,
				refuse_common: v.refuse_common,
				refuse_username: v.refuse_username
			};
			current = await withStepUp(() => savePasswordPolicy(body));
			draft.load({ ...current });
		});
	}

	type Flag = 'require_mixed_case' | 'require_digit' | 'require_symbol' | 'refuse_common' | 'refuse_username';
	const flags: { field: Flag; id: string; label: string; help: string }[] = [
		{
			field: 'require_mixed_case',
			id: 'require-mixed-case',
			label: 'security.require_mixed_case',
			help: 'security.require_mixed_case_help'
		},
		{
			field: 'require_digit',
			id: 'require-digit',
			label: 'security.require_digit',
			help: 'security.require_digit_help'
		},
		{
			field: 'require_symbol',
			id: 'require-symbol',
			label: 'security.require_symbol',
			help: 'security.require_symbol_help'
		},
		{
			field: 'refuse_common',
			id: 'refuse-common',
			label: 'security.refuse_common',
			help: 'security.refuse_common_help'
		},
		{
			field: 'refuse_username',
			id: 'refuse-username',
			label: 'security.refuse_username',
			help: 'security.refuse_username_help'
		}
	];

	const columns = $derived<Column<WeakPassword>[]>([
		{ id: 'account', label: t('security.col_account'), cell: accountCell, primary: true, minWidth: '12rem' },
		{ id: 'reasons', label: t('security.col_reasons'), cell: reasonsCell, minWidth: '12rem' },
		{ id: 'flagged', label: t('security.col_flagged'), cell: flaggedCell, class: 'col-nowrap' }
	]);
</script>

{#snippet accountCell(w: WeakPassword)}
	<a href={link(`/admin/people/users/${encodeURIComponent(w.account_id)}`)}>{w.name || w.username}</a>
	{#if w.name}<span class="cell-sub">{w.username}</span>{/if}
{/snippet}
{#snippet reasonsCell(w: WeakPassword)}{formatWords(w.reasons.map((r) => t(REASON_KEY[r] ?? r)))}{/snippet}
{#snippet flaggedCell(w: WeakPassword)}<Time value={w.flagged_at} kind="dateTime" />{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !current}
	<States kind="loading" />
{:else}
	<SettingsBody>
		<SettingsGroup
			id="password-policy"
			title={t('security.policy_title')}
			description={t('security.policy_desc')}
			consequence={t('security.policy_effect')}
		>
			<SettingRow
				id="min-length"
				label={t('security.min_length')}
				help={t('security.min_length_help')}
				changed={draft.isChanged('min_length')}
			>
				{#snippet control(f)}
					<Input
						id={f.id}
						describedby={f.describedby}
						type="number"
						width="short"
						min={8}
						max={128}
						value={draft.values.min_length}
						oninput={(e) => draft.set('min_length', Number(e.currentTarget.value))}
					/>
				{/snippet}
			</SettingRow>
			{#each flags as flag (flag.field)}
				<SettingRow
					id={flag.id}
					label={t(flag.label)}
					help={t(flag.help)}
					checked={draft.values[flag.field]}
					onchange={(on) => draft.set(flag.field, on)}
					changed={draft.isChanged(flag.field)}
				/>
			{/each}
		</SettingsGroup>

		<SettingsGroup id="weak-passwords" title={t('security.weak_title')} description={t('security.weak_desc')}>
			<div class="group-body weak-table">
				<Table
					rows={weak}
					{columns}
					key={(w) => w.account_id}
					label={t('security.weak_title')}
					loading={weakLoading && !weak.length}
					loadingText={t('security.weak_loading')}
					error={weakError}
					onretry={() => void loadWeak()}
					emptyText={t('security.weak_empty')}
				/>
			</div>
		</SettingsGroup>
		{#snippet bar()}<ChangesBar {draft} onsave={save} />{/snippet}
	</SettingsBody>
	<StepUpHost />
{/if}

<style>
	.group-body {
		padding-inline: var(--row-pad-x);
	}
	.weak-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.weak-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
