<!--
  Your account › Passkeys (#passkeys): passkeys and security keys of the
  signed-in account (GET /api/me/passkeys, docs/accounts.md "Passkeys").

  - A passkey is a second factor next to the authenticator app. One that
    the device keeps and that checks the person (a fingerprint, the screen
    lock) also signs in without a password.
  - Add a passkey… asks for a name, then the password again (step-up: a
    passkey signs in on its own, so an open session must not add one),
    then the browser's passkey dialog. The first passkey of an account
    without a second factor turns it on and brings recovery codes, shown
    once.
  - Each row: its name, what kind it is, when it was added and last used;
    the row menu renames it and removes it (confirmed, step-up).
  - Passkeys need the console at a host name over HTTPS (or localhost);
    elsewhere the part says so and offers no Add.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import type { Me } from '#lib/api/me.ts';
	import {
		PasskeyCancelled,
		addPasskey,
		listPasskeys,
		passkeyRegistrationOptions,
		passkeysSupported,
		removePasskey,
		renamePasskey,
		type Passkey
	} from '#lib/api/passkeys.ts';
	import { formatDateTime } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CodeBlock from '#lib/ui/CodeBlock.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import ListRow from '#lib/ui/ListRow.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import RowList from '#lib/ui/RowList.svelte';
	import States from '#lib/ui/States.svelte';
	import { confirm, prompt } from '#lib/ui/dialogs.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';
	import { passkeyAddedLine, passkeyKind, removesLastFactor } from './passkeys.ts';

	let { me, reload }: { me: Me; reload: () => Promise<void> } = $props();

	const supported = passkeysSupported();
	const usable = $derived(supported && me.passkeys_available);

	let list = $state.raw<Passkey[] | null>(null);
	let loadError = $state('');
	let busy = $state(false);
	let codes = $state.raw<string[]>([]);
	let line = $state<{ message: string; tone: 'ok' | 'error' | 'neutral' }>({ message: '', tone: 'neutral' });

	function text(err: unknown, fallback: string): string | null {
		if (err instanceof PasskeyCancelled) return t('account.passkey_cancelled');
		return failureText(err, fallback);
	}

	async function load() {
		try {
			list = await listPasskeys();
			loadError = '';
		} catch (err) {
			loadError = err instanceof Error && err.message ? err.message : t('account.passkeys_load_failed');
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	async function add() {
		const name = await prompt({
			title: t('account.passkey_add_title'),
			label: t('account.passkey_name'),
			hint: t('account.passkey_name_hint'),
			value: t('account.passkey_default_name'),
			required: true,
			confirmLabel: t('account.passkey_add_go')
		});
		if (name === null) return;
		busy = true;
		line = { message: '', tone: 'neutral' };
		try {
			const ceremony = await withStepUp(() => passkeyRegistrationOptions());
			const added = await addPasskey(name.trim(), ceremony);
			codes = added.recovery_codes;
			const said = passkeyAddedLine(added.passkey.name, t('account.passkey_default_name'));
			line = { message: t(said.key, said.values), tone: 'ok' };
			await Promise.all([load(), reload()]);
		} catch (err) {
			const message = text(err, t('account.passkey_add_failed'));
			if (message) line = { message, tone: 'error' };
		} finally {
			busy = false;
		}
	}

	async function rename(p: Passkey) {
		const next = await prompt({
			title: t('account.passkey_rename_title'),
			label: t('account.passkey_name'),
			hint: t('account.passkey_name_hint'),
			value: p.name,
			required: true,
			confirmLabel: t('account.passkey_rename_go')
		});
		if (next === null || next.trim() === p.name) return;
		try {
			const saved = await renamePasskey(p.id, next.trim());
			line = { message: t('account.passkey_renamed', { name: saved.name }), tone: 'ok' };
			await load();
		} catch (err) {
			line = { message: text(err, t('account.passkey_rename_failed')) ?? '', tone: 'error' };
		}
	}

	async function remove(p: Passkey) {
		const last = removesLastFactor(list?.length ?? 0, me.second_factor_methods);
		const ok = await confirm({
			title: t('account.passkey_remove_title', { name: p.name }),
			message: last ? t('account.passkey_remove_last') : t('account.passkey_remove_message'),
			confirmLabel: t('account.passkey_remove'),
			danger: true
		});
		if (!ok) return;
		try {
			await withStepUp(() => removePasskey(p.id));
			line = { message: t('account.passkey_removed', { name: p.name }), tone: 'ok' };
			await Promise.all([load(), reload()]);
		} catch (err) {
			const message = text(err, t('account.passkey_remove_failed'));
			if (message) line = { message, tone: 'error' };
		}
	}
</script>

<section class="section account-part" id="passkeys" aria-labelledby="passkeys-title">
	<h2 id="passkeys-title">{t('account.passkeys')}</h2>
	<p class="note">{t('account.passkeys_note')}</p>
	{#if !usable}
		<Notice message={t('account.passkeys_unavailable')} />
	{/if}
	{#if loadError}
		<States kind="error" message={loadError} onretry={() => void load()} />
	{:else if !list}
		<States kind="loading" message={t('account.passkeys_loading')} />
	{:else if list.length === 0}
		<p class="note">{t('account.passkeys_none')}</p>
	{:else}
		<RowList label={t('account.passkeys')}>
			{#each list as p (p.id)}
				{#snippet rowSub()}
					<span>{t(passkeyKind(p))}</span>
					<span class="meta"
						>{p.last_used_at
							? t('account.passkey_used', {
									added: formatDateTime(p.created_at),
									used: formatDateTime(p.last_used_at)
								})
							: t('account.passkey_unused', { added: formatDateTime(p.created_at) })}</span
					>
				{/snippet}
				<ListRow title={p.name} sub={rowSub}>
					{#snippet actions()}
						<MenuButton kebab label={t('account.passkey_actions', { name: p.name })}>
							<MenuItem class="act-rename" icon={ICONS.rename} onselect={() => void rename(p)}
								>{t('account.passkey_rename_menu')}</MenuItem
							>
							<MenuItem class="act-remove" icon={ICONS.delete} danger onselect={() => void remove(p)}
								>{t('account.passkey_remove_menu')}</MenuItem
							>
						</MenuButton>
					{/snippet}
				</ListRow>
			{/each}
		</RowList>
	{/if}
	{#if codes.length}
		<Notice tone="warning" role="status" message={t('account.passkey_codes_once')} />
		<div class="codes"><CodeBlock code={codes.join('\n')} title={t('account.factor_codes')} /></div>
		<div class="controls">
			<Button onclick={() => (codes = [])}>{t('account.factor_codes_saved')}</Button>
		</div>
	{/if}
	{#if usable && list}
		<div class="controls">
			<Button class="passkey-add" icon={ICONS.add} {busy} onclick={() => void add()}
				>{t('account.passkey_add')}</Button
			>
		</div>
	{/if}
	<FormStatus message={line.message} tone={line.tone} />
</section>

<style>
	.note {
		margin: 0;
		color: var(--text-muted);
		max-width: var(--measure);
	}
	.meta {
		display: block;
		color: var(--text-muted);
	}
	.controls {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
	}
	.codes {
		max-width: 32ch;
	}
</style>
