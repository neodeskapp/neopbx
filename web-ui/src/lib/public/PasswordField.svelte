<!--
  A password field with Show inside its end: for the sign-in (the current
  password) and for a new password (setup, password link), where the hint
  says the rule. Show switches the field to plain text and back; its
  name says which, and it controls the field.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';

	interface Props {
		label: string;
		hint?: string;
		error?: string | undefined;
		/** current-password for a sign-in, new-password for a password being set */
		autocomplete: 'current-password' | 'new-password';
		/** Marks the field as wrong without a sentence under it (the sign-in names the problem above the form) */
		invalid?: boolean;
		required?: boolean;
		id?: string;
		name?: string;
		value?: string;
		element?: HTMLInputElement | null;
	}

	let {
		label,
		hint,
		error,
		autocomplete,
		invalid = false,
		required = false,
		id,
		name,
		value = $bindable(''),
		element = $bindable(null)
	}: Props = $props();

	let shown = $state(false);
</script>

<Field {label} {hint} {error} {required} {id}>
	{#snippet children(f)}
		<div class="password-field">
			<Input
				{...f}
				invalid={f.invalid || invalid}
				type={shown ? 'text' : 'password'}
				{name}
				{autocomplete}
				autocapitalize="none"
				spellcheck="false"
				bind:value
				bind:element
			/>
			<Button
				class="password-toggle"
				size="sm"
				variant="ghost"
				aria-label={shown ? t('auth.hide_password') : t('auth.show_password')}
				aria-controls={f.id}
				aria-pressed={shown}
				onclick={() => (shown = !shown)}>{shown ? t('actions.hide_value') : t('actions.show_value')}</Button
			>
		</div>
	{/snippet}
</Field>

<style>
	/* Show sits inside the field's end, as high as the field */
	.password-field {
		position: relative;
		display: flex;
	}
	.password-field > :global(.form-input) {
		padding-inline-end: calc(var(--space-2) + 7ch);
	}
	/* As high as the field, so it is a full touch target (44 px on touch screens) */
	.password-field > :global(.password-toggle) {
		position: absolute;
		inset-block: 0;
		inset-inline-end: 0;
		min-height: 0;
		height: auto;
	}
</style>
