<!--
  One's own status in short (statuses part, when the server has it): the
  status as the menu button's word, the five statuses to choose from, and
  a link to the forwarding rules. A change says near the menu whether it
  worked.
-->
<script lang="ts">
	import { onMount } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import { getMyStatus, setMyStatus, STATUSES, type MyStatus, type StatusName } from '#lib/api/mystatus.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuDivider from '#lib/ui/MenuDivider.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import { toast } from '#lib/ui/toasts.svelte.ts';

	let { extensionId }: { extensionId: string } = $props();

	const KEY: Record<StatusName, string> = {
		available: 'webcaller.status.available',
		away: 'webcaller.lamp.away',
		dnd: 'webcaller.lamp.dnd',
		custom_1: 'webcaller.status.custom_1',
		custom_2: 'webcaller.status.custom_2'
	};

	let status = $state.raw<MyStatus | null>(null);

	function word(s: StatusName): string {
		if (s === 'custom_1' && status?.names.custom_1) return status.names.custom_1;
		if (s === 'custom_2' && status?.names.custom_2) return status.names.custom_2;
		return t(KEY[s]);
	}

	onMount(() => {
		getMyStatus()
			.then((s) => (status = s))
			.catch(() => undefined);
	});

	async function choose(s: StatusName) {
		try {
			status = await setMyStatus(extensionId, s);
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
