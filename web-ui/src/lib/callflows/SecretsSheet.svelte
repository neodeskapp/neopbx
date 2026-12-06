<!--
  The secrets of a flow: values its HTTP requests name as
  {{secret.NAME}}, kept sealed on the server. The list shows names and
  the one host each may go to (#587); a value goes in once (a new value
  replaces the old one) and never comes back. Without a host the server
  takes the host of the draft's requests that name it. Remove asks first.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import { deleteSecret, listSecrets, setSecret } from '#lib/api/callflows.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import Table from '#lib/ui/Table.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';

	interface Props {
		flowId: string;
		canEdit: boolean;
		onclose: () => void;
		onchanged: () => void;
	}

	let { flowId, canEdit, onclose, onchanged }: Props = $props();

	interface Row {
		name: string;
		host: string;
	}

	let rows = $state.raw<Row[]>([]);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let name = $state('');
	let value = $state('');
	let host = $state('');
	let nameError = $state('');
	let status = $state('');
	let tone = $state<'ok' | 'error'>('ok');
	let busy = $state(false);

	async function load() {
		loading = true;
		try {
			rows = await listSecrets(flowId);
			loadError = null;
		} catch (err) {
			loadError = err instanceof ApiError ? err.message : t('callflows.secrets_failed');
		} finally {
			loading = false;
		}
	}

	$effect(() => {
		void flowId;
		void load();
	});

	async function add(e: SubmitEvent) {
		e.preventDefault();
		nameError = /^[a-z][a-z0-9_]{0,39}$/.test(name.trim()) ? '' : t('callflows.secret_name_invalid');
		if (nameError || !value) {
			if (!value) {
				tone = 'error';
				status = t('callflows.secret_value_required');
			}
			return;
		}
		busy = true;
		try {
			await setSecret(flowId, name.trim(), value, host.trim());
			tone = 'ok';
			status = t('callflows.secret_saved', { name: name.trim() });
			name = '';
			value = '';
			host = '';
			onchanged();
			await load();
		} catch (err) {
			tone = 'error';
			status = err instanceof ApiError ? err.message : t('callflows.action_failed');
		} finally {
			busy = false;
		}
	}

	async function remove(r: Row) {
		if (
			!(await confirm({
				title: t('callflows.secret_remove_title', { name: r.name }),
				message: t('callflows.secret_remove_message'),
				confirmLabel: t('callflows.secret_remove'),
				danger: true
			}))
		)
			return;
		try {
			await deleteSecret(flowId, r.name);
			tone = 'ok';
			status = t('callflows.secret_removed', { name: r.name });
			onchanged();
			await load();
		} catch (err) {
			tone = 'error';
			status = err instanceof ApiError ? err.message : t('callflows.action_failed');
		}
	}

	const columns = $derived<Column<Row>[]>([
		{ id: 'name', label: t('callflows.secret_name'), cell: nameCell },
		{ id: 'host', label: t('callflows.secret_host'), cell: hostCell },
		{ id: 'use', label: t('callflows.secret_use'), cell: useCell },
		...(canEdit
			? [
					{
						id: 'actions',
						label: t('callflows.actions'),
						labelHidden: true,
						cell: actionsCell,
						align: 'actions' as const
					}
				]
			: [])
	]);
</script>

{#snippet nameCell(r: Row)}{r.name}{/snippet}
{#snippet hostCell(r: Row)}{r.host}{/snippet}
{#snippet useCell(r: Row)}<code>{`{{secret.${r.name}}}`}</code>{/snippet}
{#snippet actionsCell(r: Row)}
	<Button size="sm" variant="danger-quiet" icon={ICONS.delete} onclick={() => void remove(r)}
		>{t('callflows.secret_remove_short')}</Button
	>
{/snippet}

<Sheet class="secrets-sheet" title={t('callflows.secrets_title')} {onclose}>
	<p class="secrets-about">{t('callflows.secrets_about')}</p>
	<Table
		{rows}
		{columns}
		key={(r) => r.name}
		label={t('callflows.secrets_title')}
		loading={loading && !rows.length}
		loadingText={t('callflows.secrets_loading')}
		error={loadError}
		onretry={() => void load()}
		emptyText={t('callflows.secrets_empty')}
	/>
	{#if canEdit}
		<form class="secret-form" onsubmit={add} novalidate>
			<h3>{t('callflows.secret_add_title')}</h3>
			<Field
				label={t('callflows.secret_name')}
				hint={t('callflows.secret_name_hint')}
				error={nameError || undefined}
				width="medium"
			>
				{#snippet children(f)}<Input {...f} class="secret-name" bind:value={name} />{/snippet}
			</Field>
			<Field label={t('callflows.secret_value')} hint={t('callflows.secret_value_hint')} width="host">
				{#snippet children(f)}<Input
						{...f}
						class="secret-value"
						type="password"
						autocomplete="off"
						bind:value
					/>{/snippet}
			</Field>
			<Field label={t('callflows.secret_host')} hint={t('callflows.secret_host_hint')} width="host">
				{#snippet children(f)}<Input
						{...f}
						class="secret-host"
						autocomplete="off"
						spellcheck="false"
						bind:value={host}
					/>{/snippet}
			</Field>
			<div class="secret-actions">
				<Button type="submit" icon={ICONS.add} {busy}>{t('callflows.secret_add')}</Button>
				<FormStatus message={status} {tone} />
			</div>
		</form>
	{:else}
		<FormStatus message={status} {tone} />
	{/if}
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.close')}</Button>
	{/snippet}
</Sheet>

<style>
	.secrets-about {
		color: var(--text-muted);
		margin: 0 0 var(--space-4);
	}
	.secret-form h3 {
		margin: var(--space-5) 0 var(--space-3);
		font-size: var(--text-md);
	}
	.secret-actions {
		display: flex;
		gap: var(--space-3);
		align-items: center;
	}
</style>
