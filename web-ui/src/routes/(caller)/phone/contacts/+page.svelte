<!--
  Contacts (/phone/contacts): three tabs in the address (?tab=).
  Colleagues: the extensions one may see, with their lamps from the live
  presence, Call or Pick up, and favourites. Personal and Company: the
  phonebooks with search, add and edit in a sheet, delete with a
  question, import from CSV or vCard and export. The company book is
  changed only with phonebook.edit; the server checks every request.
-->
<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { ApiError } from '#lib/api/client.ts';
	import {
		deletePhonebookEntry,
		exportAddress,
		importPhonebook,
		listPhonebook,
		type PhonebookEntry,
		type PhonebookScope
	} from '#lib/api/phonebook.ts';
	import type { PresenceEntry } from '#lib/api/presence.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { ERROR_KEY } from '#lib/softphone/labels.ts';
	import { SoftphoneError } from '#lib/softphone/types.ts';
	import { can } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import FilePicker from '#lib/ui/FilePicker.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuDivider from '#lib/ui/MenuDivider.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Tabs from '#lib/ui/Tabs.svelte';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { caller } from '#lib/webcaller/caller.svelte.ts';
	import ContactSheet from '#lib/webcaller/ContactSheet.svelte';
	import { firstNumber, KIND_KEY } from '#lib/webcaller/contacts.ts';
	import { lamp } from '#lib/webcaller/lamp.ts';

	type Tab = 'colleagues' | 'personal' | 'company';
	const tab = $derived<Tab>(
		((t) => (t === 'personal' || t === 'company' ? t : 'colleagues'))(page.url.searchParams.get('tab'))
	);
	const ready = $derived(caller.phone?.snapshot.registration === 'registered');

	function setTab(id: string) {
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		void goto(link('/phone/contacts' + (id === 'colleagues' ? '' : '?tab=' + id)), {
			replace: true,
			reset: false
		});
	}

	let search = $state('');
	let message = $state('');
	let messageTone = $state<'ok' | 'error'>('ok');

	function say(text: string, tone: 'ok' | 'error' = 'ok') {
		message = text;
		messageTone = tone;
	}

	async function dial(number: string) {
		say('');
		try {
			await caller.dial(number);
			// eslint-disable-next-line svelte/no-navigation-without-resolve
			void goto(link('/phone'));
		} catch (err) {
			say(err instanceof SoftphoneError ? t(ERROR_KEY[err.code]) : t('webcaller.call_failed'), 'error');
		}
	}

	/* Colleagues */
	const colleagues = $derived.by(() => {
		const q = search.trim().toLowerCase();
		const all = caller.colleagues.filter((c) => c.extension_id !== caller.profile?.extension?.id);
		return q ? all.filter((c) => c.name.toLowerCase().includes(q) || c.number.startsWith(q)) : all;
	});

	async function toggleFav(c: PresenceEntry) {
		try {
			const now = await caller.toggleFavourite(c);
			say(
				now
					? t('webcaller.favourites.added', { name: c.name })
					: t('webcaller.favourites.removed', { name: c.name })
			);
		} catch (err) {
			say(err instanceof ApiError && err.message ? err.message : t('webcaller.favourites.failed'), 'error');
		}
	}

	async function pickup(c: PresenceEntry) {
		say('');
		try {
			await caller.pickup(c.number);
			// eslint-disable-next-line svelte/no-navigation-without-resolve
			void goto(link('/phone'));
		} catch (err) {
			say(err instanceof SoftphoneError ? t(ERROR_KEY[err.code]) : t('webcaller.call_failed'), 'error');
		}
	}

	/* Phonebooks */
	let entries = $state.raw<PhonebookEntry[]>([]);
	let total = $state(0);
	let bookState = $state<'loading' | 'ready' | 'error'>('loading');
	let bookError = $state('');
	let gen = 0;
	const scope = $derived<PhonebookScope>(tab === 'company' ? 'company' : 'personal');
	const canWriteBook = $derived(scope === 'personal' || can('phonebook.edit'));

	async function loadBook() {
		if (tab === 'colleagues') return;
		const my = ++gen;
		bookState = 'loading';
		try {
			const res = await listPhonebook({ scope, search: search.trim() || undefined, limit: 200 });
			if (my !== gen) return;
			entries = res.items;
			total = res.total;
			bookState = 'ready';
		} catch (err) {
			if (my !== gen) return;
			bookError = err instanceof ApiError ? err.message : t('webcaller.contacts.load_failed');
			bookState = 'error';
		}
	}

	$effect(() => {
		void [tab, search];
		const timer = setTimeout(() => void loadBook(), search ? 250 : 0);
		return () => clearTimeout(timer);
	});

	let sheetOpen = $state(false);
	let editing = $state.raw<PhonebookEntry | null>(null);

	function add() {
		editing = null;
		sheetOpen = true;
	}

	function edit(e: PhonebookEntry) {
		editing = e;
		sheetOpen = true;
	}

	function saved(e: PhonebookEntry, created: boolean) {
		say(
			created
				? t('webcaller.contacts.added', { name: e.display_name })
				: t('webcaller.contacts.saved', { name: e.display_name })
		);
		void loadBook();
	}

	async function remove(e: PhonebookEntry) {
		const yes = await confirm({
			title: t('webcaller.contacts.delete_title', { name: e.display_name }),
			message: t('webcaller.contacts.delete_message'),
			confirmLabel: t('webcaller.contacts.delete'),
			danger: true
		});
		if (!yes) return;
		try {
			await deletePhonebookEntry(e.id);
			say(t('webcaller.contacts.deleted', { name: e.display_name }));
			void loadBook();
		} catch (err) {
			say(err instanceof ApiError ? err.message : t('webcaller.contacts.delete_failed'), 'error');
		}
	}

	/* Import */
	let importOpen = $state(false);
	let files = $state<FileList | null>(null);
	let importing = $state(false);
	let importError = $state('');

	async function runImport() {
		const file = files?.[0];
		if (!file) {
			importError = t('webcaller.contacts.import_choose');
			return;
		}
		importing = true;
		importError = '';
		try {
			const res = await importPhonebook(scope, file);
			importOpen = false;
			files = null;
			const first = res.skipped[0];
			const text =
				tn('webcaller.contacts.imported_one', 'webcaller.contacts.imported_other', res.created, {
					count: formatNumber(res.created)
				}) +
				(first
					? ' ' +
						tn('webcaller.contacts.skipped_one', 'webcaller.contacts.skipped_other', res.skipped.length, {
							count: formatNumber(res.skipped.length),
							line: first.line,
							reason: first.message
						})
					: '');
			if (first) toast.warning(text);
			else toast.success(text);
			void loadBook();
		} catch (err) {
			importError = err instanceof ApiError ? err.message : t('webcaller.contacts.import_failed');
		} finally {
			importing = false;
		}
	}
</script>

<div class="np-book">
	<div class="page-head">
		<h1>{t('webcaller.nav.contacts')}</h1>
		{#if tab !== 'colleagues' && canWriteBook}
			<div class="page-actions">
				<Button variant="primary" icon="add" onclick={add}>{t('webcaller.contacts.add')}</Button>
				<MenuButton label={t('webcaller.contacts.more')} kebab>
					<MenuItem icon="upload" haspopup="dialog" onselect={() => (importOpen = true)}
						>{t('webcaller.contacts.import')}</MenuItem
					>
					<MenuDivider />
					<MenuItem icon="download" href={exportAddress(scope, 'csv')} download
						>{t('webcaller.contacts.export_csv')}</MenuItem
					>
					<MenuItem icon="download" href={exportAddress(scope, 'vcard')} download
						>{t('webcaller.contacts.export_vcard')}</MenuItem
					>
				</MenuButton>
			</div>
		{/if}
	</div>

	<Tabs
		label={t('webcaller.nav.contacts')}
		value={tab}
		onchange={setTab}
		tabs={[
			{ id: 'colleagues', label: t('webcaller.contacts.colleagues') },
			{ id: 'personal', label: t('webcaller.contacts.personal') },
			{ id: 'company', label: t('webcaller.contacts.company') }
		]}
	/>

	<SearchField label={t('webcaller.contacts.search')} bind:value={search} />

	{#if message}<FormStatus {message} tone={messageTone} />{/if}

	{#if tab === 'colleagues'}
		{#if caller.colleaguesState === 'loading'}
			<States kind="loading" />
		{:else if caller.colleaguesState === 'error'}
			<States
				kind="error"
				message={t('webcaller.contacts.colleagues_failed')}
				onretry={() => void caller.loadColleagues()}
			/>
		{:else if colleagues.length === 0}
			<States
				kind="empty"
				message={search ? t('webcaller.contacts.no_match') : t('webcaller.contacts.no_colleagues')}
			/>
		{:else}
			<ul class="rows">
				{#each colleagues as c (c.extension_id)}
					{@const l = lamp(c)}
					{@const fav = caller.isFavourite(c.extension_id)}
					<li class="row">
						<div class="what">
							<span class="who">{c.name}</span>
							<span class="meta"
								><span class="mono">{c.number}</span><Status tone={l.tone} label={t(l.key)} /></span
							>
						</div>
						{#if l.pickup}
							<Button
								size="sm"
								icon="call"
								disabled={!ready}
								aria-label={t('webcaller.favourites.pickup_name', { name: c.name })}
								onclick={() => void pickup(c)}>{t('webcaller.favourites.pickup')}</Button
							>
						{:else}
							<Button
								size="sm"
								icon="call"
								disabled={!ready}
								aria-label={t('webcaller.favourites.call_name', { name: c.name })}
								onclick={() => void dial(c.number)}>{t('webcaller.call_button')}</Button
							>
						{/if}
						{#if caller.deviceId}
							<MenuButton label={t('webcaller.contacts.actions_for', { name: c.name })} kebab>
								<MenuItem icon={fav ? 'close' : 'star'} onselect={() => void toggleFav(c)}
									>{fav ? t('webcaller.favourites.remove') : t('webcaller.favourites.add')}</MenuItem
								>
							</MenuButton>
						{/if}
					</li>
				{/each}
			</ul>
		{/if}
	{:else if bookState === 'loading'}
		<States kind="loading" />
	{:else if bookState === 'error'}
		<States kind="error" message={bookError} onretry={() => void loadBook()} />
	{:else if entries.length === 0}
		<States
			kind="empty"
			message={search
				? t('webcaller.contacts.no_match')
				: scope === 'company'
					? t('webcaller.contacts.empty_company')
					: t('webcaller.contacts.empty_personal')}
		/>
	{:else}
		<ul class="rows">
			{#each entries as e (e.id)}
				{@const n = firstNumber(e)}
				<li class="row">
					<div class="what">
						<span class="who">{e.display_name}</span>
						<span class="meta">
							{#if e.company && e.company !== e.display_name}<span>{e.company}</span>{/if}
							{#each e.numbers as x (x.kind)}<span
									>{t(KIND_KEY[x.kind])} <span class="mono">{x.number}</span></span
								>{/each}
						</span>
					</div>
					{#if n}
						<Button
							size="sm"
							icon="call"
							disabled={!ready}
							aria-label={t('webcaller.favourites.call_name', { name: e.display_name })}
							onclick={() => void dial(n)}>{t('webcaller.call_button')}</Button
						>
					{/if}
					<MenuButton label={t('webcaller.contacts.actions_for', { name: e.display_name })} kebab>
						{#each e.numbers.filter((x) => x.kind !== 'fax' && x.number !== n) as x (x.kind)}
							<MenuItem icon="call" disabled={!ready} onselect={() => void dial(x.number)}
								>{t('webcaller.contacts.call_kind', { kind: t(KIND_KEY[x.kind]) })}</MenuItem
							>
						{/each}
						{#if e.can_edit}
							<MenuItem icon="edit" haspopup="dialog" onselect={() => edit(e)}
								>{t('webcaller.contacts.edit')}</MenuItem
							>
							<MenuDivider />
							<MenuItem icon="delete" danger haspopup="dialog" onselect={() => void remove(e)}
								>{t('webcaller.contacts.delete_ask')}</MenuItem
							>
						{/if}
					</MenuButton>
				</li>
			{/each}
		</ul>
		{#if total > entries.length}<p class="muted">
				{t('webcaller.contacts.more_than_shown', { count: formatNumber(entries.length) })}
			</p>{/if}
	{/if}
</div>

<ContactSheet bind:open={sheetOpen} {scope} entry={editing} onsaved={saved} />

<Dialog
	bind:open={importOpen}
	title={scope === 'company'
		? t('webcaller.contacts.import_company')
		: t('webcaller.contacts.import_personal')}
>
	<p>{t('webcaller.contacts.import_hint')}</p>
	<FilePicker
		bind:files
		accept=".csv,.vcf,text/csv,text/vcard"
		aria-label={t('webcaller.contacts.import_file')}
	/>
	{#if importError}<FormStatus message={importError} tone="error" />{/if}
	{#snippet footer()}
		<Button variant="ghost" onclick={() => (importOpen = false)}>{t('actions.cancel')}</Button>
		<Button variant="primary" busy={importing} onclick={() => void runImport()}
			>{t('webcaller.contacts.import_run')}</Button
		>
	{/snippet}
</Dialog>

<style>
	/* The caller's columns have no gutter of their own */
	.np-book {
		padding: var(--np-space-3) var(--np-space-4);
	}
	.rows {
		margin: 0;
		padding: 0;
		list-style: none;
	}
	.row {
		display: flex;
		align-items: center;
		gap: var(--space-2);
		min-height: 56px;
		padding-block: var(--space-2);
		border-bottom: 1px solid var(--rule);
	}
	.what {
		display: flex;
		flex: 1;
		flex-direction: column;
		min-width: 0;
	}
	.who {
		overflow-wrap: anywhere;
	}
	.meta {
		display: flex;
		flex-wrap: wrap;
		gap: 0 var(--space-3);
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.muted {
		color: var(--text-muted);
	}
</style>
