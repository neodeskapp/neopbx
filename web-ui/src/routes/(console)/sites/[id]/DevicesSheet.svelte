<!--
  The devices of a site (trunk.edit from a system role, device.edit in the
  devices' department): a checklist of the desk phones, adapters and SIP
  devices the site may take, searched by number or name. Only these
  devices may register through the gateway.
-->
<script lang="ts">
	import { allExtensions } from '#lib/api/extensions.ts';
	import { allDevices, setSiteDevices, type Site, type SiteDevice } from '#lib/api/sites.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { deviceChoices, KIND_KEY, type DeviceChoice } from '#lib/sites/sites.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import States from '#lib/ui/States.svelte';

	let {
		site,
		current,
		onclose,
		onsaved
	}: {
		site: Site;
		current: SiteDevice[];
		onclose: () => void;
		onsaved: (list: SiteDevice[]) => void;
	} = $props();

	// svelte-ignore state_referenced_locally
	let chosen = $state<Record<string, boolean>>(Object.fromEntries(current.map((d) => [d.device_id, true])));
	let choices = $state.raw<DeviceChoice[]>([]);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let search = $state('');
	let busy = $state(false);
	let saveError = $state('');

	async function load() {
		loading = true;
		try {
			const [devices, extensions] = await Promise.all([allDevices(), allExtensions({})]);
			const list = deviceChoices(devices, extensions, site);
			// Every box gets a value before it renders: a bound checkbox takes no undefined.
			chosen = Object.fromEntries(list.map((c) => [c.id, chosen[c.id] === true]));
			choices = list;
			loadError = null;
		} catch (err) {
			loadError = err instanceof Error && err.message ? err.message : t('sites.part_failed');
		} finally {
			loading = false;
		}
	}
	$effect(() => void load());

	const shown = $derived.by(() => {
		const q = search.trim().toLowerCase();
		return q ? choices.filter((c) => c.label.toLowerCase().includes(q)) : choices;
	});

	async function save() {
		busy = true;
		saveError = '';
		try {
			const ids = choices.filter((c) => chosen[c.id]).map((c) => c.id);
			onsaved(await setSiteDevices(site.id, ids));
		} catch (err) {
			saveError = err instanceof Error && err.message ? err.message : t('sites.action_failed');
		} finally {
			busy = false;
		}
	}
</script>

<Sheet
	class="site-devices-sheet"
	title={t('sites.choose_title')}
	subtitle={site.name}
	status={saveError}
	statusTone={saveError ? 'error' : 'neutral'}
	beforeclose={() => !busy}
	{onclose}
>
	<p class="note">{t('sites.choose_note')}</p>
	{#if loading}
		<States kind="loading" message={t('common.loading')} />
	{:else if loadError}
		<States kind="error" message={loadError} onretry={() => void load()} />
	{:else if !choices.length}
		<States kind="empty" message={t('sites.choose_none')} />
	{:else}
		<SearchField label={t('search.title')} bind:value={search} />
		<div class="choices" role="group" aria-label={t('sites.choose_title')}>
			{#each shown as c (c.id)}
				<Checkbox
					label={c.label}
					hint={t(KIND_KEY[c.kind] ?? 'extensions.kind_sip')}
					bind:checked={chosen[c.id]}
				/>
			{/each}
		</div>
	{/if}
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" {busy} disabled={loading || !!loadError} onclick={() => void save()}
			>{t('sites.choose_save')}</Button
		>
	{/snippet}
</Sheet>

<style>
	.note {
		margin: 0 0 var(--space-3);
		max-width: var(--measure);
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.choices {
		display: flex;
		flex-direction: column;
		gap: var(--space-1);
		margin-block-start: var(--space-3);
	}
</style>
