<!--
  What a lookup provider knows about the other side of a call
  (docs/lookup.md): where the name comes from, the company, the extra
  fields, a link that opens the contact at the provider, and the contact's
  computers with a link each that opens a remote session in NeoDesk. Links
  open in a new tab and carry no credentials: the provider's own sign-in
  applies there. Nothing is shown for a contact without anything to add.
-->
<script lang="ts">
	import type { LookupContact } from '#lib/api/lookup.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Facts, { type Fact } from '#lib/ui/Facts.svelte';
	import Icon from '#lib/ui/Icon.svelte';
	import ListRow from '#lib/ui/ListRow.svelte';
	import RowList from '#lib/ui/RowList.svelte';
	import Status from '#lib/ui/Status.svelte';
	import { deviceState } from './contact.ts';

	let { contact }: { contact: LookupContact } = $props();

	const facts = $derived<Fact[]>([
		...(contact.company ? [{ label: t('webcaller.contact.company'), value: contact.company }] : []),
		...(contact.email ? [{ label: t('webcaller.contact.email'), value: contact.email }] : []),
		...contact.fields.map((f) => ({ label: f.label, value: f.value }))
	]);
</script>

<section class="contact" aria-labelledby="contact-from">
	<p id="contact-from" class="from">
		{t('webcaller.contact.from', { provider: contact.provider_name })}
		{#if contact.open_url}
			<a href={contact.open_url} target="_blank" rel="noopener noreferrer"
				>{t('webcaller.contact.open', { provider: contact.provider_name })}<Icon name="open_in_new" /></a
			>
		{/if}
	</p>
	{#if facts.length}<Facts items={facts} label={t('webcaller.contact.details')} />{/if}
	{#if contact.devices.length}
		<h3>{t('webcaller.contact.devices')}</h3>
		<RowList label={t('webcaller.contact.devices')}>
			{#each contact.devices as d (d.id)}
				{@const st = deviceState(d)}
				<ListRow title={d.name}>
					{#snippet sub()}<Status tone={st.tone} label={t(st.key)} />{/snippet}
					{#snippet actions()}
						{#if d.open_url}
							<a
								class="connect"
								href={d.open_url}
								target="_blank"
								rel="noopener noreferrer"
								aria-label={t('webcaller.contact.connect_to', { device: d.name })}
								><Icon name="open_in_new" />{t('webcaller.contact.connect')}</a
							>
						{/if}
					{/snippet}
				</ListRow>
			{/each}
		</RowList>
	{/if}
</section>

<style>
	.contact {
		display: flex;
		flex-direction: column;
		gap: var(--space-3);
	}
	.from {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-3);
		align-items: baseline;
		justify-content: center;
		color: var(--text-muted);
	}
	.from a,
	.connect {
		display: inline-flex;
		gap: var(--space-1);
		align-items: center;
		min-height: 44px;
	}
	h3 {
		font-size: var(--text-md);
	}
</style>
