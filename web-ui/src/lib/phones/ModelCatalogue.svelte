<!--
  Supported phones: the catalogue (GET /api/provisioning/vendors and
  /models) per vendor. For each vendor: whether NeoPBX checks its device
  certificates, its redirect service and SIP PnP, the documents the data
  follows, and what a real phone still has to confirm (the vendor's
  unconfirmed codes, said through UNCONFIRMED_KEY). Then its models with
  the firmware line the files are written for, lines, keys, expansion
  modules, codecs, TLS versions and SRTP; a model a real phone was tested
  on says Tested after its name.
-->
<script lang="ts">
	import type { PhoneModel, PhoneVendor } from '#lib/api/phones.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Disclosure from '#lib/ui/Disclosure.svelte';
	import Empty from '#lib/ui/Empty.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import States from '#lib/ui/States.svelte';
	import Table from '#lib/ui/Table.svelte';
	import type { Column } from '#lib/ui/table.ts';
	import { unconfirmedKeys } from './phones.ts';

	let { vendors, models }: { vendors: readonly PhoneVendor[]; models: readonly PhoneModel[] } = $props();

	const redirectName = (r: string) =>
		r === 'yealink-rps'
			? t('phones.redirect_yealink_rps')
			: r === 'snom-sraps'
				? t('phones.redirect_snom_sraps')
				: '';

	const columns = $derived<Column<PhoneModel>[]>([
		{ id: 'name', label: t('phones.col_model'), cell: nameCell, primary: true },
		{ id: 'firmware', label: t('phones.firmware'), cell: firmwareCell, class: 'col-nowrap' },
		{ id: 'lines', label: t('phones.cap_lines'), cell: linesCell, align: 'num' },
		{ id: 'keys', label: t('phones.cap_keys'), cell: keysCell, align: 'num' },
		{ id: 'expansion', label: t('phones.cap_expansion'), cell: expansionCell },
		{ id: 'codecs', label: t('phones.cap_codecs'), cell: codecsCell },
		{ id: 'tls', label: t('phones.cap_tls'), cell: tlsCell, class: 'col-nowrap' },
		{ id: 'srtp', label: t('phones.cap_srtp'), cell: srtpCell, class: 'col-nowrap' }
	]);
</script>

{#snippet nameCell(m: PhoneModel)}<span class="model-name">{m.name}</span>{#if m.tested_firmware}<span
			class="model-tested"
			title={m.tested_firmware}>{t('phones.model_tested')}</span
		>{/if}{/snippet}
{#snippet firmwareCell(m: PhoneModel)}{#if m.firmware}{m.firmware}{:else}<Empty
			word={t('phones.cap_none')}
		/>{/if}{/snippet}
{#snippet linesCell(m: PhoneModel)}{formatNumber(m.lines)}{/snippet}
{#snippet keysCell(m: PhoneModel)}{formatNumber(m.line_keys)}{/snippet}
{#snippet expansionCell(m: PhoneModel)}
	{#if m.expansion}{t('phones.cap_expansion_value', {
			name: m.expansion.name,
			modules: formatNumber(m.expansion.modules),
			keys: formatNumber(m.expansion.keys)
		})}{:else}<Empty word={t('phones.cap_none')} />{/if}
{/snippet}
{#snippet codecsCell(m: PhoneModel)}{m.codecs.join(', ')}{/snippet}
{#snippet tlsCell(m: PhoneModel)}{m.tls_versions.join(', ')}{/snippet}
{#snippet srtpCell(m: PhoneModel)}{m.srtp ? t('phones.yes') : t('phones.no')}{/snippet}

<section class="section catalogue" aria-labelledby="catalogue-title">
	<h2 id="catalogue-title" class="sr-only">{t('phones.tab_models')}</h2>
	{#if !vendors.length}
		<States kind="loading" message={t('phones.catalogue_loading')} />
	{:else}
		<p class="catalogue-intro">{t('phones.catalogue_intro')}</p>
		{#each vendors as vendor (vendor.id)}
			{@const own = models.filter((m) => m.vendor === vendor.id)}
			{@const open = unconfirmedKeys(vendor.unconfirmed)}
			<div class="vendor" data-vendor={vendor.id}>
				<h3>{vendor.name}</h3>
				<Facts
					label={vendor.name}
					items={[
						{
							label: t('phones.cap_certificate'),
							value: vendor.client_certificate
								? t('phones.cap_certificate_checked')
								: t('phones.cap_certificate_none')
						},
						{
							label: t('phones.redirect'),
							value: redirectName(vendor.redirect),
							empty: t('phones.cap_none')
						},
						{ label: t('phones.cap_pnp'), value: vendor.pnp ? t('phones.yes') : t('phones.no') },
						{ label: t('phones.models_count'), value: formatNumber(vendor.models) }
					]}
				/>
				<Table
					rows={own}
					{columns}
					key={(m) => m.id}
					label={t('phones.models_of', { vendor: vendor.name })}
					emptyText={t('phones.models_none')}
				/>
				{#if open.length}
					<Disclosure title={t('phones.unconfirmed_title')} meta={formatNumber(open.length)} level={4}>
						<ul class="unconfirmed">
							{#each open as key (key)}<li>{t(key)}</li>{/each}
						</ul>
					</Disclosure>
				{/if}
				<Disclosure title={t('phones.sources_title')} meta={formatNumber(vendor.sources.length)} level={4}>
					<ul class="sources">
						{#each vendor.sources as s (s.url + s.title)}
							<li>
								<a href={s.url} rel="external noopener noreferrer" target="_blank">{s.title}</a>
								<span class="source-version">{s.version}</span>
							</li>
						{/each}
					</ul>
				</Disclosure>
			</div>
		{/each}
	{/if}
</section>

<style>
	.catalogue-intro {
		margin: 0;
		max-width: var(--measure);
	}
	.vendor {
		display: grid;
		gap: var(--space-3);
		padding-block: var(--space-4);
		border-block-start: 1px solid var(--border);
	}
	.vendor h3 {
		margin: 0;
	}
	.unconfirmed,
	.sources {
		margin: 0;
		padding-inline-start: var(--space-5);
		max-width: var(--measure);
	}
	.unconfirmed li + li,
	.sources li + li {
		margin-block-start: var(--space-2);
	}
	.source-version {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.catalogue :global(.model-name) {
		font-weight: 600;
	}
	.catalogue :global(.model-tested) {
		margin-inline-start: var(--space-2);
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.catalogue :global(td.col-nowrap) {
		white-space: nowrap;
	}
</style>
