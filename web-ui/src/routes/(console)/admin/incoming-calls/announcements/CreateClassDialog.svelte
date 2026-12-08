<!--
  Add class (prompt.edit from a system role): a name Asterisk knows the
  class by, and whether its files play shuffled or in order. The class
  plays once it has a file; the sheet that opens next takes them.
-->
<script lang="ts">
	import { createMusicClass } from '#lib/api/media.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { classNameOk } from '#lib/media/media.ts';
	import Button from '#lib/ui/Button.svelte';
	import ChoiceList from '#lib/ui/ChoiceList.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';

	let { onclose, oncreated }: { onclose: () => void; oncreated: (name: string) => void } = $props();

	const form = createForm({
		initial: { name: '', sort: 'random' as 'random' | 'alpha' },
		validate: (v) => ({ name: classNameOk(v.name.trim()) ? undefined : t('music.name_invalid') }),
		submit: async (v) => {
			const c = await createMusicClass(v.name.trim(), v.sort);
			oncreated(c.name);
		}
	});
	const sortChoices = $derived([
		{ value: 'random' as const, title: t('music.sort_random'), description: t('music.sort_random_hint') },
		{ value: 'alpha' as const, title: t('music.sort_alpha'), description: t('music.sort_alpha_hint') }
	]);
</script>

<Dialog class="create-class-dialog" title={t('music.add_title')} beforeclose={() => !form.busy} {onclose}>
	<form id={form.id} class="dialog-form" onsubmit={form.onsubmit} novalidate>
		<Field label={t('music.name')} hint={t('music.name_hint')} error={form.errors.name} required>
			{#snippet children(f)}<Input
					{...f}
					data-autofocus
					maxlength={40}
					bind:value={form.values.name}
				/>{/snippet}
		</Field>
		<ChoiceList
			type="radio"
			label={t('music.order')}
			name="music-sort"
			choices={sortChoices}
			bind:value={form.values.sort}
		/>
		<FormStatus status={form.status} />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('music.create')}</Button>
	{/snippet}
</Dialog>

<style>
	.dialog-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
</style>
