<!--
  Add an entry to the address list (POST /api/security/addresses): block
  or allow, the address, network or range, a reason and when it ends. The
  server refuses a block that would hold this browser's own address
  (security_locks_you_out) and says so here. A step-up is asked for when
  the server wants one.
-->
<script lang="ts">
	import { createSecurityAddress, type SecurityEntry } from '#lib/api/security.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Radio from '#lib/ui/Radio.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { ICONS } from '#lib/util/display.ts';
	import { EXPIRY_CHOICES, EXPIRY_KEY, expiresAt, looksLikeAddress, type ExpiryChoice } from './security.ts';

	let {
		yourAddress = '',
		onclose,
		onadded
	}: { yourAddress?: string; onclose: () => void; onadded: (e: SecurityEntry) => void } = $props();

	let action = $state<'block' | 'allow'>('block');
	let address = $state('');
	let reason = $state('');
	let expiry = $state<ExpiryChoice>('never');
	let busy = $state(false);
	let message = $state('');
	let addressError = $state<string | undefined>(undefined);

	const expiryOptions = $derived(EXPIRY_CHOICES.map((c) => ({ value: c, label: t(EXPIRY_KEY[c]) })));

	async function save() {
		addressError = undefined;
		message = '';
		if (!address.trim()) {
			addressError = t('security.address_required');
			return;
		}
		if (!looksLikeAddress(address)) {
			addressError = t('security.address_invalid');
			return;
		}
		busy = true;
		try {
			const e = await withStepUp(() =>
				createSecurityAddress({
					action,
					address: address.trim(),
					reason: reason.trim(),
					expires_at: expiresAt(expiry)
				})
			);
			onadded(e);
		} catch (err) {
			message = failureText(err, t('security.add_failed')) ?? '';
		} finally {
			busy = false;
		}
	}
</script>

<Sheet open title={t('security.sheet_title')} {onclose} beforeclose={() => !busy}>
	<form
		class="address-form"
		onsubmit={(e) => {
			e.preventDefault();
			void save();
		}}
	>
		<fieldset class="choices">
			<legend>{t('security.field_action')}</legend>
			<Radio
				name="address-action"
				value="block"
				bind:group={action}
				label={t('security.action_block')}
				hint={t('security.action_block_hint')}
			/>
			<Radio
				name="address-action"
				value="allow"
				bind:group={action}
				label={t('security.action_allow')}
				hint={t('security.action_allow_hint')}
			/>
		</fieldset>
		<Field
			label={t('security.field_address')}
			hint={t('security.field_address_hint')}
			error={addressError}
			required
		>
			{#snippet children(f)}
				<Input
					id={f.id}
					describedby={f.describedby}
					invalid={!!addressError}
					bind:value={address}
					autocomplete="off"
					spellcheck="false"
				/>
			{/snippet}
		</Field>
		{#if yourAddress && action === 'block'}
			<p class="note">{t('security.your_address_note', { address: yourAddress })}</p>
		{/if}
		<Field label={t('security.field_reason')}>
			{#snippet children(f)}
				<Input id={f.id} describedby={f.describedby} bind:value={reason} maxlength={500} />
			{/snippet}
		</Field>
		<Field label={t('security.field_expiry')}>
			{#snippet children(f)}
				<Select
					id={f.id}
					describedby={f.describedby}
					options={expiryOptions}
					bind:value={expiry}
					width="medium"
				/>
			{/snippet}
		</Field>
		<FormStatus {message} tone="error" />
	</form>
	{#snippet footer()}
		<Button onclick={onclose} disabled={busy}>{t('common.cancel')}</Button>
		<Button variant="primary" icon={ICONS.add} {busy} onclick={() => void save()}
			>{t('security.add_go')}</Button
		>
	{/snippet}
</Sheet>

<style>
	.address-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
	.choices {
		display: flex;
		flex-direction: column;
		gap: var(--space-2);
		margin: 0;
		padding: 0;
		border: 0;
	}
	.choices legend {
		margin-block-end: var(--space-2);
		padding: 0;
		font-weight: var(--strong);
	}
	.note {
		margin: 0;
		max-width: var(--measure);
		color: var(--text-muted);
		font-size: var(--text-sm);
		overflow-wrap: anywhere;
	}
</style>
