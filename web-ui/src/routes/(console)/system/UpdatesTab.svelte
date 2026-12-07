<!--
  System › Updates (docs/updates.md): the running version, the last look
  for a release and what it found, and how a release gets installed here.
  A binary or native install installs from here after a confirmation (the
  server restarts, calls end); a Docker install and a binary the server may
  not replace show the command to run instead. The channel and the daily
  look are saved below.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		CHANNELS,
		cancelUpdate,
		checkUpdates,
		getUpdates,
		installUpdate,
		saveUpdateSettings,
		type UpdateStatus
	} from '#lib/api/system.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import { CHANNEL_KEY, KIND_KEY, OUTCOME_KEY, updateSummary } from '#lib/system/system.ts';
	import Button from '#lib/ui/Button.svelte';
	import CodeBlock from '#lib/ui/CodeBlock.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import Select from '#lib/ui/Select.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Switch from '#lib/ui/Switch.svelte';
	import Time from '#lib/ui/Time.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';

	let status = $state.raw<UpdateStatus | null>(null);
	let error = $state<string | null>(null);
	const writable = $derived(canWrite('server.config'));

	async function load() {
		try {
			status = await getUpdates();
			channel = status.channel;
			daily = status.check_enabled;
			error = null;
		} catch (err) {
			error = failureText(err, t('system.load_failed'));
		}
	}
	$effect(() => {
		untrack(() => void load());
	});

	const said = $derived(status ? updateSummary(status) : null);

	let busy = $state<'' | 'check' | 'install' | 'cancel' | 'save'>('');
	let line = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({ message: '', tone: 'neutral' });

	async function check() {
		busy = 'check';
		line = { message: '', tone: 'neutral' };
		try {
			status = await checkUpdates();
			line = { message: t('system.updates.checked'), tone: 'ok' };
		} catch (err) {
			line = { message: failureText(err, t('system.updates.check_failed')) ?? '', tone: 'error' };
		} finally {
			busy = '';
		}
	}

	async function install() {
		if (!status?.available) return;
		const native = status.install_kind === 'native';
		const ok = await confirm({
			title: t('system.updates.install_title', { version: status.available.version }),
			message: t(native ? 'system.updates.install_native_message' : 'system.updates.install_message'),
			confirmLabel: t('system.updates.install_confirm'),
			confirmIcon: 'system_update'
		});
		if (!ok) return;
		busy = 'install';
		line = { message: '', tone: 'neutral' };
		try {
			status = await withStepUp(() => installUpdate());
			line = {
				message: t(native ? 'system.updates.requested_line' : 'system.updates.installing'),
				tone: 'ok'
			};
		} catch (err) {
			const text = failureText(err, t('system.updates.install_failed'));
			if (text) line = { message: text, tone: 'error' };
		} finally {
			busy = '';
		}
	}

	async function cancel() {
		const ok = await confirm({
			title: t('system.updates.cancel_title'),
			message: t('system.updates.cancel_message'),
			confirmLabel: t('system.updates.cancel_confirm'),
			danger: true
		});
		if (!ok) return;
		busy = 'cancel';
		try {
			status = await withStepUp(() => cancelUpdate());
			line = { message: t('system.updates.cancelled'), tone: 'ok' };
		} catch (err) {
			const text = failureText(err, t('system.updates.cancel_failed'));
			if (text) line = { message: text, tone: 'error' };
		} finally {
			busy = '';
		}
	}

	// The channel and the daily look
	let channel = $state<(typeof CHANNELS)[number]>('stable');
	let daily = $state(true);
	let saveLine = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({
		message: '',
		tone: 'neutral'
	});
	const channelOptions = $derived(CHANNELS.map((c) => ({ value: c, label: t(CHANNEL_KEY[c]) })));

	async function save(e: SubmitEvent) {
		e.preventDefault();
		busy = 'save';
		saveLine = { message: '', tone: 'neutral' };
		try {
			const s = await withStepUp(() => saveUpdateSettings({ channel, check_enabled: daily }));
			channel = s.channel;
			daily = s.check_enabled;
			saveLine = { message: t('system.saved'), tone: 'ok' };
			void load();
		} catch (err) {
			const text = failureText(err, t('system.save_failed'));
			if (text) saveLine = { message: text, tone: 'error' };
		} finally {
			busy = '';
		}
	}
</script>

{#snippet lastResult()}
	{#if status?.last_result}
		<span class="stack">
			<Status
				tone={status.last_result.outcome === 'installed' ? 'good' : 'danger'}
				label={t(OUTCOME_KEY[status.last_result.outcome], {
					from: status.last_result.from,
					to: status.last_result.to
				})}
			/>
			<Time value={status.last_result.at} />
		</span>
	{/if}
{/snippet}
{#snippet checked()}<Time value={status?.checked_at} empty={t('system.never')} />{/snippet}

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !status}
	<States kind="loading" />
{:else}
	<section class="section" aria-labelledby="updates-title">
		<h2 id="updates-title">{t('system.updates.title')}</h2>
		<ReadOnlyHint writes={['server.config']} />
		{#if said}
			<p class="summary"><Status tone={said.tone} label={t(said.key, said.vars)} /></p>
		{/if}
		{#if !status.key_configured}
			<Notice tone="warning" message={t('system.updates.no_key')} />
		{/if}
		<Facts
			label={t('system.updates.title')}
			items={[
				{ label: t('system.updates.running'), value: status.version },
				{ label: t('system.updates.install_kind'), value: t(KIND_KEY[status.install_kind]) },
				{ label: t('system.updates.channel'), value: t(CHANNEL_KEY[status.channel]) },
				{ label: t('system.updates.last_check'), value: checked },
				{
					label: t('system.updates.last_install'),
					value: status.last_result ? lastResult : null,
					empty: t('system.none')
				}
			]}
		/>
		{#if status.available}
			<p class="note">
				<a href={status.available.page_url} target="_blank" rel="noopener noreferrer"
					>{t('system.updates.release_notes', { version: status.available.version })}</a
				>
			</p>
		{/if}
		{#if status.command && status.available}
			<p class="note">
				{t(
					status.install_kind === 'docker' ? 'system.updates.command_docker' : 'system.updates.command_binary'
				)}
			</p>
			<CodeBlock code={status.command} title={t('system.updates.command_title')} />
		{/if}
		{#if status.state === 'requested'}
			<Notice message={t('system.updates.requested_note', { version: status.requested_version })} />
		{/if}
		{#if writable}
			<div class="actions">
				{#if status.can_install && status.available}
					<Button
						variant="primary"
						icon="system_update"
						busy={busy === 'install'}
						onclick={() => void install()}
						>{t('system.updates.install', { version: status.available.version })}</Button
					>
				{/if}
				<Button icon="refresh" busy={busy === 'check'} onclick={() => void check()}
					>{t('system.updates.check')}</Button
				>
				{#if status.state === 'requested'}
					<Button variant="danger-quiet" busy={busy === 'cancel'} onclick={() => void cancel()}
						>{t('system.updates.cancel')}</Button
					>
				{/if}
			</div>
		{/if}
		<FormStatus message={line.message} tone={line.tone} />
	</section>

	<section class="section" aria-labelledby="updates-settings-title">
		<h2 id="updates-settings-title">{t('system.updates.settings_title')}</h2>
		<form class="form" onsubmit={save} novalidate>
			<Field
				label={t('system.updates.channel')}
				hint={t('system.updates.channel_hint')}
				effect={t('settings.applies_now')}
			>
				{#snippet children(f)}<Select
						id={f.id}
						describedby={f.describedby}
						options={channelOptions}
						disabled={!writable}
						bind:value={channel}
					/>{/snippet}
			</Field>
			<Switch
				label={t('system.updates.daily')}
				hint={t('system.updates.daily_hint')}
				disabled={!writable}
				bind:checked={daily}
			/>
			{#if writable}
				<div class="actions">
					<Button type="submit" busy={busy === 'save'}>{t('system.save')}</Button>
					<FormStatus message={saveLine.message} tone={saveLine.tone} />
				</div>
			{/if}
		</form>
	</section>
{/if}

<style>
	.summary {
		margin: 0;
	}
	.note {
		margin: 0;
		color: var(--text-muted);
		max-width: var(--measure);
	}
	.stack {
		display: inline-flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		align-items: baseline;
	}
	.actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		align-items: center;
	}
	.form {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
		max-width: var(--measure);
	}
	.section {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
</style>
