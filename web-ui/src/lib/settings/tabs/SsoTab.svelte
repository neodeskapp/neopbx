<!--
  Settings › Single sign-on (integration.view): the OpenID Connect
  providers people sign in with, in the order of the sign-in buttons. A
  row says whether the sign-in page offers the provider, its issuer and
  how many accounts sign in through it. Add provider (integration.edit)
  and Edit open the sheet (lib/identity/ProviderSheet); Remove… asks
  first, and the server refuses a provider accounts still sign in
  through. Changes ask for the password again when the server wants a
  step-up (StepUpHost).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import { deleteOidcProvider, listOidcProviders, type OidcProvider } from '#lib/api/identity.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import ProviderSheet from '#lib/identity/ProviderSheet.svelte';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';

	const canEdit = canWrite('integration.edit');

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

	/** The provider in the sheet: null adds one, undefined is no sheet */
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

<section class="section sso-tab" aria-labelledby="sso-title">
	<div class="section-head">
		<h2 id="sso-title">{t('identity.providers_title')}</h2>
		{#if canEdit}
			<Button class="add-provider" variant="primary" icon={ICONS.add} onclick={() => (editing = null)}
				>{t('identity.add_provider')}</Button
			>
		{/if}
	</div>
	<p class="section-note">{t('identity.providers_note')}</p>
	{#if !loading && !loadError && total > 0}
		<div class="list-count" aria-live="polite">
			<CountLine
				text={t(pluralKey('identity.providers_one', 'identity.providers_other', total))}
				values={{ count: total }}
			/>
		</div>
	{/if}
	<div class="providers-table">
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
</section>

{#if editing !== undefined}
	<ProviderSheet
		provider={editing}
		onclose={() => (editing = undefined)}
		onsaved={saved}
		oniconchange={(id, icon) => (rows = rows.map((row) => (row.id === id ? { ...row, ...icon } : row)))}
	/>
{/if}
<StepUpHost />

<style>
	.section-head {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-2);
	}
	.section-head h2 {
		margin: 0;
	}
	.section-note {
		max-width: var(--measure);
		color: var(--text-muted);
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
