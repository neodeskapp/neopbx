<!--
  The chat's own settings: how long messages are kept, when quiet
  conversations with contacts close, how long a message can be changed,
  the largest file and the malware check, the mail about missed
  messages, and how long website visitors of the live chat are kept. They are the server's: a system role with chat.edit saves them
  (after the password again in a browser), everyone else reads them.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { getChatSettings, saveChatSettings, type ChatSettings } from '#lib/api/chat.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import States from '#lib/ui/States.svelte';

	let settings = $state.raw<ChatSettings | null>(null);
	let loading = $state(true);
	let loadError = $state('');
	let busy = $state(false);
	let status = $state('');
	let tone = $state<'ok' | 'error'>('ok');
	let values = $state<
		Record<
			'retention' | 'closeAfter' | 'edit' | 'maxMB' | 'digest' | 'clamd' | 'visitors',
			string | number
		>
	>({
		retention: '0',
		visitors: '30',
		closeAfter: '0',
		edit: '60',
		maxMB: '25',
		digest: '0',
		clamd: ''
	});

	function fill(s: ChatSettings) {
		settings = s;
		values = {
			retention: String(s.retention_days),
			visitors: String(s.visitor_retention_days),
			closeAfter: String(s.close_after_days),
			edit: String(s.edit_minutes),
			maxMB: String(Math.round((s.max_file_bytes / (1024 * 1024)) * 10) / 10),
			digest: String(s.digest_minutes),
			clamd: s.clamd_address
		};
	}

	async function load() {
		loading = true;
		try {
			fill(await getChatSettings());
			loadError = '';
		} catch (err) {
			loadError = err instanceof Error && err.message ? err.message : t('chat.settings.load_failed');
		} finally {
			loading = false;
		}
	}
	$effect(() => untrack(() => void load()));

	/** Number inputs bind numbers, text inputs text */
	const num = (s: string | number) => Math.max(0, Math.round(Number(String(s).trim() || '0')));

	async function save(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		status = '';
		try {
			const s = await withStepUp(() =>
				saveChatSettings({
					retention_days: num(values.retention),
					visitor_retention_days: num(values.visitors),
					close_after_days: num(values.closeAfter),
					edit_minutes: num(values.edit),
					max_file_bytes: Math.round(Number(values.maxMB || 0) * 1024 * 1024),
					digest_minutes: num(values.digest),
					clamd_address: String(values.clamd).trim()
				})
			);
			fill(s);
			status = t('chat.settings.saved');
			tone = 'ok';
		} catch (err) {
			const text = failureText(err, t('chat.settings.save_failed'));
			if (text) {
				status = text;
				tone = 'error';
			}
		} finally {
			busy = false;
		}
	}
</script>

{#if loading && !settings}
	<States kind="loading" message={t('chat.settings.loading')} />
{:else if loadError}
	<States kind="error" message={loadError} onretry={() => void load()} />
{:else if settings}
	{#if !settings.can_edit}
		<Notice message={t('chat.settings.read_only')} />
	{/if}
	<form class="settings-form" onsubmit={save} novalidate>
		<fieldset disabled={!settings.can_edit}>
			<Field
				label={t('chat.settings.retention')}
				hint={t('chat.settings.retention_hint')}
				effect={t('chat.settings.applies_hourly')}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						min="0"
						max="36500"
						inputmode="numeric"
						bind:value={values.retention}
					/>{/snippet}
			</Field>
			<Field
				label={t('chat.settings.visitor_retention')}
				hint={t('chat.settings.visitor_retention_hint')}
				effect={t('chat.settings.applies_hourly')}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						min="1"
						max="3650"
						inputmode="numeric"
						bind:value={values.visitors}
					/>{/snippet}
			</Field>
			<Field
				label={t('chat.settings.close_after')}
				hint={t('chat.settings.close_after_hint')}
				effect={t('chat.settings.applies_hourly')}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						min="0"
						max="3650"
						inputmode="numeric"
						bind:value={values.closeAfter}
					/>{/snippet}
			</Field>
			<Field
				label={t('chat.settings.edit_minutes')}
				hint={t('chat.settings.edit_minutes_hint')}
				effect={t('chat.settings.applies_now')}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						min="0"
						max="10080"
						inputmode="numeric"
						bind:value={values.edit}
					/>{/snippet}
			</Field>
			<Field
				label={t('chat.settings.max_file')}
				hint={t('chat.settings.max_file_hint', { types: settings.file_types.join(', ') })}
				effect={t('chat.settings.applies_now')}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						min="1"
						max="100"
						step="0.5"
						inputmode="decimal"
						bind:value={values.maxMB}
					/>{/snippet}
			</Field>
			<Field
				label={t('chat.settings.clamd')}
				hint={t('chat.settings.clamd_hint')}
				effect={t('chat.settings.applies_now')}
				width="medium"
			>
				{#snippet children(f)}<Input
						{...f}
						autocomplete="off"
						spellcheck="false"
						bind:value={values.clamd}
					/>{/snippet}
			</Field>
			<Field
				label={t('chat.settings.digest')}
				hint={t('chat.settings.digest_hint')}
				effect={t('chat.settings.applies_now')}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						min="0"
						max="10080"
						inputmode="numeric"
						bind:value={values.digest}
					/>{/snippet}
			</Field>
		</fieldset>
		{#if settings.can_edit}
			<div class="form-actions">
				<Button type="submit" variant="primary" {busy}>{t('chat.settings.save')}</Button>
				{#if status}<FormStatus {tone} message={status} />{/if}
			</div>
		{/if}
	</form>
{/if}

<style>
	.settings-form,
	fieldset {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
		max-width: var(--measure);
	}
	fieldset {
		margin: 0;
		padding: 0;
		border: 0;
	}
	.form-actions {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-3);
	}
</style>
