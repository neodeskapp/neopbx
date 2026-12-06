<!--
  Add or change a phonebook entry: names, company, mail address and one
  number per kind. Numbers may be written as people dial them; the server
  stores them in E.164 and says what it refused next to the form.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import {
		createPhonebookEntry,
		NUMBER_KINDS,
		updatePhonebookEntry,
		type NumberKind,
		type PhonebookEntry,
		type PhonebookScope
	} from '#lib/api/phonebook.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { KIND_KEY } from './contacts.ts';

	let {
		open = $bindable(false),
		scope,
		entry,
		onsaved
	}: {
		open?: boolean;
		scope: PhonebookScope;
		entry: PhonebookEntry | null;
		onsaved: (e: PhonebookEntry, created: boolean) => void;
	} = $props();

	let first = $state('');
	let last = $state('');
	let company = $state('');
	let email = $state('');
	let numbers = $state<Record<NumberKind, string>>({ work: '', mobile: '', home: '', fax: '', other: '' });
	let busy = $state(false);
	let error = $state('');

	$effect(() => {
		if (!open) return;
		first = entry?.first_name ?? '';
		last = entry?.last_name ?? '';
		company = entry?.company ?? '';
		email = entry?.email ?? '';
		const n: Record<NumberKind, string> = { work: '', mobile: '', home: '', fax: '', other: '' };
		for (const x of entry?.numbers ?? []) n[x.kind] = x.number;
		numbers = n;
		error = '';
	});

	async function save() {
		busy = true;
		error = '';
		const body = {
			first_name: first,
			last_name: last,
			company,
			email,
			numbers: NUMBER_KINDS.filter((k) => numbers[k].trim()).map((k) => ({
				kind: k,
				number: numbers[k].trim()
			}))
		};
		try {
			const saved = entry
				? await updatePhonebookEntry(entry.id, body)
				: await createPhonebookEntry(scope, body);
			open = false;
			onsaved(saved, !entry);
		} catch (err) {
			error = err instanceof ApiError ? err.message : t('webcaller.contacts.save_failed');
		} finally {
			busy = false;
		}
	}
</script>

<Sheet
	bind:open
	title={entry ? t('webcaller.contacts.edit_title') : t('webcaller.contacts.add')}
	subtitle={scope === 'company'
		? t('webcaller.contacts.company_book')
		: t('webcaller.contacts.personal_book')}
>
	<form
		id="contact-form"
		class="form"
		onsubmit={(e) => {
			e.preventDefault();
			void save();
		}}
	>
		<Field label={t('webcaller.contacts.first_name')}>
			{#snippet children(c)}<Input
					id={c.id}
					describedby={c.describedby}
					bind:value={first}
					autocomplete="off"
				/>{/snippet}
		</Field>
		<Field label={t('webcaller.contacts.last_name')}>
			{#snippet children(c)}<Input
					id={c.id}
					describedby={c.describedby}
					bind:value={last}
					autocomplete="off"
				/>{/snippet}
		</Field>
		<Field label={t('webcaller.contacts.company')}>
			{#snippet children(c)}<Input
					id={c.id}
					describedby={c.describedby}
					bind:value={company}
					autocomplete="off"
				/>{/snippet}
		</Field>
		<Field label={t('webcaller.contacts.email')}>
			{#snippet children(c)}<Input
					id={c.id}
					describedby={c.describedby}
					type="email"
					bind:value={email}
					autocomplete="off"
				/>{/snippet}
		</Field>
		{#each NUMBER_KINDS as k (k)}
			<Field label={t(KIND_KEY[k])} hint={k === 'work' ? t('webcaller.contacts.number_hint') : undefined}>
				{#snippet children(c)}<Input
						id={c.id}
						describedby={c.describedby}
						type="tel"
						inputmode="tel"
						bind:value={numbers[k]}
						autocomplete="off"
					/>{/snippet}
			</Field>
		{/each}
		{#if error}<FormStatus message={error} tone="error" />{/if}
	</form>
	{#snippet footer()}
		<Button variant="ghost" onclick={() => (open = false)}>{t('actions.cancel')}</Button>
		<Button variant="primary" type="submit" form="contact-form" {busy}
			>{entry ? t('webcaller.contacts.save') : t('webcaller.contacts.add')}</Button
		>
	{/snippet}
</Sheet>

<style>
	.form {
		display: flex;
		flex-direction: column;
		gap: var(--space-4);
	}
</style>
