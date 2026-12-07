<!--
  System › Standby server (docs/failover.md): whether this server is the
  active one or a standby, what the standby knows (its newest checked
  backup, the active server's state) and its settings. A system admin may
  look; changing it and taking over need backup.restore (the owner by
  default) and a step-up, because the passphrase opens backups with keys.
  Take over (confirmed) restores the newest backup and restarts.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { listBackupTargets } from '#lib/api/backups.ts';
	import { ROLES, getStandby, saveStandby, syncStandby, takeOver, type Standby } from '#lib/api/system.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import { ACTIVE_KEY, ACTIVE_TONE, standbySummary } from '#lib/system/system.ts';
	import Button from '#lib/ui/Button.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Switch from '#lib/ui/Switch.svelte';
	import Time from '#lib/ui/Time.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';

	let current = $state.raw<Standby | null>(null);
	let error = $state<string | null>(null);
	const writable = $derived(canWrite('backup.restore'));
	// Examples of a value, not text: the same in every language
	const URL_EXAMPLE = 'https://pbx.example.com';
	const HOOK_EXAMPLE = '/usr/local/bin/move-address';
	const ROLE_KEY: Record<(typeof ROLES)[number], string> = {
		active: 'system.standby.role_active',
		standby: 'system.standby.role_standby'
	};

	let values = $state({
		role: 'active' as (typeof ROLES)[number],
		active_url: '',
		target_id: '',
		sync_minutes: 15,
		probe_seconds: 30,
		failures_to_take_over: 6,
		auto_take_over: false,
		hook: '',
		passphrase: ''
	});
	let targets = $state.raw<{ value: string; label: string }[]>([]);

	function fill(s: Standby) {
		current = s;
		values = { ...values, ...s, passphrase: '' };
	}

	async function load() {
		try {
			fill(await getStandby());
			error = null;
		} catch (err) {
			error = failureText(err, t('system.load_failed'));
		}
	}
	$effect(() => {
		untrack(() => {
			void load();
			listBackupTargets().then(
				(p) => (targets = p.items.map((x) => ({ value: x.id, label: x.name }))),
				() => (targets = [])
			);
		});
	});

	const said = $derived(current ? standbySummary(current) : null);
	const urlError = $derived(
		values.role === 'standby' && !/^https?:\/\/[^\s/]+/.test(values.active_url)
			? t('system.standby.url_invalid')
			: undefined
	);
	const targetError = $derived(
		values.role === 'standby' && !values.target_id ? t('system.standby.target_needed') : undefined
	);

	let busy = $state<'' | 'save' | 'sync' | 'take'>('');
	let line = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({ message: '', tone: 'neutral' });
	let actionLine = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({
		message: '',
		tone: 'neutral'
	});

	async function save(e: SubmitEvent) {
		e.preventDefault();
		if (urlError || targetError) return;
		busy = 'save';
		line = { message: '', tone: 'neutral' };
		try {
			const { passphrase, ...rest } = values;
			fill(await withStepUp(() => saveStandby(passphrase ? { ...rest, passphrase } : rest)));
			line = { message: t('system.saved'), tone: 'ok' };
		} catch (err) {
			const text = failureText(err, t('system.save_failed'));
			if (text) line = { message: text, tone: 'error' };
		} finally {
			busy = '';
		}
	}

	async function sync() {
		busy = 'sync';
		actionLine = { message: '', tone: 'neutral' };
		try {
			fill(await syncStandby());
			actionLine = { message: t('system.standby.synced'), tone: 'ok' };
		} catch (err) {
			actionLine = { message: failureText(err, t('system.standby.sync_failed')) ?? '', tone: 'error' };
		} finally {
			busy = '';
		}
	}

	async function take() {
		const ok = await confirm({
			title: t('system.standby.take_over_title'),
			message: t('system.standby.take_over_message'),
			confirmLabel: t('system.standby.take_over_confirm'),
			danger: true
		});
		if (!ok) return;
		busy = 'take';
		try {
			fill(await withStepUp(() => takeOver()));
			actionLine = { message: t('system.standby.taking_over'), tone: 'ok' };
		} catch (err) {
			const text = failureText(err, t('system.standby.take_over_failed'));
			if (text) actionLine = { message: text, tone: 'error' };
		} finally {
			busy = '';
		}
	}
</script>

{#snippet active()}<Status
		tone={ACTIVE_TONE[current?.state.active ?? 'unknown']}
		label={t(ACTIVE_KEY[current?.state.active ?? 'unknown'])}
	/>{/snippet}
{#snippet probed()}<Time value={current?.state.probed_at} empty={t('system.never')} />{/snippet}
{#snippet synced()}<Time value={current?.state.synced_at} empty={t('system.never')} />{/snippet}
{#snippet backupMade()}<Time value={current?.state.backup_created_at} empty={t('system.none')} />{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !current}
	<States kind="loading" />
{:else}
	<section class="section" aria-labelledby="standby-title">
		<h2 id="standby-title">{t('system.standby.title')}</h2>
		<p class="note">{t('system.standby.desc')}</p>
		{#if said}<p class="summary"><Status tone={said.tone} label={t(said.key, said.vars)} /></p>{/if}
		{#if current.role === 'standby' || current.running}
			<Facts
				label={t('system.standby.state_title')}
				items={[
					{ label: t('system.standby.active_server'), value: active },
					{ label: t('system.standby.last_check'), value: probed },
					{ label: t('system.standby.newest_backup'), value: backupMade },
					{
						label: t('system.standby.backup_version'),
						value: current.state.backup_version,
						empty: t('system.none')
					},
					{ label: t('system.standby.last_sync'), value: synced },
					{ label: t('system.standby.sync_error'), value: current.state.sync_error, empty: t('system.none') }
				]}
			/>
			<div class="actions">
				<Button icon="sync" busy={busy === 'sync'} onclick={() => void sync()}
					>{t('system.standby.sync')}</Button
				>
				<FormStatus message={actionLine.message} tone={actionLine.tone} />
			</div>
		{/if}
	</section>

	<section class="section" aria-labelledby="standby-settings-title">
		<h2 id="standby-settings-title">{t('system.standby.settings_title')}</h2>
		<ReadOnlyHint writes={['backup.restore']} />
		{#if targets.length === 0}
			<Notice>
				{t('system.standby.no_targets')}
				<a href={link('/admin/settings/backup')}>{t('system.standby.no_targets_link')}</a>
			</Notice>
		{/if}
		<form class="form" onsubmit={save} novalidate>
			<Field
				label={t('system.standby.role')}
				hint={t('system.standby.role_hint')}
				effect={t('system.standby.role_effect')}
				effectTone="restart"
			>
				{#snippet children(f)}<Select
						id={f.id}
						describedby={f.describedby}
						options={ROLES.map((r) => ({ value: r, label: t(ROLE_KEY[r]) }))}
						disabled={!writable}
						bind:value={values.role}
					/>{/snippet}
			</Field>
			{#if values.role === 'standby'}
				<Field
					label={t('system.standby.active_url')}
					hint={t('system.standby.active_url_hint')}
					error={urlError}
				>
					{#snippet children(f)}<Input
							{...f}
							type="url"
							spellcheck={false}
							placeholder={URL_EXAMPLE}
							disabled={!writable}
							bind:value={values.active_url}
						/>{/snippet}
				</Field>
				<Field label={t('system.standby.target')} hint={t('system.standby.target_hint')} error={targetError}>
					{#snippet children(f)}<Select
							id={f.id}
							describedby={f.describedby}
							options={[{ value: '', label: t('system.standby.target_choose') }, ...targets]}
							disabled={!writable}
							bind:value={values.target_id}
						/>{/snippet}
				</Field>
				<Field
					label={t('system.standby.passphrase')}
					hint={current.passphrase_set
						? t('system.standby.passphrase_stored')
						: t('system.standby.passphrase_hint')}
				>
					{#snippet children(f)}<Input
							{...f}
							type="password"
							autocomplete="new-password"
							disabled={!writable}
							bind:value={values.passphrase}
						/>{/snippet}
				</Field>
				<Field
					label={t('system.standby.sync_minutes')}
					hint={t('system.standby.sync_minutes_hint')}
					width="short"
				>
					{#snippet children(f)}<Input
							{...f}
							type="number"
							min={5}
							max={1440}
							disabled={!writable}
							value={values.sync_minutes}
							oninput={(e) => (values.sync_minutes = Number(e.currentTarget.value))}
						/>{/snippet}
				</Field>
				<Field
					label={t('system.standby.probe_seconds')}
					hint={t('system.standby.probe_seconds_hint')}
					width="short"
				>
					{#snippet children(f)}<Input
							{...f}
							type="number"
							min={10}
							max={600}
							disabled={!writable}
							value={values.probe_seconds}
							oninput={(e) => (values.probe_seconds = Number(e.currentTarget.value))}
						/>{/snippet}
				</Field>
				<Field label={t('system.standby.failures')} hint={t('system.standby.failures_hint')} width="short">
					{#snippet children(f)}<Input
							{...f}
							type="number"
							min={2}
							max={100}
							disabled={!writable}
							value={values.failures_to_take_over}
							oninput={(e) => (values.failures_to_take_over = Number(e.currentTarget.value))}
						/>{/snippet}
				</Field>
				<Switch
					label={t('system.standby.auto')}
					hint={t('system.standby.auto_hint')}
					disabled={!writable}
					bind:checked={values.auto_take_over}
				/>
				<Field label={t('system.standby.hook')} hint={t('system.standby.hook_hint')}>
					{#snippet children(f)}<Input
							{...f}
							spellcheck={false}
							placeholder={HOOK_EXAMPLE}
							disabled={!writable}
							bind:value={values.hook}
						/>{/snippet}
				</Field>
			{/if}
			{#if writable}
				<div class="actions">
					<Button variant="primary" type="submit" busy={busy === 'save'}>{t('system.save')}</Button>
					<FormStatus message={line.message} tone={line.tone} />
				</div>
			{/if}
		</form>
	</section>

	{#if writable && current.role === 'standby'}
		<section class="section danger-zone" aria-labelledby="standby-take-title">
			<h2 id="standby-take-title">{t('system.standby.take_over_section')}</h2>
			<p class="note">{t('system.standby.take_over_desc')}</p>
			<div class="actions">
				<Button
					variant="danger-quiet"
					busy={busy === 'take'}
					disabled={!current.state.backup_id}
					onclick={() => void take()}>{t('system.standby.take_over')}</Button
				>
			</div>
		</section>
	{/if}
{/if}

<style>
	.section {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.note {
		margin: 0;
		color: var(--text-muted);
		max-width: var(--measure);
	}
	.summary {
		margin: 0;
	}
	.form {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
		max-width: var(--measure);
	}
	.actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		align-items: center;
	}
</style>
