<!--
  New custom role (role.edit): a name, a base role and a description. The
  role takes the base role's rank, kind and ceiling, and starts with the
  base role's permissions except lookup.search. The key is made
  from the name (lowercase letters, digits and _). Bases above the
  person's own rank are not offered; the server checks it.
-->
<script lang="ts">
	import { createRole, type Role } from '#lib/api/roles.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { rankOf, roleKeyOf as keyOf } from '#lib/people/people.ts';
	import { session } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';

	interface Props {
		roles: readonly Role[];
		onclose: () => void;
		oncreated: (role: Role) => void;
	}

	let { roles, onclose, oncreated }: Props = $props();

	const mine = $derived(rankOf(session.user?.role ?? '', roles));
	const bases = $derived(
		roles.filter((r) => !r.custom && r.key !== 'owner' && (session.isOwner || r.rank < mine))
	);

	const form = createForm({
		initial: { name: '', base: 'user', description: '' },
		validate: (v) => ({
			name: !v.name.trim()
				? t('roles.name_required')
				: !keyOf(v.name)
					? t('roles.name_letters')
					: roles.some((r) => r.key === keyOf(v.name))
						? t('roles.name_taken')
						: undefined
		}),
		submit: async (v) => {
			const base = roles.find((r) => r.key === v.base);
			const role = await createRole({
				key: keyOf(v.name),
				name: v.name.trim(),
				description: v.description.trim(),
				base_role: v.base,
				permissions: base?.permissions.filter((permission) => permission !== 'lookup.search') ?? []
			});
			oncreated(role);
		}
	});
</script>

<Dialog class="create-role-dialog" title={t('roles.create_title')} beforeclose={() => !form.busy} {onclose}>
	<form id={form.id} class="dialog-form" onsubmit={form.onsubmit} novalidate>
		<Field label={t('roles.name')} error={form.errors.name} required>
			{#snippet children(f)}<Input
					{...f}
					data-autofocus
					maxlength={60}
					bind:value={form.values.name}
				/>{/snippet}
		</Field>
		<Field label={t('roles.base')} hint={t('roles.base_hint')}>
			{#snippet children(f)}<Select
					{...f}
					options={bases.map((r) => ({ value: r.key, label: r.name }))}
					bind:value={form.values.base}
				/>{/snippet}
		</Field>
		<Field label={t('roles.description')}>
			{#snippet children(f)}<Input {...f} maxlength={200} bind:value={form.values.description} />{/snippet}
		</Field>
		<FormStatus status={form.status} />
	</form>
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('roles.create')}</Button>
	{/snippet}
</Dialog>

<style>
	.dialog-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
</style>
