<!--
  The person's extension on an account's page (extension.view): its number
  and name with a link to its page, its devices and outbound caller ID; or,
  without one, Add extension (extension.edit), which opens the extension
  sheet with the account filled in (GET /api/extensions?account_id=).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { Department } from '#lib/api/departments.ts';
	import { extensionOfAccount, type Extension } from '#lib/api/extensions.ts';
	import type { User } from '#lib/api/users.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import States from '#lib/ui/States.svelte';
	import { ICONS } from '#lib/util/display.ts';
	import ExtensionSheet from '../../extensions/ExtensionSheet.svelte';

	interface Props {
		user: User;
		departments: readonly Department[];
	}

	let { user, departments }: Props = $props();

	const canAdd = canWrite('extension.edit');

	let extension = $state.raw<Extension | null>(null);
	let loaded = $state(false);
	let loadError = $state<string | null>(null);
	let adding = $state(false);

	async function load(id: string) {
		try {
			extension = await extensionOfAccount(id);
			loadError = null;
		} catch {
			loadError = t('extensions.person_failed');
		} finally {
			loaded = true;
		}
	}

	$effect(() => {
		const id = user.id;
		untrack(() => void load(id));
	});

	/** Departments the account belongs to come first: an extension belongs to one of them */
	const offered = $derived(
		user.system_role
			? departments
			: departments.filter((d) => user.memberships.some((m) => m.department_id === d.id))
	);

	const facts = $derived(
		extension
			? [
					{ label: t('extensions.number'), value: numberFact },
					{
						label: t('extensions.col_devices'),
						value: tn('extensions.devices_one', 'extensions.devices_other', extension.devices)
					},
					{
						label: t('extensions.caller_id'),
						value: extension.outbound_caller_id,
						empty: t('extensions.caller_id_main')
					}
				]
			: []
	);
</script>

{#snippet numberFact()}{#if extension}<a
			href={link(`/admin/people/extensions/${encodeURIComponent(extension.id)}`)}
			>{extension.number} {extension.name}</a
		>{/if}{/snippet}

<section class="section" id="extension" aria-labelledby="user-extension-title">
	<div class="section-head">
		<h2 id="user-extension-title">{t('extensions.person_title')}</h2>
		{#if loaded && !extension && !loadError && canAdd && offered.length}
			<Button class="add-person-extension" size="sm" icon={ICONS.add} onclick={() => (adding = true)}
				>{t('extensions.add')}</Button
			>
		{/if}
	</div>
	{#if loadError}
		<States kind="error" message={loadError} onretry={() => void load(user.id)} />
	{:else if !loaded}
		<States kind="loading" message={t('extensions.loading_one')} />
	{:else if extension}
		<Facts items={facts} />
	{:else}
		<p class="person-none">{t('extensions.person_none')}</p>
	{/if}
</section>

{#if adding}
	<ExtensionSheet
		extension={null}
		departments={offered}
		account={user}
		onclose={() => (adding = false)}
		onsaved={(x) => (extension = x)}
	/>
{/if}

<style>
	.person-none {
		margin: 0;
		color: var(--text-muted);
	}
</style>
