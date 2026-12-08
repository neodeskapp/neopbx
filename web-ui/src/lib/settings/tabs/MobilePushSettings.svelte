<!--
  Mobile push (Settings > Integrations and API, server.config): the relay
  that wakes the phone apps (GET and PUT /api/settings/push-relay), and
  registering this server there. It saves through the section's Save bar,
  asking for the password again (step-up).
-->
<script lang="ts">
	import { getPushRelay, MODES, savePushRelay, type Mode, type Relay } from '#lib/api/mobile-push.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import ChangesBar from '#lib/ui/settings/ChangesBar.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { SettingsDraft, saveAndConfirm } from '#lib/ui/settings/draft.svelte.ts';

	const labels = {
		default: 'mobile_push.default',
		off: 'common.off',
		own: 'mobile_push.own'
	} as const;
	const options = $derived(MODES.map((value) => ({ value, label: t(labels[value]) })));
	const writable = $derived(canWrite('server.config'));

	type Values = { mode: Mode; url: string; register: boolean; registration_key: string };
	const values = (relay: Relay | null): Values => ({
		mode: relay?.mode ?? 'default',
		url: relay?.url ?? '',
		register: false,
		registration_key: ''
	});
	const draft = new SettingsDraft<Values>(values(null), {
		mode: { label: t('mobile_push.relay'), format: (v) => t(labels[v as Mode] ?? String(v)) },
		url: { label: t('mobile_push.url') },
		register: { label: t('mobile_push.register') },
		registration_key: { label: t('mobile_push.key'), format: (v) => (v ? '••••' : t('settings_ui.empty')) }
	});
	$effect(() => draft.track());

	let config = $state.raw<Relay | null>(null);
	let error = $state('');
	const mode = $derived(draft.values.mode);
	const urlMissing = $derived(mode === 'own' && !draft.values.url.trim());

	async function load() {
		error = '';
		try {
			config = await getPushRelay();
			draft.load(values(config));
		} catch (err) {
			error = failureText(err, t('settings.load_failed')) ?? '';
		}
	}

	async function save() {
		if (!writable) return;
		if (urlMissing) return;
		const v = draft.values;
		await saveAndConfirm(draft, async () => {
			const enroll = v.mode !== 'off' && v.register;
			config = await withStepUp(() =>
				savePushRelay({
					mode: v.mode,
					...(v.mode === 'own' ? { url: v.url.trim() } : {}),
					...(enroll
						? {
								register: true,
								...(v.mode === 'own' && v.registration_key ? { registration_key: v.registration_key } : {})
							}
						: {})
				})
			);
		});
		if (config && !draft.dirty) draft.load(values(config));
	}

	$effect(() => {
		void load();
	});
</script>

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !config}
	<States kind="loading" />
{:else}
	<SettingsGroup
		id="mobile-push"
		title={t('mobile_push.title')}
		description={t('mobile_push.description')}
		consequence={t('settings.applies_now')}
		status={config.mode === 'off'
			? t('common.off')
			: t(config.server_id ? 'mobile_push.registered' : 'mobile_push.unregistered')}
	>
		<SettingRow
			id="mobile-push-mode"
			label={t('mobile_push.relay')}
			changed={draft.isChanged('mode')}
			help={mode === 'default' ? config.default_url : undefined}
		>
			{#snippet control(f)}
				<Select
					id={f.id}
					describedby={f.describedby}
					{options}
					value={mode}
					disabled={!writable || draft.busy}
					onchange={(e) => {
						draft.set('mode', e.currentTarget.value as Mode);
						draft.set('registration_key', '');
					}}
				/>
			{/snippet}
		</SettingRow>
		{#if mode === 'own'}
			<SettingRow
				id="mobile-push-url"
				label={t('mobile_push.url')}
				changed={draft.isChanged('url')}
				error={urlMissing ? t('api_errors.field_required') : undefined}
			>
				{#snippet control(f)}
					<Input
						id={f.id}
						describedby={f.describedby}
						type="url"
						maxlength={1024}
						dir="ltr"
						value={draft.values.url}
						disabled={!writable || draft.busy}
						oninput={(e) => draft.set('url', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
		{/if}
		{#if mode !== 'off' && writable}
			<SettingRow
				id="mobile-push-register"
				label={t('mobile_push.register')}
				checked={draft.values.register}
				changed={draft.isChanged('register')}
				onchange={(on) => draft.set('register', on)}
			/>
		{/if}
		{#if draft.values.register && mode === 'own' && writable}
			<SettingRow id="mobile-push-key" label={t('mobile_push.key')}>
				{#snippet control(f)}
					<Input
						id={f.id}
						describedby={f.describedby}
						type="password"
						autocomplete="off"
						value={draft.values.registration_key}
						disabled={draft.busy}
						oninput={(e) => draft.set('registration_key', e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
		{/if}
	</SettingsGroup>
	{#if writable}<ChangesBar {draft} onsave={save} />{/if}
{/if}
