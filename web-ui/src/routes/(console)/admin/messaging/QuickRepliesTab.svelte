<!--
  Quick replies: prepared answers for conversations with contacts, by
  category and language (inventory CHAT-07). chat.edit in a department
  changes its replies; replies for every department need a system role.
  Adding and changing is a sheet; deleting asks first.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		createQuickReply,
		deleteQuickReply,
		listQuickReplies,
		updateQuickReply,
		type ChatQuickReply,
		type QuickReplyInput
	} from '#lib/api/chat.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import Table from '#lib/ui/Table.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import Textarea from '#lib/ui/Textarea.svelte';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	let rows = $state.raw<ChatQuickReply[]>([]);
	let loading = $state(true);
	let error = $state<string | null>(null);
	let search = $state('');
	let editing = $state.raw<ChatQuickReply | null>(null);
	let open = $state(false);
	let form = $state<QuickReplyInput>({ category: '', language: '', title: '', body: '' });
	let busy = $state(false);
	let formError = $state('');

	async function load() {
		try {
			rows = (await listQuickReplies({ search: search.trim() || undefined })).items;
			error = null;
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('chat.quick.load_failed');
		} finally {
			loading = false;
		}
	}
	$effect(() => {
		void search;
		const id = setTimeout(() => untrack(() => void load()), 250);
		return () => clearTimeout(id);
	});

	function edit(r: ChatQuickReply | null) {
		editing = r;
		form = r
			? { category: r.category, language: r.language, title: r.title, body: r.body }
			: { category: '', language: '', title: '', body: '' };
		formError = '';
		open = true;
	}

	async function save(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		formError = '';
		try {
			const out = editing ? await updateQuickReply(editing.id, form) : await createQuickReply(form);
			rows = editing ? rows.map((x) => (x.id === out.id ? out : x)) : [...rows, out];
			toast.success(
				editing ? t('chat.quick.saved', { title: out.title }) : t('chat.quick.added', { title: out.title })
			);
			open = false;
		} catch (err) {
			formError = err instanceof Error && err.message ? err.message : t('chat.quick.save_failed');
		} finally {
			busy = false;
		}
	}

	async function remove(r: ChatQuickReply) {
		const ok = await confirm({
			title: t('chat.quick.delete_title', { title: r.title }),
			confirmLabel: t('chat.quick.delete'),
			danger: true
		});
		if (!ok) return;
		try {
			await deleteQuickReply(r.id);
			rows = rows.filter((x) => x.id !== r.id);
			toast.success(t('chat.quick.deleted', { title: r.title }));
		} catch (err) {
			toast.error(err instanceof Error && err.message ? err.message : t('chat.quick.save_failed'));
		}
	}

	const columns = $derived<Column<ChatQuickReply>[]>([
		{ id: 'title', label: t('chat.quick.title'), cell: titleCell, primary: true },
		{ id: 'category', label: t('chat.quick.category'), cell: categoryCell },
		{ id: 'language', label: t('chat.quick.language'), cell: languageCell },
		{ id: 'scope', label: t('chat.quick.scope'), cell: scopeCell },
		{
			id: 'actions',
			label: t('chat.quick.actions'),
			labelHidden: true,
			cell: actionsCell,
			align: 'actions' as const
		}
	]);
</script>

{#snippet titleCell(r: ChatQuickReply)}{r.title}<span class="cell-sub">{r.body.slice(0, 80)}</span>{/snippet}
{#snippet categoryCell(r: ChatQuickReply)}{r.category}{/snippet}
{#snippet languageCell(r: ChatQuickReply)}{r.language || t('chat.quick.any_language')}{/snippet}
{#snippet scopeCell(r: ChatQuickReply)}{r.department_id
		? t('chat.quick.own_department')
		: t('chat.quick.every_department')}{/snippet}
{#snippet actionsCell(r: ChatQuickReply)}{#if r.can_edit}<MenuButton
			label={t('chat.quick.reply_actions', { title: r.title })}
			kebab
			align="end"
		>
			<MenuItem icon="edit" haspopup="dialog" onselect={() => edit(r)}>{t('chat.quick.edit')}</MenuItem>
			<MenuItem icon="delete" danger haspopup="dialog" onselect={() => void remove(r)}
				>{t('chat.quick.delete_ellipsis')}</MenuItem
			>
		</MenuButton>{/if}{/snippet}

<div class="quick-tab">
	<div class="tools">
		<SearchField label={t('chat.quick.search')} bind:value={search} small />
		<Button variant="primary" icon="add" onclick={() => edit(null)}>{t('chat.quick.add')}</Button>
	</div>
	<Table
		label={t('chat.settings.tab_quick_replies')}
		{columns}
		{rows}
		key={(r) => r.id}
		{loading}
		{error}
		onretry={() => void load()}
		emptyText={search ? t('chat.quick.none_found') : t('chat.quick.none')}
	/>
</div>

{#if open}
	<Sheet
		title={editing ? t('chat.quick.edit_title', { title: editing.title }) : t('chat.quick.add_title')}
		status={formError}
		statusTone={formError ? 'error' : 'neutral'}
		beforeclose={() => !busy}
		onclose={() => (open = false)}
	>
		<form id="quick-reply" class="quick-form" onsubmit={save} novalidate>
			<Field label={t('chat.quick.title')} required>
				{#snippet children(f)}<Input {...f} maxlength={80} data-autofocus bind:value={form.title} />{/snippet}
			</Field>
			<Field label={t('chat.quick.category')} width="medium">
				{#snippet children(f)}<Input {...f} maxlength={60} bind:value={form.category} />{/snippet}
			</Field>
			<Field label={t('chat.quick.language')} hint={t('chat.quick.language_hint')} width="short">
				{#snippet children(f)}<Input
						{...f}
						maxlength={12}
						autocomplete="off"
						bind:value={form.language}
					/>{/snippet}
			</Field>
			<Field label={t('chat.quick.body')} required>
				{#snippet children(f)}<Textarea {...f} rows={5} maxlength={2000} bind:value={form.body} />{/snippet}
			</Field>
		</form>
		{#snippet footer()}
			<Button class="sheet-footer-start" onclick={() => (open = false)}>{t('common.cancel')}</Button>
			<Button variant="primary" type="submit" form="quick-reply" {busy}
				>{editing ? t('chat.quick.save') : t('chat.quick.add')}</Button
			>
		{/snippet}
	</Sheet>
{/if}

<style>
	.quick-tab {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.tools {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-3);
	}
	.quick-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
</style>
