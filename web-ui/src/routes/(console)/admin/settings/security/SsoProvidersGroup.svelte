<!--
  Single sign-on (OpenID Connect) providers inside Settings > Sign-in and security.
  Requires integration.view; Add/Edit/Remove require integration.edit.
  Step-up dialogs are hosted once on the parent section page.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import { deleteOidcProvider, listOidcProviders, type OidcProvider } from '#lib/api/identity.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import ProviderSheet from '#lib/identity/ProviderSheet.svelte';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';

	let { canEdit }: { canEdit: boolean } = $props();

	let rows = $state.raw<OidcProvider[]>([]);
	let total = $state(0);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		loading = true;
		try {
			const page = await listOidcProviders({ limit: 100, offset: 0 });
			if (gen !== generation) return;
			rows = page.items;
			total = page.total;
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('identity.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	let editing = $state<OidcProvider | null | undefined>(undefined);

	function saved(p: OidcProvider) {
		toast.success(t('identity.saved_named', { name: p.name }));
		void load();
	}

	async function remove(p: OidcProvider) {
		const ok = await confirm({
			title: t('identity.remove_title'),
			message: t('identity.remove_confirm', { name: p.name }),
			confirmLabel: t('identity.remove'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await withStepUp(() => deleteOidcProvider(p.id));
			toast.success(t('identity.removed_named', { name: p.name }));
			void load();
		} catch (err) {
			const message = failureText(err, t('identity.remove_failed'));
			if (message) toast.error(message);
		}
	}

	const columns = $derived<Column<OidcProvider>[]>([
		{ id: 'name', label: t('identity.name'), cell: nameCell, primary: true, minWidth: '12rem' },
		{ id: 'state', label: t('identity.state'), cell: stateCell, class: 'col-nowrap' },
		{ id: 'accounts', label: t('identity.accounts'), cell: accountsCell, class: 'col-nowrap' },
		{
			id: 'actions',
			label: t('identity.actions'),
			labelHidden: true,
			cell: actionsCell,
			align: 'actions' as const
		}
	]);
</script>

{#snippet nameCell(p: OidcProvider)}{p.name}<span class="cell-sub mono">{p.issuer_url}</span>{/snippet}
{#snippet stateCell(p: OidcProvider)}<Status
		tone={p.enabled ? 'good' : 'neutral'}
		label={p.enabled ? t('identity.state_on') : t('identity.state_off')}
	/>{/snippet}
{#snippet accountsCell(p: OidcProvider)}<CountLine
		text={t(pluralKey('identity.accounts_one', 'identity.accounts_other', p.linked_accounts))}
		values={{ count: p.linked_accounts }}
	/>{/snippet}
{#snippet actionsCell(p: OidcProvider)}
	{#if canEdit}
		<MenuButton kebab label={t('identity.actions_for', { name: p.name })}>
			<MenuItem icon={ICONS.edit} onselect={() => (editing = p)}>{t('identity.edit')}</MenuItem>
			<MenuItem class="act-remove" icon={ICONS.delete} danger onselect={() => void remove(p)}
				>{t('identity.remove_menu')}</MenuItem
			>
		</MenuButton>
	{/if}
{/snippet}

<SettingsGroup id="sso-directory" title={t('identity.providers_title')} level={3} class="is-wide-group">
	{#snippet actions()}
		{#if canEdit}
			<Button class="add-provider" size="sm" icon={ICONS.add} onclick={() => (editing = null)}
				>{t('identity.add_provider')}</Button
			>
		{/if}
	{/snippet}
	<div id="sso-title" class="providers-table group-body">
		{#if !loading && !loadError && total > 0}
			<div class="list-count" aria-live="polite">
				<CountLine
					text={t(pluralKey('identity.providers_one', 'identity.providers_other', total))}
					values={{ count: total }}
				/>
			</div>
		{/if}
		<Table
			{rows}
			{columns}
			key={(p) => p.id}
			label={t('identity.providers_title')}
			loading={loading && !rows.length}
			loadingText={t('identity.loading')}
			error={loadError}
			onretry={() => void load()}
			emptyText={t('identity.providers_empty')}
			onrowclick={canEdit ? (p: OidcProvider) => (editing = p) : undefined}
		/>
	</div>
</SettingsGroup>

{#if editing !== undefined}
	<ProviderSheet
		provider={editing}
		onclose={() => (editing = undefined)}
		onsaved={saved}
		oniconchange={(id, icon) => (rows = rows.map((row) => (row.id === id ? { ...row, ...icon } : row)))}
	/>
{/if}

<style>
	.list-count {
		margin-bottom: var(--space-2);
	}
	.providers-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
		overflow-wrap: anywhere;
	}
	.providers-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
