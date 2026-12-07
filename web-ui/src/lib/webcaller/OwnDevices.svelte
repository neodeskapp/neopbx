<!--
  Your devices (docs/own-devices.md): every device of the person's
  extension, oldest first, with its kind, whether it is connected and when
  it was last used. The browsers, desktop apps and phone apps the person
  uses are theirs to rename and remove; desk phones and other devices an
  admin set up are listed as such. Removing a device ends its
  registration at once. `thisDevice` marks the device of this browser.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import { listMyDevices, removeMyDevice, renameMyDevice, type OwnDevice } from '#lib/api/owndevices.ts';
	import { formatRelative } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { confirm, prompt } from '#lib/ui/dialogs.svelte.ts';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import { ICONS } from '#lib/util/display.ts';
	import { kindKey } from './owndevices.ts';

	let {
		thisDevice = null,
		onchange
	}: {
		thisDevice?: string | null;
		/** Runs after a rename or a removal, so other lists load again */
		onchange?: () => void;
	} = $props();

	let devices = $state.raw<OwnDevice[]>([]);
	let listState = $state<'loading' | 'ready' | 'error'>('loading');
	let message = $state('');
	let tone = $state<'neutral' | 'ok' | 'error'>('neutral');

	async function load() {
		try {
			devices = (await listMyDevices()).items;
			listState = 'ready';
		} catch {
			listState = 'error';
		}
	}

	$effect(() => {
		void load();
	});

	// This browser becomes a device once its softphone asked for its login,
	// which can be after the list loaded: load once more for it.
	let loadedFor = '';
	$effect(() => {
		const id = thisDevice;
		if (!id || id === loadedFor || listState !== 'ready' || devices.some((d) => d.id === id)) return;
		loadedFor = id;
		void load();
	});

	function failed(err: unknown, fallback: string) {
		message = err instanceof ApiError && err.message ? err.message : t(fallback);
		tone = 'error';
	}

	async function rename(d: OwnDevice) {
		const name = await prompt({
			title: t('own_devices.rename_title'),
			label: t('own_devices.name'),
			value: d.name,
			required: true,
			confirmLabel: t('own_devices.save')
		});
		if (name === null || name.trim() === d.name) return;
		message = '';
		try {
			const saved = await renameMyDevice(d.id, name.trim());
			message = t('own_devices.renamed', { name: saved.name });
			tone = 'ok';
			await load();
			onchange?.();
		} catch (err) {
			failed(err, 'own_devices.rename_failed');
		}
	}

	async function remove(d: OwnDevice) {
		const yes = await confirm({
			title: t('own_devices.remove_title', { name: d.name }),
			message: t('own_devices.remove_message'),
			confirmLabel: t('own_devices.remove_confirm'),
			danger: true
		});
		if (!yes) return;
		message = '';
		try {
			await removeMyDevice(d.id);
			message = t('own_devices.removed', { name: d.name });
			tone = 'ok';
			await load();
			onchange?.();
		} catch (err) {
			failed(err, 'own_devices.remove_failed');
		}
	}
</script>

{#if listState === 'loading'}
	<States kind="loading" message={t('own_devices.loading')} />
{:else if listState === 'error'}
	<States kind="error" message={t('own_devices.failed')} onretry={() => void load()} />
{:else if devices.length === 0}
	<States kind="empty" message={t('own_devices.empty')} />
{:else}
	<ul class="rows" aria-label={t('own_devices.title')}>
		{#each devices as d (d.id)}
			<li class="row">
				<div class="what">
					<span class="name">{d.name}</span>
					<span class="meta">
						{#if d.id === thisDevice}<span class="this">{t('own_devices.this_device')}</span>{/if}
						<span>{t(kindKey(d))}</span>
						{#if d.registered !== null}
							<Status
								tone={d.registered ? 'good' : 'neutral'}
								label={d.registered ? t('own_devices.connected') : t('own_devices.not_connected')}
							/>
						{/if}
						{#if d.last_seen_at}<span
								>{t('own_devices.last_seen', { time: formatRelative(d.last_seen_at) })}</span
							>{/if}
						{#if !d.own}<span>{t('own_devices.managed')}</span>{/if}
					</span>
				</div>
				{#if d.own}
					<MenuButton kebab label={t('own_devices.actions_for', { name: d.name })}>
						<MenuItem icon={ICONS.rename} haspopup="dialog" onselect={() => void rename(d)}
							>{t('own_devices.rename')}</MenuItem
						>
						<MenuItem icon={ICONS.delete} danger haspopup="dialog" onselect={() => void remove(d)}
							>{t('own_devices.remove')}</MenuItem
						>
					</MenuButton>
				{/if}
			</li>
		{/each}
	</ul>
{/if}
<FormStatus {message} {tone} />

<style>
	.rows {
		list-style: none;
		margin: 0;
		padding: 0;
		display: flex;
		flex-direction: column;
	}
	.row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-3);
		min-height: 44px;
		padding-block: var(--space-2);
		border-bottom: 1px solid var(--rule);
	}
	.what {
		display: flex;
		flex-direction: column;
		gap: var(--space-1);
		min-width: 0;
	}
	.name {
		overflow-wrap: anywhere;
	}
	.this {
		color: var(--text);
	}
	.meta {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-1) var(--space-3);
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
</style>
