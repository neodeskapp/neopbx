<script lang="ts">
	import { getPushRelay, MODES, savePushRelay, type Mode, type Relay } from '#lib/api/mobile-push.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import SettingRow from '#lib/ui/settings/SettingRow.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';

	const labels = {
		default: 'mobile_push.default',
		off: 'common.off',
		own: 'mobile_push.own'
	} as const;
	const options = $derived(MODES.map((value) => ({ value, label: t(labels[value]) })));
	const writable = $derived(canWrite('server.config'));
	let config = $state.raw<Relay | null>(null);
	let mode = $state<Mode>('default');
	let url = $state('');
	let register = $state(false);
	let registrationKey = $state('');
	let saving = $state(false);
	let error = $state('');
	let feedback = $state('');
	let tone = $state<'ok' | 'error'>('ok');
	const changed = $derived(
		config && (mode !== config.mode || (mode === 'own' && url !== config.url) || (mode !== 'off' && register))
	);

	function reset(relay: Relay) {
		config = relay;
		mode = relay.mode;
		url = relay.url;
		register = false;
		registrationKey = '';
	}

	async function load() {
		error = '';
		try {
			reset(await getPushRelay());
		} catch (err) {
			error = failureText(err, t('settings.load_failed')) ?? '';
		}
	}

	async function save() {
		if (saving || !changed || !writable) return;
		saving = true;
		feedback = '';
		try {
			const enroll = mode !== 'off' && register;
			reset(
				await withStepUp(() =>
					savePushRelay({
						mode,
						...(mode === 'own' ? { url: url.trim() } : {}),
						...(enroll
							? {
									register: true,
									...(mode === 'own' && registrationKey ? { registration_key: registrationKey } : {})
								}
							: {})
					})
				)
			);
			tone = 'ok';
			feedback = t('mobile_push.saved');
		} catch (err) {
			tone = 'error';
			feedback = failureText(err, t('settings_ui.save_failed')) ?? '';
		} finally {
			saving = false;
		}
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
			help={mode === 'default' ? config.default_url : undefined}
		>
			{#snippet control(f)}
				<Select
					id={f.id}
					describedby={f.describedby}
					{options}
					value={mode}
					disabled={!writable || saving}
					onchange={(e) => {
						mode = e.currentTarget.value as Mode;
						registrationKey = '';
					}}
				/>
			{/snippet}
		</SettingRow>
		{#if mode === 'own'}
			<SettingRow id="mobile-push-url" label={t('mobile_push.url')}>
				{#snippet control(f)}
					<Input
						id={f.id}
						describedby={f.describedby}
						type="url"
						maxlength={1024}
						dir="ltr"
						value={url}
						disabled={!writable || saving}
						oninput={(e) => (url = e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
		{/if}
		{#if mode !== 'off' && writable}
			<SettingRow
				id="mobile-push-register"
				label={t('mobile_push.register')}
				checked={register}
				onchange={(on) => (register = on)}
			/>
		{/if}
		{#if register && mode === 'own' && writable}
			<SettingRow id="mobile-push-key" label={t('mobile_push.key')}>
				{#snippet control(f)}
					<Input
						id={f.id}
						describedby={f.describedby}
						type="password"
						autocomplete="off"
						value={registrationKey}
						disabled={saving}
						oninput={(e) => (registrationKey = e.currentTarget.value)}
					/>
				{/snippet}
			</SettingRow>
		{/if}
		{#if writable}
			<div class="form-actions">
				<Button
					busy={saving}
					disabled={!changed || (mode === 'own' && !url.trim())}
					onclick={() => void save()}>{t('mobile_push.save')}</Button
				>
				<FormStatus message={feedback} {tone} />
			</div>
		{/if}
	</SettingsGroup>
{/if}
