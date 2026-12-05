<!--
  One's own status in short (statuses part, when the server has it): the
  status as the menu button's word, the five statuses to choose from, and
  a link to the forwarding rules. A change says near the menu whether it
  worked.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		getMyStatus,
		setStatus,
		STATUSES,
		type ExtensionStatus,
		type StatusValue
	} from '#lib/api/forwarding.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuDivider from '#lib/ui/MenuDivider.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	let { extensionId }: { extensionId: string } = $props();

	const KEY: Record<StatusValue, string> = {
		available: 'webcaller.status.available',
		away: 'webcaller.lamp.away',
		dnd: 'webcaller.lamp.dnd',
		custom_1: 'webcaller.status.custom_1',
		custom_2: 'webcaller.status.custom_2'
	};

	let status = $state.raw<ExtensionStatus | null>(null);

	function word(s: StatusValue): string {
		if (s === 'custom_1' && status?.names.custom_1) return status.names.custom_1;
		if (s === 'custom_2' && status?.names.custom_2) return status.names.custom_2;
		return t(KEY[s]);
	}

	onMount(() => {
		getMyStatus()
			.then((s) => (status = s))
			.catch(() => undefined);
	});

	async function choose(s: StatusValue) {
		try {
			status = await setStatus(extensionId, { status: s, message: '' });
			toast.success(t('webcaller.status.changed', { status: word(s) }));
		} catch (err) {
			toast.error(err instanceof ApiError ? err.message : t('webcaller.status.change_failed'));
		}
	}
</script>

{#if status}
	<MenuButton size="sm" variant="ghost" label={t('webcaller.status.label', { status: word(status.status) })}>
		{#each STATUSES as s (s)}
			<MenuItem type="radio" checked={status.status === s} onselect={() => void choose(s)}>{word(s)}</MenuItem
			>
		{/each}
		<MenuDivider />
		<MenuItem icon="phone_forwarded" href={link('/status')}>{t('webcaller.status.forwarding')}</MenuItem>
	</MenuButton>
{/if}
