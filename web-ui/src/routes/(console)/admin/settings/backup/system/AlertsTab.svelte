<!--
  System › Notifications (docs/system.md): which events of the event log
  are mailed to the admins, to whom, and how often at most per event. One
  save for the form; a test mail goes to every recipient of what is saved.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		getAlerts,
		saveAlerts,
		testAlerts,
		type AlertSettings,
		type AlertTopicKey
	} from '#lib/api/system.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import { TOPIC_KEY, looksLikeAddress, parseAddresses } from '#lib/system/system.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import ReadOnlyHint from '#lib/ui/ReadOnlyHint.svelte';
	import States from '#lib/ui/States.svelte';
	import Switch from '#lib/ui/Switch.svelte';
	import Textarea from '#lib/ui/Textarea.svelte';

	let current = $state.raw<AlertSettings | null>(null);
	let error = $state<string | null>(null);
	const writable = $derived(canWrite('server.config'));

	let topics = $state<Record<string, boolean>>({});
	let toAdmins = $state(true);
	let addresses = $state('');
	let interval = $state(60);

	function fill(s: AlertSettings) {
		current = s;
		topics = Object.fromEntries(s.topics.map((x) => [x.key, x.on]));
		toAdmins = s.to_admins;
		addresses = s.addresses.join('\n');
		interval = s.interval_minutes;
	}

	async function load() {
		try {
			fill(await getAlerts());
			error = null;
		} catch (err) {
			error = failureText(err, t('system.load_failed'));
		}
	}
	$effect(() => {
		untrack(() => void load());
	});

	const list = $derived(parseAddresses(addresses));
	const addressError = $derived(
		list.length > 10
			? t('system.alerts.addresses_too_many')
			: list.some((a) => !looksLikeAddress(a))
				? t('system.alerts.addresses_invalid')
				: undefined
	);
	const intervalError = $derived(
		!Number.isInteger(interval) || interval < 5 || interval > 1440
			? t('system.alerts.interval_range')
			: undefined
	);

	let saving = $state(false);
	let line = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({ message: '', tone: 'neutral' });
	async function save(e: SubmitEvent) {
		e.preventDefault();
		if (addressError || intervalError) return;
		saving = true;
		line = { message: '', tone: 'neutral' };
		try {
			fill(
				await withStepUp(() =>
					saveAlerts({
						topics: topics as Record<AlertTopicKey, boolean>,
						to_admins: toAdmins,
						addresses: list,
						interval_minutes: interval
					})
				)
			);
			line = { message: t('system.saved'), tone: 'ok' };
		} catch (err) {
			const text = failureText(err, t('system.save_failed'));
			if (text) line = { message: text, tone: 'error' };
		} finally {
			saving = false;
		}
	}

	let testing = $state(false);
	let testLine = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({
		message: '',
		tone: 'neutral'
	});
	async function test() {
		testing = true;
		testLine = { message: '', tone: 'neutral' };
		try {
			const n = await testAlerts();
			testLine = {
				message: tn('system.alerts.test_sent_one', 'system.alerts.test_sent_other', n),
				tone: 'ok'
			};
		} catch (err) {
			testLine = { message: failureText(err, t('system.alerts.test_failed')) ?? '', tone: 'error' };
		} finally {
			testing = false;
		}
	}
</script>

{#if error}
	<States kind="error" message={error} onretry={() => void load()} />
{:else if !current}
	<States kind="loading" />
{:else}
	<section class="section" aria-labelledby="alerts-title">
		<h2 id="alerts-title">{t('system.alerts.title')}</h2>
		<p class="note">{t('system.alerts.desc')}</p>
		<ReadOnlyHint writes={['server.config']} />
		{#if !current.mail_ready}
			<Notice tone="warning">
				{t('system.alerts.no_mail')}
				<a href={link('/admin/settings/mail')}>{t('system.alerts.no_mail_link')}</a>
			</Notice>
		{/if}
		<form class="form" onsubmit={save} novalidate>
			<fieldset class="group">
				<legend>{t('system.alerts.topics')}</legend>
				{#each current.topics as topic (topic.key)}
					<Switch
						label={t(TOPIC_KEY[topic.key].label)}
						hint={t(TOPIC_KEY[topic.key].hint)}
						disabled={!writable}
						bind:checked={topics[topic.key]}
					/>
				{/each}
			</fieldset>
			<fieldset class="group">
				<legend>{t('system.alerts.recipients')}</legend>
				<Switch
					label={t('system.alerts.to_admins')}
					hint={tn(
						'system.alerts.to_admins_hint_one',
						'system.alerts.to_admins_hint_other',
						current.admin_recipients
					)}
					disabled={!writable}
					bind:checked={toAdmins}
				/>
				<Field
					label={t('system.alerts.addresses')}
					hint={t('system.alerts.addresses_hint')}
					error={addressError}
				>
					{#snippet children(f)}<Textarea
							id={f.id}
							describedby={f.describedby}
							rows={3}
							spellcheck={false}
							invalid={!!addressError}
							disabled={!writable}
							bind:value={addresses}
						/>{/snippet}
				</Field>
			</fieldset>
			<Field
				label={t('system.alerts.interval')}
				hint={t('system.alerts.interval_hint')}
				error={intervalError}
				effect={t('settings.applies_now')}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="number"
						min={5}
						max={1440}
						disabled={!writable}
						value={interval}
						oninput={(e) => (interval = Number(e.currentTarget.value))}
					/>{/snippet}
			</Field>
			{#if writable}
				<div class="actions">
					<Button variant="primary" type="submit" busy={saving}>{t('system.save')}</Button>
					<FormStatus message={line.message} tone={line.tone} />
				</div>
			{/if}
		</form>
	</section>

	<section class="section" aria-labelledby="alerts-test-title">
		<h2 id="alerts-test-title">{t('system.alerts.test_title')}</h2>
		<p class="note">{t('system.alerts.test_desc')}</p>
		<div class="actions">
			<Button icon="send" busy={testing} disabled={!current.mail_ready} onclick={() => void test()}
				>{t('system.alerts.test')}</Button
			>
			<FormStatus message={testLine.message} tone={testLine.tone} />
		</div>
	</section>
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
	.form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
		max-width: var(--measure);
	}
	.group {
		border: 0;
		margin: 0;
		padding: 0;
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.group legend {
		font-weight: 600;
		margin-block-end: var(--space-2);
		padding: 0;
	}
	.actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		align-items: center;
	}
</style>
