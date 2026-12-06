<!--
  System › Mail texts (docs/system.md): the mails the server sends, in one
  language at a time, with how many of their texts are changed. A row opens
  a sheet with each text, its default and the variables it may use; the
  sheet saves the changes of that language, shows a preview with sample
  values, and takes every change of the mail back. The layout of the mails
  stays one for all.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { listLanguages } from '#lib/api/signin.ts';
	import { listMailTemplates, type MailTemplateItem } from '#lib/api/system.ts';
	import { i18n, t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText } from '#lib/people/step-up.svelte.ts';
	import Field from '#lib/ui/Field.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Table from '#lib/ui/Table.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import MailTemplateSheet from './MailTemplateSheet.svelte';

	let languages = $state.raw<{ value: string; label: string }[]>([]);
	let lang = $state(i18n.lang);
	let items = $state.raw<MailTemplateItem[]>([]);
	let loading = $state(true);
	let error = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const mine = ++generation;
		loading = true;
		try {
			const page = await listMailTemplates(lang);
			if (mine !== generation) return;
			items = page.items;
			error = null;
		} catch (err) {
			if (mine !== generation) return;
			error = failureText(err, t('system.load_failed'));
		} finally {
			if (mine === generation) loading = false;
		}
	}

	$effect(() => {
		untrack(() => {
			void load();
			listLanguages().then(
				(l) => (languages = l.map((x) => ({ value: x.code, label: x.native }))),
				() => (languages = [{ value: lang, label: lang }])
			);
		});
	});

	function changeLang(next: string) {
		lang = next;
		void load();
	}

	let open = $state<MailTemplateItem | null>(null);
	const name = (m: MailTemplateItem) =>
		m.name === 'common' ? t('system.mail.template_common') : m.subject || m.name;

	const columns = $derived<Column<MailTemplateItem>[]>([
		{ id: 'name', label: t('system.mail.col_mail'), cell: nameCell, primary: true },
		{ id: 'changed', label: t('system.mail.col_changed'), cell: changedCell }
	]);
</script>

{#snippet nameCell(m: MailTemplateItem)}<span dir="auto">{name(m)}</span>{/snippet}
{#snippet changedCell(m: MailTemplateItem)}{m.changed === 0
		? t('system.mail.unchanged')
		: t('system.mail.changed_count', { changed: m.changed, total: m.keys })}{/snippet}

<section class="section" aria-labelledby="mail-texts-title">
	<h2 id="mail-texts-title">{t('system.mail.title')}</h2>
	<p class="note">{t('system.mail.desc')}</p>
	<Field label={t('system.mail.language')} hint={t('system.mail.language_hint')} width="medium">
		{#snippet children(f)}<Select
				id={f.id}
				describedby={f.describedby}
				width={f.width}
				options={languages.length ? languages : [{ value: lang, label: lang }]}
				value={lang}
				onchange={(e) => changeLang(e.currentTarget.value)}
			/>{/snippet}
	</Field>
	<Table
		rows={items}
		{columns}
		key={(m) => m.name}
		label={t('system.mail.title')}
		loading={loading && !items.length}
		loadingText={t('common.loading')}
		{error}
		onretry={() => void load()}
		emptyText={t('system.mail.empty')}
		onrowclick={(m) => (open = m)}
	/>
</section>

{#if open}
	<MailTemplateSheet
		name={open.name}
		title={name(open)}
		{lang}
		langName={languages.find((l) => l.value === lang)?.label ?? lang}
		onclose={() => {
			open = null;
			void load();
		}}
	/>
{/if}

<style>
	.section {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.note {
		margin: 0;
		color: var(--text-muted);
		max-width: var(--measure);
	}
</style>
