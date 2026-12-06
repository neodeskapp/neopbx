<!--
  Add a trunk (trunk.edit), in two steps. First the provider: the country
  and a search over the template catalogue (GET /api/providers), or a
  generic SIP trunk. Then what that provider needs: for a template only
  the fields its variant names, labelled with the provider's own words
  (providers.fields.*), with the template's notes as hints (GET
  /api/providers/{id}, profile.notes, in the provider documentation's
  language); for a generic trunk every field. The server checks the
  trunk against Asterisk before it saves it (trunk_invalid).
-->
<script lang="ts">
	import { tick, untrack } from 'svelte';
	import {
		createTrunk,
		getProvider,
		type Provider,
		type ProviderVariant,
		type Trunk
	} from '#lib/api/trunks.ts';
	import { regionName } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import {
		CALLER_ID_MODES,
		DTMF_MODES,
		NUMBER_FORMATS,
		TRANSPORTS,
		countriesOf,
		defaultTransport,
		fieldLabelKey,
		findProviders,
		genericBody,
		parseNumbers,
		templateBody,
		type GenericValues,
		type TemplateValues
	} from '#lib/trunks/trunks.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import ChoiceList from '#lib/ui/ChoiceList.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormSection from '#lib/ui/FormSection.svelte';
	import Input from '#lib/ui/Input.svelte';
	import ListRow from '#lib/ui/ListRow.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import RowList from '#lib/ui/RowList.svelte';
	import SearchField from '#lib/ui/SearchField.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import States from '#lib/ui/States.svelte';
	import Textarea from '#lib/ui/Textarea.svelte';
	import { createForm, type FieldErrors, type Form } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		providers: Provider[];
		onclose: () => void;
		onsaved: (t: Trunk) => void;
	}

	let { providers, onclose, onsaved }: Props = $props();

	/* ── Step 1: the provider ── */

	let step = $state<'provider' | 'template' | 'generic'>('provider');
	const countries = $derived(countriesOf(providers));
	let country = $state(untrack(() => (countriesOf(providers).includes('DE') ? 'DE' : '')));
	let search = $state('');
	const found = $derived(findProviders(providers, country, search));
	const countryOptions = $derived([
		{ value: '', label: t('trunks.country_all') },
		...countries.map((c) => ({ value: c, label: regionName(c) }))
	]);

	let chosen = $state.raw<Provider | null>(null);
	let loadingTemplate = $state(false);
	let templateError = $state<string | null>(null);

	/** The row or button that changed the step is gone: the keyboard goes on at the new step's first field */
	async function focusStep() {
		await tick();
		document.querySelector<HTMLElement>('.trunk-create-sheet .sheet-body [data-autofocus]')?.focus();
	}

	async function pick(p: Provider) {
		chosen = p;
		step = 'template';
		loadingTemplate = true;
		templateError = null;
		try {
			chosen = await getProvider(p.id);
			const v = chosen.variants[0];
			tpl.values.variant = v?.id ?? '';
			tpl.values.transport = defaultTransport(v);
			tpl.values.name = `${p.provider} ${p.product}`;
		} catch (err) {
			templateError = err instanceof Error && err.message ? err.message : t('trunks.template_failed');
		} finally {
			loadingTemplate = false;
		}
		void focusStep();
	}

	function pickGeneric() {
		chosen = null;
		step = 'generic';
		void focusStep();
	}

	function back() {
		step = 'provider';
		tpl.status.message = '';
		gen.status.message = '';
		void focusStep();
	}

	/* ── Step 2: a template's fields ── */

	const variant: ProviderVariant | undefined = $derived(
		chosen?.variants.find((v) => v.id === tpl.values.variant) ?? chosen?.variants[0]
	);
	const fieldIds: Set<string> = $derived(new Set(variant?.fields.map((f) => f.id) ?? []));
	const required = (id: string) => !!variant?.fields.find((f) => f.id === id)?.required;
	const labelOf = (id: string) => {
		const f = variant?.fields.find((x) => x.id === id);
		return t(fieldLabelKey(f?.label_key ?? '', id));
	};

	const tpl: Form<TemplateValues> = createForm<TemplateValues>({
		initial: {
			name: '',
			variant: '',
			transport: 'udp',
			login: '',
			auth_login: '',
			password: '',
			domain: '',
			host: '',
			proxy: '',
			numbers: ''
		},
		validate: (v): FieldErrors<TemplateValues> => {
			const missing = (id: keyof TemplateValues): string | undefined =>
				fieldIds.has(id) && required(id) && !String(v[id]).trim() ? t('trunks.field_required') : undefined;
			const nums = parseNumbers(v.numbers);
			return {
				name: v.name.trim() ? undefined : t('trunks.name_required'),
				login: missing('login'),
				auth_login: missing('auth_login'),
				password: missing('password'),
				domain: missing('domain'),
				host: missing('host'),
				proxy: missing('proxy'),
				numbers: nums.bad.length
					? t('trunks.numbers_bad', { numbers: nums.bad.join(', ') })
					: fieldIds.has('numbers') && required('numbers') && !nums.numbers.length
						? t('trunks.field_required')
						: undefined
			};
		},
		submit: async (v) => {
			if (!chosen || !variant) return;
			const saved = await createTrunk(templateBody(chosen, variant, v));
			toast.success(t('trunks.added_done', { name: saved.name }));
			onsaved(saved);
			onclose();
		}
	});

	const variantChoices = $derived(
		(chosen?.variants ?? []).map((v) => ({
			value: v.id,
			title: t(v.mode === 'address' ? 'trunks.variant_address' : 'trunks.variant_register'),
			description: t('trunks.variant_id', { id: v.id })
		}))
	);
	const transportOptions = $derived(
		(variant?.transports ?? []).map((tr) => ({
			value: tr,
			label:
				tr === variant?.recommended_transport
					? t('trunks.transport_recommended', { transport: tr.toUpperCase() })
					: tr.toUpperCase()
		}))
	);

	/* ── Step 2: a generic trunk ── */

	const gen = createForm<GenericValues>({
		initial: {
			name: '',
			mode: 'register',
			host: '',
			port: '',
			transport: 'udp',
			username: '',
			auth_username: '',
			password: '',
			from_user: '',
			from_domain: '',
			match: '',
			codecs: 'alaw, ulaw',
			caller_id_mode: 'pai',
			number_format: 'e164',
			dtmf_mode: 'rfc4733',
			srtp: false,
			t38: false,
			numbers: ''
		},
		validate: (v) => {
			const nums = parseNumbers(v.numbers);
			const port = Number(v.port);
			return {
				name: v.name.trim() ? undefined : t('trunks.name_required'),
				host: v.host.trim() ? undefined : t('trunks.field_required'),
				port:
					v.port && !(Number.isInteger(port) && port > 0 && port < 65536)
						? t('trunks.port_invalid')
						: undefined,
				username: v.mode === 'register' && !v.username.trim() ? t('trunks.field_required') : undefined,
				password: v.mode === 'register' && !v.password ? t('trunks.field_required') : undefined,
				numbers: nums.bad.length ? t('trunks.numbers_bad', { numbers: nums.bad.join(', ') }) : undefined
			};
		},
		submit: async (v) => {
			const saved = await createTrunk(genericBody(v));
			toast.success(t('trunks.added_done', { name: saved.name }));
			onsaved(saved);
			onclose();
		}
	});

	const form = $derived(step === 'generic' ? gen : tpl);

	const opt = (list: readonly string[], prefix: Record<string, string>) =>
		list.map((x) => ({ value: x, label: t(prefix[x] ?? x) }));
	const CALLER_ID_KEY: Record<string, string> = {
		pai: 'trunks.cid_pai',
		ppi: 'trunks.cid_ppi',
		from: 'trunks.cid_from'
	};
	const FORMAT_KEY: Record<string, string> = {
		e164: 'trunks.format_e164',
		e164_no_plus: 'trunks.format_e164_no_plus',
		national: 'trunks.format_national',
		international_00: 'trunks.format_international_00'
	};
	const DTMF_KEY: Record<string, string> = {
		rfc4733: 'trunks.dtmf_rfc4733',
		inband: 'trunks.dtmf_inband',
		info: 'trunks.dtmf_info',
		auto: 'trunks.dtmf_auto'
	};
	const notes = $derived(variant?.profile?.notes ?? []);
</script>

{#snippet inputFor(id: 'login' | 'auth_login' | 'domain' | 'host' | 'proxy')}
	<Field label={labelOf(id)} error={tpl.errors[id]} required={required(id)}>
		{#snippet children(f)}<Input {...f} autocomplete="off" bind:value={tpl.values[id]} />{/snippet}
	</Field>
{/snippet}

<Sheet
	class="trunk-create-sheet"
	title={t('trunks.add_title')}
	subtitle={step === 'provider'
		? t('trunks.step_provider')
		: step === 'generic'
			? t('trunks.generic')
			: chosen
				? `${chosen.provider} ${chosen.product}`
				: ''}
	status={step === 'provider' ? '' : form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	wide
	{onclose}
>
	{#if step === 'provider'}
		<p class="note">{t('trunks.provider_note')}</p>
		<div class="pick-row">
			<Field label={t('trunks.country')} width="medium">
				{#snippet children(f)}<Select {...f} options={countryOptions} bind:value={country} />{/snippet}
			</Field>
			<SearchField label={t('trunks.provider_search')} bind:value={search} data-autofocus />
		</div>
		<RowList label={t('trunks.providers')}>
			{#each found as p (p.id)}
				<ListRow title={p.provider} sub={p.product} chevron onclick={() => void pick(p)} />
			{:else}
				<ListRow title={t('trunks.providers_none')} empty />
			{/each}
			<ListRow title={t('trunks.generic')} sub={t('trunks.generic_sub')} chevron onclick={pickGeneric} />
		</RowList>
	{:else if step === 'template'}
		{#if loadingTemplate}
			<States kind="loading" message={t('trunks.template_loading')} />
		{:else if templateError}
			<States kind="error" message={templateError} onretry={() => chosen && void pick(chosen)} />
		{:else if chosen && variant}
			<form id={tpl.id} onsubmit={tpl.onsubmit} novalidate>
				<Field label={t('trunks.name')} error={tpl.errors.name} required>
					{#snippet children(f)}<Input {...f} data-autofocus bind:value={tpl.values.name} />{/snippet}
				</Field>
				{#if chosen.variants.length > 1}
					<FormSection title={t('trunks.variant')}>
						<ChoiceList
							label={t('trunks.variant')}
							choices={variantChoices}
							bind:value={tpl.values.variant}
							onchange={(id) => {
								const v = chosen?.variants.find((x) => x.id === id);
								tpl.values.transport = defaultTransport(v);
							}}
						/>
					</FormSection>
				{/if}
				{#if transportOptions.length > 1}
					<Field label={t('trunks.transport')} width="medium">
						{#snippet children(f)}<Select
								{...f}
								options={transportOptions}
								bind:value={tpl.values.transport}
							/>{/snippet}
					</Field>
				{/if}
				<FormSection title={t('trunks.account')}>
					<p class="note">{t('trunks.account_note', { provider: chosen.provider })}</p>
					{#if fieldIds.has('login')}{@render inputFor('login')}{/if}
					{#if fieldIds.has('auth_login')}{@render inputFor('auth_login')}{/if}
					{#if fieldIds.has('password')}
						<Field label={labelOf('password')} error={tpl.errors.password} required={required('password')}>
							{#snippet children(f)}<Input
									{...f}
									type="password"
									autocomplete="new-password"
									bind:value={tpl.values.password}
								/>{/snippet}
						</Field>
					{/if}
					{#if fieldIds.has('domain')}{@render inputFor('domain')}{/if}
					{#if fieldIds.has('host')}{@render inputFor('host')}{/if}
					{#if fieldIds.has('proxy')}{@render inputFor('proxy')}{/if}
					{#if fieldIds.has('numbers')}
						<Field
							label={labelOf('numbers')}
							hint={t('trunks.numbers_hint')}
							error={tpl.errors.numbers}
							required={required('numbers')}
						>
							{#snippet children(f)}<Textarea
									{...f}
									rows={3}
									placeholder="+49 30 23125000"
									bind:value={tpl.values.numbers}
								/>{/snippet}
						</Field>
					{/if}
				</FormSection>
				{#if notes.length}
					<Notice tone="info" title={t('trunks.notes_title', { provider: chosen.provider })}>
						<ul class="notes" lang="en">
							{#each notes as n, i (i)}<li>{n}</li>{/each}
						</ul>
					</Notice>
				{/if}
			</form>
		{/if}
	{:else}
		<form id={gen.id} onsubmit={gen.onsubmit} novalidate>
			<Field label={t('trunks.name')} error={gen.errors.name} required>
				{#snippet children(f)}<Input {...f} data-autofocus bind:value={gen.values.name} />{/snippet}
			</Field>
			<FormSection title={t('trunks.connection')}>
				<ChoiceList
					label={t('trunks.mode')}
					choices={[
						{
							value: 'register',
							title: t('trunks.variant_register'),
							description: t('trunks.mode_register_desc')
						},
						{
							value: 'address',
							title: t('trunks.variant_address'),
							description: t('trunks.mode_address_desc')
						}
					]}
					bind:value={gen.values.mode}
				/>
				<Field
					label={t('trunks.host')}
					hint={t('trunks.host_hint')}
					error={gen.errors.host}
					required
					width="host"
				>
					{#snippet children(f)}<Input
							{...f}
							placeholder={t('trunks.host_placeholder')}
							bind:value={gen.values.host}
						/>{/snippet}
				</Field>
				<Field label={t('trunks.port')} hint={t('trunks.port_hint')} error={gen.errors.port} width="short">
					{#snippet children(f)}<Input {...f} inputmode="numeric" bind:value={gen.values.port} />{/snippet}
				</Field>
				<Field label={t('trunks.transport')} width="medium">
					{#snippet children(f)}<Select
							{...f}
							options={TRANSPORTS.map((x) => ({ value: x, label: x.toUpperCase() }))}
							bind:value={gen.values.transport}
						/>{/snippet}
				</Field>
			</FormSection>
			<FormSection title={t('trunks.account')}>
				<Field
					label={t('trunks.username')}
					error={gen.errors.username}
					required={gen.values.mode === 'register'}
				>
					{#snippet children(f)}<Input {...f} autocomplete="off" bind:value={gen.values.username} />{/snippet}
				</Field>
				<Field label={t('trunks.auth_username')} hint={t('trunks.auth_username_hint')}>
					{#snippet children(f)}<Input
							{...f}
							autocomplete="off"
							bind:value={gen.values.auth_username}
						/>{/snippet}
				</Field>
				<Field
					label={t('trunks.password')}
					error={gen.errors.password}
					required={gen.values.mode === 'register'}
				>
					{#snippet children(f)}<Input
							{...f}
							type="password"
							autocomplete="new-password"
							bind:value={gen.values.password}
						/>{/snippet}
				</Field>
				<Field label={t('trunks.from_user')} hint={t('trunks.from_user_hint')}>
					{#snippet children(f)}<Input {...f} bind:value={gen.values.from_user} />{/snippet}
				</Field>
				<Field label={t('trunks.from_domain')}>
					{#snippet children(f)}<Input {...f} bind:value={gen.values.from_domain} />{/snippet}
				</Field>
				<Field label={t('trunks.match')} hint={t('trunks.match_hint')}>
					{#snippet children(f)}<Input
							{...f}
							placeholder="192.0.2.0/24"
							bind:value={gen.values.match}
						/>{/snippet}
				</Field>
			</FormSection>
			<FormSection title={t('trunks.numbers_title')}>
				<Field label={t('trunks.caller_id_mode')} width="host">
					{#snippet children(f)}<Select
							{...f}
							options={opt(CALLER_ID_MODES, CALLER_ID_KEY)}
							bind:value={gen.values.caller_id_mode}
						/>{/snippet}
				</Field>
				<Field label={t('trunks.number_format')} hint={t('trunks.number_format_hint')} width="host">
					{#snippet children(f)}<Select
							{...f}
							options={opt(NUMBER_FORMATS, FORMAT_KEY)}
							bind:value={gen.values.number_format}
						/>{/snippet}
				</Field>
				<Field label={t('trunks.numbers')} hint={t('trunks.numbers_hint')} error={gen.errors.numbers}>
					{#snippet children(f)}<Textarea
							{...f}
							rows={3}
							placeholder="+49 30 23125000"
							bind:value={gen.values.numbers}
						/>{/snippet}
				</Field>
			</FormSection>
			<FormSection title={t('trunks.media')}>
				<Field label={t('trunks.codecs')} hint={t('trunks.codecs_hint')}>
					{#snippet children(f)}<Input {...f} bind:value={gen.values.codecs} />{/snippet}
				</Field>
				<Field label={t('trunks.dtmf')} width="host">
					{#snippet children(f)}<Select
							{...f}
							options={opt(DTMF_MODES, DTMF_KEY)}
							bind:value={gen.values.dtmf_mode}
						/>{/snippet}
				</Field>
				<Checkbox label={t('trunks.srtp')} hint={t('trunks.srtp_hint')} bind:checked={gen.values.srtp} />
				<Checkbox label={t('trunks.t38')} bind:checked={gen.values.t38} />
			</FormSection>
		</form>
	{/if}
	{#snippet footer()}
		{#if step === 'provider'}
			<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		{:else}
			<Button class="sheet-footer-start" onclick={back}>{t('trunks.back')}</Button>
			<Button
				variant="primary"
				type="submit"
				form={form.id}
				busy={form.busy}
				disabled={step === 'template' && (loadingTemplate || !!templateError)}>{t('trunks.add')}</Button
			>
		{/if}
	{/snippet}
</Sheet>

<style>
	.note {
		margin: 0 0 var(--space-3);
		color: var(--text-muted);
		font-size: var(--text-sm);
		max-width: var(--measure);
	}
	.pick-row {
		display: flex;
		flex-wrap: wrap;
		align-items: end;
		gap: 0 var(--space-4);
		margin-block-end: var(--space-3);
	}
	.notes {
		margin: 0;
		padding-inline-start: 1.25em;
	}
	.notes > li + li {
		margin-block-start: var(--space-1);
	}
</style>
