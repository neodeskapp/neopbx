<!--
  Add account or edit one (users list and the account's page). Adding asks
  for the username, the name and contact, language and time zone, the
  department and the role there, and either a password now or a one-time
  link (POST /api/users). With a link the sheet stays open and shows it,
  once, with Copy: until mail exists the admin passes it on. Editing
  changes name, contact, language and time zone (PATCH /api/users/{id});
  memberships, the system role and sign-in are on the account's page.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { Department } from '#lib/api/departments.ts';
	import { createUser, updateUser, type PasswordLink, type User } from '#lib/api/users.ts';
	import { timeZones } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { assignableRoles, roleName } from '#lib/people/people.ts';
	import { roleList } from '#lib/people/roles-cache.svelte.ts';
	import PasswordLinkView from '#lib/people/PasswordLinkView.svelte';
	import { session } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import ChoiceList from '#lib/ui/ChoiceList.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormSection from '#lib/ui/FormSection.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import ShowWhen from '#lib/ui/ShowWhen.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		/** null adds an account */
		user: User | null;
		departments: readonly Department[];
		onclose: () => void;
		onsaved: (user: User) => void;
	}

	let { user, departments, onclose, onsaved }: Props = $props();

	const adding = untrack(() => user === null);

	$effect(() => {
		untrack(() => void roleList.load());
	});

	const roles = $derived(
		assignableRoles(roleList.list, { role: session.user?.role ?? '', isOwner: session.isOwner })
	);
	const roleOptions = $derived(
		roles.map((r) => ({ value: r.key, label: roleName(r.key, roleList.list, t) }))
	);
	const departmentOptions = $derived(departments.map((d) => ({ value: d.id, label: d.name })));
	const languageOptions = $derived([
		{ value: '', label: t('users.language_default') },
		...(session.raw?.lang.available ?? []).map((l) => ({ value: l.code, label: l.native }))
	]);
	const zoneOptions = $derived(timeZones({ none: t('users.zone_default'), current: user?.time_zone }));

	/** The link of a new account without a password, shown once */
	let created = $state.raw<{ user: User; link: PasswordLink } | null>(null);

	const form = createForm({
		initial: untrack(() => ({
			username: user?.username ?? '',
			first_name: user?.first_name ?? '',
			last_name: user?.last_name ?? '',
			email: user?.email ?? '',
			language: user?.language ?? '',
			time_zone: user?.time_zone ?? '',
			department_id: departments.find((d) => d.is_default)?.id ?? departments[0]?.id ?? '',
			role: 'user',
			sign_in: 'link' as 'link' | 'password',
			password: ''
		})),
		validate: (v) =>
			adding
				? {
						username: v.username.trim() ? undefined : t('users.username_required'),
						password:
							v.sign_in === 'password' && v.password.length < 8 ? t('users.password_short') : undefined,
						email: v.email && !v.email.includes('@') ? t('users.email_invalid') : undefined
					}
				: { email: v.email && !v.email.includes('@') ? t('users.email_invalid') : undefined },
		submit: async (v) => {
			const profile = {
				first_name: v.first_name.trim(),
				last_name: v.last_name.trim(),
				email: v.email.trim(),
				language: v.language,
				time_zone: v.time_zone
			};
			if (!user) {
				const answer = await createUser({
					username: v.username.trim(),
					...profile,
					// The departments may have come after the sheet opened
					department_id:
						v.department_id || (departments.find((d) => d.is_default) ?? departments[0])?.id || '',
					role: v.role,
					...(v.sign_in === 'password' ? { password: v.password } : {})
				});
				onsaved(answer.user);
				if (answer.password_link) {
					created = { user: answer.user, link: answer.password_link };
					return;
				}
				toast.success(t('users.added_done', { name: answer.user.display_name }));
				onclose();
				return;
			}
			const saved = await updateUser(user.id, profile);
			onsaved(saved);
			toast.success(t('users.saved_done', { name: saved.display_name }));
			onclose();
		}
	});

	const title = $derived(
		created
			? t('users.added_title')
			: adding
				? t('users.add_title')
				: t('users.edit_title', { name: user?.display_name ?? '' })
	);
	const signInChoices = $derived([
		{ value: 'link' as const, title: t('users.sign_in_link'), description: t('users.sign_in_link_hint') },
		{
			value: 'password' as const,
			title: t('users.sign_in_password'),
			description: t('users.sign_in_password_hint'),
			controls: 'user-password-field'
		}
	]);
</script>

<Sheet
	class="user-sheet"
	{title}
	subtitle={created ? created.user.display_name : undefined}
	status={created ? undefined : form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	{#if created}
		<PasswordLinkView link={created.link} name={created.user.display_name} email={created.user.email} />
	{:else}
		<form id={form.id} onsubmit={form.onsubmit} novalidate>
			{#if adding}
				<Field
					label={t('users.username')}
					hint={t('users.username_hint')}
					error={form.errors.username}
					required
				>
					{#snippet children(f)}<Input
							{...f}
							autocomplete="off"
							spellcheck="false"
							data-autofocus
							bind:value={form.values.username}
						/>{/snippet}
				</Field>
			{/if}
			<Field label={t('users.first_name')}>
				{#snippet children(f)}<Input
						{...f}
						autocomplete="off"
						bind:value={form.values.first_name}
					/>{/snippet}
			</Field>
			<Field label={t('users.last_name')}>
				{#snippet children(f)}<Input {...f} autocomplete="off" bind:value={form.values.last_name} />{/snippet}
			</Field>
			<Field label={t('users.email')} error={form.errors.email}>
				{#snippet children(f)}<Input
						{...f}
						type="email"
						autocomplete="off"
						bind:value={form.values.email}
					/>{/snippet}
			</Field>
			<FormSection title={t('users.section_region')}>
				<Field label={t('users.language')} width="medium">
					{#snippet children(f)}<Select
							{...f}
							options={languageOptions}
							bind:value={form.values.language}
						/>{/snippet}
				</Field>
				<Field label={t('users.time_zone')} width="host">
					{#snippet children(f)}<Select
							{...f}
							options={zoneOptions}
							bind:value={form.values.time_zone}
						/>{/snippet}
				</Field>
			</FormSection>
			{#if adding}
				<FormSection title={t('users.section_access')}>
					{#if departmentOptions.length > 1}
						<Field label={t('users.department')}>
							{#snippet children(f)}<Select
									{...f}
									options={departmentOptions}
									bind:value={form.values.department_id}
								/>{/snippet}
						</Field>
					{/if}
					<Field label={t('users.role')} hint={t('users.role_hint')}>
						{#snippet children(f)}<Select
								{...f}
								options={roleOptions}
								bind:value={form.values.role}
							/>{/snippet}
					</Field>
				</FormSection>
				<FormSection title={t('users.section_sign_in')}>
					<ChoiceList
						type="radio"
						label={t('users.section_sign_in')}
						name="user-sign-in"
						choices={signInChoices}
						bind:value={form.values.sign_in}
					/>
					<ShowWhen id="user-password-field" when={form.values.sign_in === 'password'}>
						<Field label={t('users.password')} hint={t('users.password_hint')} error={form.errors.password}>
							{#snippet children(f)}<Input
									{...f}
									type="password"
									autocomplete="new-password"
									bind:value={form.values.password}
								/>{/snippet}
						</Field>
					</ShowWhen>
				</FormSection>
			{/if}
		</form>
	{/if}
	{#snippet footer()}
		{#if created}
			<Button variant="primary" onclick={onclose}>{t('users.done')}</Button>
		{:else}
			<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
			<Button variant="primary" type="submit" form={form.id} busy={form.busy}
				>{adding ? t('users.add') : t('users.save')}</Button
			>
		{/if}
	{/snippet}
</Sheet>
