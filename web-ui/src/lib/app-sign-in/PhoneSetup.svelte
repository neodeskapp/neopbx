<script lang="ts">
	import { onDestroy } from 'svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import QR from '#lib/ui/QR.svelte';
	import { EnrolmentState, enrolmentFile } from './enrolment.svelte.ts';

	const enrolment = new EnrolmentState();
	const heading = $props.id();
	let message = $state('');
	let error = $state(false);
	onDestroy(() => enrolment.clear());

	async function create() {
		message = '';
		error = false;
		try {
			await enrolment.create();
		} catch (err) {
			error = true;
			message = err instanceof Error ? err.message : t('api_errors.internal');
		}
	}

	async function copy(value: string) {
		try {
			await navigator.clipboard.writeText(value);
			error = false;
			message = t('common.copied');
		} catch {
			error = true;
			message = t('common.copy_failed');
		}
	}

	function download(value: string) {
		const url = URL.createObjectURL(enrolmentFile(value));
		const file = document.createElement('a');
		file.href = url;
		file.download = 'neopbx.enrolment';
		file.click();
		setTimeout(() => URL.revokeObjectURL(url), 1000);
	}
</script>

<section class="section account-part" id="phone-app" aria-labelledby={heading}>
	<div class="section-head"><h2 id={heading}>{t('app_sign_in.setup')}</h2></div>
	{#if enrolment.current}
		<p class="note">{t('app_sign_in.scan')}</p>
		<QR text={enrolment.current.link} label={t('app_sign_in.qr')} />
		<input
			class="input setup-link"
			aria-label={t('app_sign_in.link')}
			readonly
			value={enrolment.current.link}
		/>
		<div class="actions">
			<Button onclick={() => enrolment.current && copy(enrolment.current.link)}
				>{t('app_sign_in.copy')}</Button
			>
			<Button onclick={() => enrolment.current && download(enrolment.current.link)}
				>{t('app_sign_in.file')}</Button
			>
		</div>
	{:else}
		<div class="actions">
			<Button busy={enrolment.busy} onclick={() => void create()}>{t('app_sign_in.show')}</Button>
		</div>
	{/if}
	<FormStatus
		message={enrolment.expired ? t('app_sign_in.expired') : message}
		tone={error ? 'error' : 'neutral'}
	/>
</section>

<style>
	.section {
		display: grid;
		gap: var(--space-3);
	}
	.note {
		margin: 0;
		color: var(--text-muted);
	}
	.actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
	}
	.setup-link {
		width: min(100%, 32rem);
	}
</style>
