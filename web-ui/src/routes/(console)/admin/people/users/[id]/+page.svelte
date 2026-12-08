<!--
  One account (/users/<id>, account.view): its facts, the departments it
  belongs to with its role in each, its system role, its panel access and
  its sessions, and what can be done to it.

  - Edit (account.edit): name, contact, language, time zone (UserSheet).
  - Extension (extension.view): the person's extension, or Add extension
    (extension.edit) with the account filled in (ExtensionSection).
  - Departments (department.members): add to a department, change the
    role, remove; the server allows a role below one's own rank only, and
    nobody changes their own memberships.
  - System role: only the owner gives and takes it (PUT .../system-role).
  - Panel access (role.view to see, role.edit to change).
  - Sessions (account.sessions): see them, end one or all.
  - Sign-in (account.edit): a one-time password link, removing the second
    factor (step-up first).
  - Sign in as (account.impersonate): a reason and the admin's password.
  - Disable, enable (account.edit) and delete (account.delete), apart at
    the end.

  The server checks each request and answers 404 for an account the
  permission does not reach; the page then says so.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import { allDepartments, removeMember, type Department } from '#lib/api/departments.ts';
	import {
		createPasswordLink,
		deleteUser,
		disableUser,
		enableUser,
		endUserSession,
		endUserSessions,
		getUser,
		getUserPanelAccess,
		listUserSessions,
		removeSecondFactor,
		setSystemRole,
		setUserPanelAccess,
		type Membership,
		type PasswordLink,
		type User
	} from '#lib/api/users.ts';
	import { formatDateTime } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { accountStatus, roleName, systemRoleChoices } from '#lib/people/people.ts';
	import PanelAccessEditor from '#lib/people/PanelAccessEditor.svelte';
	import PasswordLinkView from '#lib/people/PasswordLinkView.svelte';
	import { roleList } from '#lib/people/roles-cache.svelte.ts';
	import AppSessions from '#lib/app-sign-in/AppSessions.svelte';
	import SessionsList from '#lib/people/SessionsList.svelte';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { setPageTitle } from '#lib/shell/page.svelte.ts';
	import { can, canWrite, session } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import DangerZone from '#lib/ui/DangerZone.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import { signInMethod } from '#lib/identity/identity.ts';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import UserSheet from '../../UserSheet.svelte';
	import ExtensionSection from './ExtensionSection.svelte';
	import MembershipDialog from './MembershipDialog.svelte';
	import SignInAsDialog from './SignInAsDialog.svelte';

	const allowed = can('account.view');
	const id = $derived(page.params.id ?? '');
	const meId = session.user?.id ?? '';
	const self = $derived(id === meId);

	let user = $state.raw<User | null>(null);
	let loadError = $state<string | null>(null);
	let notFound = $state(false);
	let appSessionsRevision = $state(0);

	async function load() {
		try {
			user = await getUser(id);
			loadError = null;
			notFound = false;
		} catch (err) {
			if (err instanceof ApiError && err.status === 404) notFound = true;
			else loadError = err instanceof Error && err.message ? err.message : t('users.load_failed');
		}
	}

	$effect(() => {
		if (!allowed) return;
		void id;
		untrack(() => {
			user = null;
			void load();
			void roleList.load();
		});
	});

	$effect(() => setPageTitle(user?.display_name ?? null));

	let departments = $state.raw<Department[]>([]);
	$effect(() => {
		if (!allowed || !can('department.view')) return;
		const ctrl = new AbortController();
		allDepartments(ctrl.signal).then(
			(list) => (departments = list),
			() => (departments = [])
		);
		return () => ctrl.abort();
	});

	/* ── What the person may do here; the server decides per account ── */

	const canEdit = $derived(canWrite('account.edit') && !self);
	const canDelete = $derived(canWrite('account.delete') && !self);
	const canMembers = $derived(canWrite('department.members') && !self);
	const canSessions = $derived(can('account.sessions') && !self);
	const canImpersonate = $derived(canWrite('account.impersonate') && !self && user?.status === 'active');
	const canSystemRole = $derived(session.isOwner && !session.impersonation);
	const canSeeAccess = $derived(can('role.view'));
	const canEditAccess = $derived(canWrite('role.edit') && !self);
	const canAudit = can('audit.view');

	/* ── Sheets, dialogs and the lines that say what happened ── */

	let editing = $state(false);
	let accessOpen = $state(false);
	/** How many sections the account's own rows cap; null while not known */
	let accessCapped = $state<number | null>(null);

	async function loadAccess() {
		try {
			accessCapped = Object.keys((await getUserPanelAccess(id)).sections).length;
		} catch {
			accessCapped = null;
		}
	}

	$effect(() => {
		if (!allowed || !can('role.view')) return;
		void id;
		untrack(() => void loadAccess());
	});
	let membership = $state<{ departments: Pick<Department, 'id' | 'name'>[]; role?: string } | null>(null);
	let signInAs = $state(false);
	let passwordLink = $state.raw<PasswordLink | null>(null);
	let systemRole = $state('');
	let systemLine = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({
		message: '',
		tone: 'neutral'
	});
	let membersLine = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({
		message: '',
		tone: 'neutral'
	});
	let busy = $state('');

	$effect(() => {
		const role = user?.system_role ?? '';
		untrack(() => (systemRole = role));
	});

	const freeDepartments = $derived(
		departments.filter((d) => !user?.memberships.some((m) => m.department_id === d.id))
	);

	const failed = (err: unknown, fallback: string) => {
		const text = failureText(err, fallback);
		if (text) toast.error(text);
	};

	async function makeLink() {
		if (!user) return;
		busy = 'link';
		try {
			// An account with an address gets the link by mail too, when the server can send mail
			passwordLink = await createPasswordLink(user.id, !!user.email);
		} catch (err) {
			failed(err, t('users.action_failed'));
		} finally {
			busy = '';
		}
	}

	async function dropFactor() {
		if (!user) return;
		const ok = await confirm({
			title: t('users.remove_factor_title'),
			message: t('users.remove_factor_confirm', { name: user.display_name }),
			confirmLabel: t('users.remove_factor'),
			danger: true
		});
		if (!ok) return;
		busy = 'factor';
		try {
			const target = user.id;
			user = await withStepUp(() => removeSecondFactor(target));
			toast.success(t('users.factor_removed', { name: user.display_name }));
		} catch (err) {
			failed(err, t('users.action_failed'));
		} finally {
			busy = '';
		}
	}

	async function saveSystemRole() {
		if (!user) return;
		busy = 'system';
		try {
			user = await setSystemRole(user.id, systemRole);
			systemLine = { message: t('users.system_role_saved'), tone: 'ok' };
		} catch (err) {
			systemLine = { message: failureText(err, t('users.action_failed')) ?? '', tone: 'error' };
		} finally {
			busy = '';
		}
	}

	async function leave(m: Membership) {
		if (!user) return;
		const ok = await confirm({
			title: t('users.remove_membership_title'),
			message: t('users.remove_membership_confirm', {
				name: user.display_name,
				department: m.department_name
			}),
			confirmLabel: t('users.remove_membership'),
			danger: true
		});
		if (!ok) return;
		try {
			await removeMember(m.department_id, user.id);
			membersLine = {
				message: t('users.membership_removed', { name: user.display_name, department: m.department_name }),
				tone: 'ok'
			};
			void load();
		} catch (err) {
			membersLine = { message: failureText(err, t('users.action_failed')) ?? '', tone: 'error' };
		}
	}

	async function setDisabled(disable: boolean) {
		if (!user) return;
		if (disable) {
			const ok = await confirm({
				title: t('users.disable_title'),
				message: t('users.disable_confirm', { name: user.display_name }),
				confirmLabel: t('users.disable'),
				confirmIcon: ICONS.disable,
				danger: true
			});
			if (!ok) return;
		}
		busy = 'status';
		try {
			user = await (disable ? disableUser(user.id) : enableUser(user.id));
			toast.success(t(disable ? 'users.disabled_done' : 'users.enabled_done', { name: user.display_name }));
		} catch (err) {
			failed(err, t('users.action_failed'));
		} finally {
			busy = '';
		}
	}

	async function remove() {
		if (!user) return;
		const ok = await confirm({
			title: t('users.delete_title'),
			message: t('users.delete_confirm', { name: user.display_name }),
			confirmLabel: t('users.delete'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		busy = 'delete';
		try {
			await deleteUser(user.id);
			toast.success(t('users.deleted_done', { name: user.display_name }));
			// eslint-disable-next-line svelte/no-navigation-without-resolve
			void goto(link('/admin/people'));
		} catch (err) {
			failed(err, t('users.action_failed'));
		} finally {
			busy = '';
		}
	}

	/* ── Parts ── */

	const facts = $derived(
		user
			? [
					{ label: t('users.username'), value: user.username },
					{ label: t('users.email'), value: user.email },
					{ label: t('users.col_status'), value: statusFact },
					{
						label: t('identity.signs_in_with'),
						value: t(signInMethod(user).key, signInMethod(user).values)
					},
					{ label: t('users.col_second_factor'), value: factorFact },
					{
						label: t('users.password'),
						value: user.has_password
							? t('users.password_set', { date: formatDateTime(user.password_changed_at, { empty: '' }) })
							: t('users.password_none')
					},
					{ label: t('users.language'), value: user.language, empty: t('users.language_default') },
					{ label: t('users.time_zone'), value: user.time_zone, empty: t('users.zone_default') },
					{ label: t('users.col_last_sign_in'), value: lastFact },
					{ label: t('users.created'), value: createdFact }
				]
			: []
	);

	const systemOptions = $derived(
		systemRoleChoices(roleList.list).map((r) => ({
			value: r,
			label: r ? roleName(r, roleList.list, t) : t('users.system_role_none')
		}))
	);

	const membershipColumns = $derived<Column<Membership>[]>([
		{ id: 'department', label: t('users.department'), cell: deptCell, primary: true },
		{ id: 'role', label: t('users.role'), cell: roleCell },
		...(canMembers
			? [
					{
						id: 'actions',
						label: t('users.actions'),
						labelHidden: true,
						cell: memberActions,
						align: 'actions' as const
					}
				]
			: [])
	]);
</script>

{#snippet statusFact()}{#if user}{@const s = accountStatus(user)}<Status
			tone={s.tone}
			label={t(s.key)}
		/>{/if}{/snippet}
{#snippet factorFact()}<Status
		tone={user?.second_factor ? 'good' : 'neutral'}
		label={user?.second_factor ? t('users.factor_on') : t('users.factor_off')}
	/>{/snippet}
{#snippet lastFact()}<Time value={user?.last_sign_in_at} empty={t('users.never')} />{/snippet}
{#snippet createdFact()}<Time value={user?.created_at} relative={false} kind="date" />{/snippet}

{#snippet deptCell(m: Membership)}{m.department_name}{/snippet}
{#snippet roleCell(m: Membership)}{m.role_label}{/snippet}
{#snippet memberActions(m: Membership)}
	<MenuButton kebab label={t('users.membership_actions', { department: m.department_name })}>
		<MenuItem
			icon={ICONS.edit}
			onselect={() =>
				(membership = { departments: [{ id: m.department_id, name: m.department_name }], role: m.role })}
			>{t('users.change_role_menu')}</MenuItem
		>
		<MenuItem icon={ICONS.unlink} danger onselect={() => void leave(m)}
			>{t('users.remove_membership_menu')}</MenuItem
		>
	</MenuButton>
{/snippet}

{#if !allowed}
	<NoAccess />
{:else if notFound}
	<div class="page">
		<div class="page-head"><h1>{t('users.not_found_title')}</h1></div>
		<p>{t('users.not_found')}</p>
		<p><Button href={link('/admin/people')} icon={ICONS.open}>{t('users.back_to_list')}</Button></p>
	</div>
{:else if loadError}
	<div class="page"><States kind="error" message={loadError} onretry={() => void load()} /></div>
{:else if !user}
	<div class="page"><States kind="loading" message={t('users.loading_one')} /></div>
{:else}
	<div class="page user-page">
		<div class="page-head">
			<h1>{user.display_name}</h1>
			<div class="page-actions">
				{#if canEdit}
					<Button class="edit-user" variant="primary" icon={ICONS.edit} onclick={() => (editing = true)}
						>{t('users.edit')}</Button
					>
				{/if}
				{#if canEdit || canImpersonate || canAudit}
					<MenuButton class="more-actions" label={t('users.more')}>
						{#if canEdit && user.identity_source === 'local'}
							<MenuItem class="act-link" icon={ICONS.link} haspopup="dialog" onselect={() => void makeLink()}
								>{t('users.password_link_menu')}</MenuItem
							>
						{/if}
						{#if canEdit && user.second_factor}
							<MenuItem class="act-factor" icon={ICONS.password} onselect={() => void dropFactor()}
								>{t('users.remove_factor_menu')}</MenuItem
							>
						{/if}
						{#if canImpersonate}
							<MenuItem
								class="act-sign-in-as"
								icon={ICONS.user}
								haspopup="dialog"
								onselect={() => (signInAs = true)}>{t('users.sign_in_as_menu')}</MenuItem
							>
						{/if}
						{#if canAudit}
							<MenuItem
								class="act-audit"
								icon={ICONS.history}
								href={link(
									`/admin/settings/logs?target_type=account&target_id=${encodeURIComponent(user.id)}`
								)}>{t('users.audit_menu')}</MenuItem
							>
						{/if}
					</MenuButton>
				{/if}
			</div>
			<p class="page-description">
				{self ? t('users.this_is_you') : t('users.detail_description', { username: user.username })}
			</p>
		</div>

		<div class="page-cols">
			<div class="page-main">
				<section class="section" aria-labelledby="user-facts-title">
					<h2 id="user-facts-title">{t('users.facts_title')}</h2>
					<Facts items={facts} />
				</section>

				{#if can('extension.view')}
					<ExtensionSection {user} {departments} />
				{/if}

				<section class="section" id="departments" aria-labelledby="user-departments-title">
					<div class="section-head">
						<h2 id="user-departments-title">{t('users.departments_title')}</h2>
						{#if canMembers && freeDepartments.length}
							<Button
								class="add-membership"
								size="sm"
								icon={ICONS.add}
								onclick={() => (membership = { departments: freeDepartments })}
								>{t('users.add_membership_menu')}</Button
							>
						{/if}
					</div>
					<p class="section-note">{t('users.departments_note')}</p>
					<Table
						rows={user.memberships}
						columns={membershipColumns}
						key={(m) => m.department_id}
						label={t('users.departments_title')}
						emptyText={t('users.no_department')}
					/>
					<FormStatus message={membersLine.message} tone={membersLine.tone} />
				</section>

				<section class="section" id="system-role" aria-labelledby="user-system-title">
					<h2 id="user-system-title">{t('users.system_role')}</h2>
					<p class="section-note">{t('users.system_role_note')}</p>
					{#if canSystemRole && !self}
						<div class="inline-controls">
							<Select
								class="system-role-select"
								width="medium"
								aria-label={t('users.system_role')}
								options={systemOptions}
								bind:value={systemRole}
							/>
							<Button
								class="save-system-role"
								busy={busy === 'system'}
								disabled={systemRole === user.system_role}
								onclick={() => void saveSystemRole()}>{t('users.system_role_save')}</Button
							>
							<FormStatus message={systemLine.message} tone={systemLine.tone} />
						</div>
					{:else}
						<p>{user.system_role ? user.system_role_label : t('users.system_role_none')}</p>
					{/if}
				</section>

				{#if canSeeAccess}
					<section class="section" id="panel-access" aria-labelledby="user-access-title">
						<div class="section-head">
							<h2 id="user-access-title">{t('access.title')}</h2>
							<Button class="open-access" size="sm" icon={ICONS.settings} onclick={() => (accessOpen = true)}
								>{canEditAccess ? t('access.change_menu') : t('access.show_menu')}</Button
							>
						</div>
						<p class="section-note">{t('access.account_note')}</p>
						<p class="access-summary">
							{accessCapped === null
								? t('common.loading')
								: accessCapped
									? tn('access.capped_one', 'access.capped_other', accessCapped)
									: t('access.none_capped')}
						</p>
					</section>
				{/if}

				{#if canSessions}
					<section class="section" id="sessions" aria-labelledby="user-sessions-title">
						<h2 id="user-sessions-title">{t('sessions.title')}</h2>
						<SessionsList
							label={t('sessions.title')}
							load={() => listUserSessions(id)}
							end={canWrite('account.sessions') ? (sid) => endUserSession(id, sid) : undefined}
							endAll={canWrite('account.sessions')
								? async () => {
										const n = await endUserSessions(id);
										appSessionsRevision++;
										return n;
									}
								: undefined}
							endAllConfirm={t('sessions.end_all_confirm_other', { name: user.display_name })}
						/>
						<AppSessions
							account={id}
							canRemove={canWrite('account.sessions')}
							revision={appSessionsRevision}
						/>
					</section>
				{/if}

				{#if canEdit || canDelete}
					<DangerZone
						title={t('users.danger_title')}
						rows={[
							...(canEdit
								? [
										user.status === 'active'
											? {
													title: t('users.disable'),
													consequence: t('users.disable_consequence'),
													action: t('users.disable_menu'),
													busy: busy === 'status',
													onclick: () => void setDisabled(true)
												}
											: {
													title: t('users.enable'),
													consequence: t('users.enable_consequence'),
													action: t('users.enable'),
													busy: busy === 'status',
													onclick: () => void setDisabled(false)
												}
									]
								: []),
							...(canDelete
								? [
										{
											title: t('users.delete'),
											consequence: t('users.delete_consequence'),
											action: t('users.delete_menu'),
											busy: busy === 'delete',
											onclick: () => void remove()
										}
									]
								: [])
						]}
					/>
				{/if}
			</div>
		</div>
	</div>

	{#if editing}
		<UserSheet {user} {departments} onclose={() => (editing = false)} onsaved={(u) => (user = u)} />
	{/if}
	{#if membership}
		<MembershipDialog
			name={user.display_name}
			userId={user.id}
			departments={membership.departments}
			role={membership.role}
			onclose={() => (membership = null)}
			onsaved={() => void load()}
		/>
	{/if}
	{#if accessOpen}
		<Sheet
			class="access-sheet"
			title={t('access.title')}
			subtitle={user.display_name}
			onclose={() => {
				accessOpen = false;
				void loadAccess();
			}}
		>
			<p class="section-note">{t('access.account_note')}</p>
			<PanelAccessEditor
				id="user-access"
				load={() => getUserPanelAccess(id)}
				save={canEditAccess ? (rows) => setUserPanelAccess(id, rows) : undefined}
			/>
		</Sheet>
	{/if}
	{#if signInAs}
		<SignInAsDialog {user} onclose={() => (signInAs = false)} />
	{/if}
	{#if passwordLink}
		<Dialog
			class="password-link-dialog"
			title={t('users.password_link_title')}
			onclose={() => (passwordLink = null)}
		>
			<PasswordLinkView link={passwordLink} name={user.display_name} email={user.email} />
			{#snippet footer()}
				<Button variant="primary" onclick={() => (passwordLink = null)}>{t('users.done')}</Button>
			{/snippet}
		</Dialog>
	{/if}
	<StepUpHost />
{/if}

<style>
	.inline-controls {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-2) var(--space-3);
	}
	.section p {
		margin: 0;
	}
	.section-note {
		margin-block-end: var(--space-3);
	}
</style>
