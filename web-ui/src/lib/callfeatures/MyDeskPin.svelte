<!--
  My status › PIN for shared phones: the signed-in person sets the PIN of
  their own extension (PATCH /api/extensions/{id}/hotdesk, no permission
  needed). Whether the extension may log in at shared phones is an
  admin's call (Hot desking page); without it the part says so in one
  sentence. The PIN is typed, never shown.
-->
<script lang="ts">
	import { getDeskUser, updateDeskUser, type HotDeskUser } from '#lib/api/hotdesk.ts';
	import { PIN_PROBLEM_KEY, pinProblem } from '#lib/callfeatures/pins.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { formatDateTime } from '#lib/i18n/format.ts';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import SaveBar from '#lib/ui/SaveBar.svelte';
	import States from '#lib/ui/States.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';

	let { extensionId }: { extensionId: string } = $props();

	let user = $state.raw<HotDeskUser | null>(null);
	let loadError = $state<string | null>(null);

	async function load() {
		loadError = null;
		try {
			user = await getDeskUser(extensionId);
		} catch (err) {
			loadError = err instanceof Error && err.message ? err.message : t('hotdesk.my_load_failed');
		}
	}

	$effect(() => {
		void extensionId;
		void load();
	});

	const form = createForm({
		id: 'my-desk-pin',
		initial: { pin: '' },
		validate: (v) => {
			const p = pinProblem(v.pin);
			return { pin: p ? t(PIN_PROBLEM_KEY[p]) : undefined };
		},
		submit: async (v) => {
			user = await updateDeskUser(extensionId, { pin: v.pin });
			return { pin: '' };
		},
		savedMessage: t('hotdesk.my_saved')
	});
</script>

<section class="section my-desk-pin" aria-labelledby="my-desk-pin-title">
	<div class="section-head">
		<h2 id="my-desk-pin-title">{t('hotdesk.my_title')}</h2>
	</div>
	{#if loadError}
		<States kind="error" message={loadError} onretry={() => void load()} />
	{:else if !user}
		<States kind="loading" message={t('hotdesk.my_loading')} />
	{:else if !user.allowed}
		<p class="section-note">{t('hotdesk.my_not_allowed')}</p>
	{:else}
		<p class="section-note">{t('hotdesk.my_note')}</p>
		{#if user.locked_until}
			<p class="section-note" role="status">
				{t('hotdesk.my_locked', { time: formatDateTime(user.locked_until) })}
			</p>
		{/if}
		<form id={form.id} class="pin-form" onsubmit={form.onsubmit} novalidate>
			<Field
				label={user.has_pin ? t('hotdesk.my_pin_new') : t('hotdesk.pin')}
				hint={user.has_pin ? t('hotdesk.my_has_pin') : t('hotdesk.my_no_pin')}
				error={form.errors.pin}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						type="password"
						inputmode="numeric"
						autocomplete="off"
						bind:value={form.values.pin}
					/>{/snippet}
			</Field>
			<SaveBar {form} label={t('hotdesk.my_save')} />
		</form>
	{/if}
</section>

<style>
	.pin-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
		max-width: var(--measure);
	}
</style>
