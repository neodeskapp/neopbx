<!--
  Change a trunk (trunk.edit): name, the template's account fields or a
  generic trunk's connection, a new password (empty keeps the old one),
  main number, call limit, the directions it carries and where calls to
  numbers nobody owns go. The template stays; its numbers are DIDs.
  Only what changed is sent (PATCH /api/trunks/{id}).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		getProvider,
		updateTrunk,
		type Destination,
		type Provider,
		type Trunk,
		type TrunkFields
	} from '#lib/api/trunks.ts';
	import DestinationPicker from '#lib/callrules/DestinationPicker.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { GENERIC, TRANSPORTS, fieldLabelKey, toE164 } from '#lib/trunks/trunks.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormSection from '#lib/ui/FormSection.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	interface Props {
		trunk: Trunk;
		providers: Provider[];
		onclose: () => void;
		onsaved: (t: Trunk) => void;
	}

	let { trunk, providers, onclose, onsaved }: Props = $props();

	const generic = untrack(() => trunk.template_id === GENERIC);
	let template = $state.raw<Provider | null>(
		untrack(() => providers.find((p) => p.id === trunk.template_id) ?? null)
	);
	$effect(() => {
		if (generic) return;
		const ctrl = new AbortController();
		getProvider(
			untrack(() => trunk.template_id),
			ctrl.signal
		).then(
			(p) => (template = p),
			() => {}
		);
		return () => ctrl.abort();
	});
	const variant = $derived(template?.variants.find((v) => v.id === trunk.variant) ?? template?.variants[0]);
	const fieldOf = (id: string) => variant?.fields.find((f) => f.id === id);

	interface Values {
		name: string;
		transport: string;
		login: string;
		auth_login: string;
		domain: string;
		host: string;
		proxy: string;
		g_host: string;
		g_port: string;
		g_username: string;
		password: string;
		main_number: string;
		call_limit: string;
		inbound: boolean;
		outbound: boolean;
		default_destination: Destination | null;
	}

	const initial: Values = untrack(() => ({
		name: trunk.name,
		transport: trunk.transport,
		login: trunk.inputs.login,
		auth_login: trunk.inputs.auth_login,
		domain: trunk.inputs.domain,
		host: trunk.inputs.host,
		proxy: trunk.inputs.proxy,
		g_host: trunk.settings.host,
		g_port: trunk.settings.port ? String(trunk.settings.port) : '',
		g_username: trunk.settings.username,
		password: '',
		main_number: trunk.main_number,
		call_limit: trunk.call_limit ? String(trunk.call_limit) : '',
		inbound: trunk.inbound,
		outbound: trunk.outbound,
		default_destination: trunk.default_destination
	}));

	const form = createForm<Values>({
		initial,
		validate: (v) => {
			const limit = Number(v.call_limit || 0);
			return {
				name: v.name.trim() ? undefined : t('trunks.name_required'),
				main_number: v.main_number.trim() && !toE164(v.main_number) ? t('trunks.number_invalid') : undefined,
				call_limit:
					Number.isInteger(limit) && limit >= 0 && limit <= 10000 ? undefined : t('trunks.limit_invalid'),
				g_port:
					generic && v.g_port && !(Number(v.g_port) > 0 && Number(v.g_port) < 65536)
						? t('trunks.port_invalid')
						: undefined
			};
		},
		submit: async (v) => {
			const body: TrunkFields = {};
			if (v.name.trim() !== initial.name) body.name = v.name.trim();
			if (v.transport !== initial.transport) body.transport = v.transport;
			if (v.password) body.password = v.password;
			const main = v.main_number.trim() ? (toE164(v.main_number) ?? '') : '';
			if (main !== initial.main_number) body.main_number = main;
			if (Number(v.call_limit || 0) !== trunk.call_limit) body.call_limit = Number(v.call_limit || 0);
			if (v.inbound !== initial.inbound) body.inbound = v.inbound;
			if (v.outbound !== initial.outbound) body.outbound = v.outbound;
			const dest = (d: Destination | null) => (d ? `${d.kind}:${d.id}` : '');
			if (dest(v.default_destination) !== dest(initial.default_destination))
				body.default_destination = v.default_destination;
			if (generic) {
				if (v.g_host !== initial.g_host || v.g_port !== initial.g_port || v.g_username !== initial.g_username)
					body.settings = {
						...trunk.settings,
						host: v.g_host.trim(),
						port: Number(v.g_port) || 0,
						username: v.g_username.trim()
					};
			} else {
				const inputs = { ...trunk.inputs };
				let changed = false;
				for (const k of ['login', 'auth_login', 'domain', 'host', 'proxy'] as const) {
					if (v[k] !== initial[k]) {
						inputs[k] = v[k].trim();
						changed = true;
					}
				}
				if (changed) body.inputs = inputs;
			}
			const saved = Object.keys(body).length ? await updateTrunk(trunk.id, body) : trunk;
			toast.success(t('trunks.saved_done', { name: saved.name }));
			onsaved(saved);
			onclose();
		}
	});

	const transports = $derived(generic ? [...TRANSPORTS] : (variant?.transports ?? [trunk.transport]));
</script>

{#snippet input(id: 'login' | 'auth_login' | 'domain' | 'host' | 'proxy')}
	{@const f0 = fieldOf(id)}
	{#if f0}
		<Field label={t(fieldLabelKey(f0.label_key, id))}>
			{#snippet children(f)}<Input {...f} autocomplete="off" bind:value={form.values[id]} />{/snippet}
		</Field>
	{/if}
{/snippet}

<Sheet
	class="trunk-edit-sheet"
	title={t('trunks.edit_title', { name: trunk.name })}
	status={form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field label={t('trunks.name')} error={form.errors.name} required>
			{#snippet children(f)}<Input {...f} data-autofocus bind:value={form.values.name} />{/snippet}
		</Field>
		{#if transports.length > 1}
			<Field label={t('trunks.transport')} width="medium">
				{#snippet children(f)}<Select
						{...f}
						options={transports.map((x) => ({ value: x, label: x.toUpperCase() }))}
						bind:value={form.values.transport}
					/>{/snippet}
			</Field>
		{/if}
		<FormSection title={t('trunks.account')}>
			{#if generic}
				<Field label={t('trunks.host')} width="host">
					{#snippet children(f)}<Input {...f} bind:value={form.values.g_host} />{/snippet}
				</Field>
				<Field label={t('trunks.port')} error={form.errors.g_port} width="short">
					{#snippet children(f)}<Input {...f} inputmode="numeric" bind:value={form.values.g_port} />{/snippet}
				</Field>
				<Field label={t('trunks.username')}>
					{#snippet children(f)}<Input
							{...f}
							autocomplete="off"
							bind:value={form.values.g_username}
						/>{/snippet}
				</Field>
			{:else}
				{@render input('login')}
				{@render input('auth_login')}
				{@render input('domain')}
				{@render input('host')}
				{@render input('proxy')}
			{/if}
			<Field label={t('trunks.password_new')} hint={t('trunks.password_keep')}>
				{#snippet children(f)}<Input
						{...f}
						type="password"
						autocomplete="new-password"
						bind:value={form.values.password}
					/>{/snippet}
			</Field>
		</FormSection>
		<FormSection title={t('trunks.calls_title')}>
			<Field
				label={t('trunks.fact_main_number')}
				hint={t('trunks.main_number_hint')}
				error={form.errors.main_number}
			>
				{#snippet children(f)}<Input {...f} bind:value={form.values.main_number} />{/snippet}
			</Field>
			<Field
				label={t('trunks.fact_call_limit')}
				hint={t('trunks.call_limit_hint')}
				error={form.errors.call_limit}
				width="short"
			>
				{#snippet children(f)}<Input
						{...f}
						inputmode="numeric"
						bind:value={form.values.call_limit}
					/>{/snippet}
			</Field>
			<Checkbox
				label={t('trunks.inbound')}
				hint={t('trunks.inbound_hint')}
				bind:checked={form.values.inbound}
			/>
			<Checkbox
				label={t('trunks.outbound')}
				hint={t('trunks.outbound_hint')}
				bind:checked={form.values.outbound}
			/>
			<Field label={t('trunks.fact_default')} hint={t('trunks.default_hint')}>
				{#snippet children(f)}<DestinationPicker
						{...f}
						none={t('trunks.default_refuse')}
						bind:value={form.values.default_destination}
					/>{/snippet}
			</Field>
		</FormSection>
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy}>{t('trunks.save')}</Button>
	{/snippet}
</Sheet>
