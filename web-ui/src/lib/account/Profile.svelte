<!--
  Your account › Profile (#profile): the name and email of the signed-in
  account (PATCH /api/me), with the username and roles as facts. One form,
  one save.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { updateMe, type Me } from '#lib/api/me.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { membershipLine } from '#lib/people/people.ts';
	import Facts from '#lib/ui/Facts.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import SaveBar from '#lib/ui/SaveBar.svelte';
	import { createForm, warnOnLeave } from '#lib/ui/form.svelte.ts';

	let { me, onchange }: { me: Me; onchange: (me: Me) => void } = $props();

	const form = createForm({
		id: 'profile-form',
		initial: untrack(() => ({ first_name: me.first_name, last_name: me.last_name, email: me.email })),
		validate: (v) => ({ email: v.email && !v.email.includes('@') ? t('users.email_invalid') : undefined }),
		submit: async (v) => {
			const saved = await updateMe({
				first_name: v.first_name.trim(),
				last_name: v.last_name.trim(),
				email: v.email.trim()
			});
			onchange(saved);
			return { first_name: saved.first_name, last_name: saved.last_name, email: saved.email };
		},
		savedMessage: t('account.profile_saved')
	});

	$effect(() => warnOnLeave(() => form.dirty));

	const facts = $derived([
		{ label: t('users.username'), value: me.username },
		{ label: t('users.system_role'), value: me.system_role_label, empty: t('users.system_role_none') },
		{ label: t('users.departments_title'), value: membershipLine(me), empty: t('users.no_department') }
	]);
</script>

<section class="section account-part" id="profile" aria-labelledby="profile-title">
	<h2 id="profile-title">{t('account.profile')}</h2>
	<Facts items={facts} />
	<form id={form.id} class="part-form" onsubmit={form.onsubmit} novalidate>
		<Field id="profile-first-name" label={t('users.first_name')}>
			{#snippet children(f)}<Input
					{...f}
					autocomplete="given-name"
					bind:value={form.values.first_name}
				/>{/snippet}
		</Field>
		<Field id="profile-last-name" label={t('users.last_name')}>
			{#snippet children(f)}<Input
					{...f}
					autocomplete="family-name"
					bind:value={form.values.last_name}
				/>{/snippet}
		</Field>
		<Field id="profile-email" label={t('users.email')} error={form.errors.email}>
			{#snippet children(f)}<Input
					{...f}
					type="email"
					autocomplete="email"
					bind:value={form.values.email}
				/>{/snippet}
		</Field>
		<SaveBar {form} label={t('account.save_profile')} />
	</form>
</section>
