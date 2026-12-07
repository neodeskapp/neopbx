<script lang="ts">
	import { untrack } from 'svelte';
	import * as v from 'valibot';
	import { api, Ok, wrapped } from '#lib/api/client.ts';
	import { formatRelative } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import ListRow from '#lib/ui/ListRow.svelte';
	import RowList from '#lib/ui/RowList.svelte';
	import States from '#lib/ui/States.svelte';

	let { account, canRemove = true }: { account?: string; canRemove?: boolean } = $props();
	const path = $derived(
		account ? '/api/users/' + encodeURIComponent(account) + '/app-sessions' : '/api/me/app-sessions'
	);
	const row = v.object({ id: v.string(), name: v.string(), last_used_at: v.string() });
	const page = wrapped(v.object({ items: v.array(row) }));
	let items = $state.raw<v.InferOutput<typeof row>[] | null>(null);
	let problem = $state('');
	let busy = $state('');

	async function load(address: string) {
		const result = await api(page, address);
		if (address === path) items = result.items;
	}

	function report(err: unknown) {
		problem = err instanceof Error ? err.message : t('sessions.load_failed');
	}

	$effect(() => {
		const address = path;
		untrack(() => void load(address).catch(report));
	});

	async function remove(id: string) {
		const address = path;
		busy = id;
		problem = '';
		try {
			await api(Ok, address + '/' + encodeURIComponent(id), { method: 'DELETE' });
			await load(address);
		} catch (err) {
			report(err);
		} finally {
			busy = '';
		}
	}
</script>

<h3>{t('app_sign_in.sessions')}</h3>
<FormStatus message={problem} tone="error" />
{#if items === null}
	{#if !problem}<States kind="loading" message={t('sessions.loading')} />{/if}
{:else}
	<RowList label={t('app_sign_in.sessions')}>
		{#each items as item (item.id)}
			{#snippet seen()}{t('sessions.last_seen', { time: formatRelative(item.last_used_at) })}{/snippet}
			{#snippet actions()}
				{#if canRemove}
					<Button size="sm" busy={busy === item.id} onclick={() => void remove(item.id)}
						>{t('sessions.end')}</Button
					>
				{/if}
			{/snippet}
			<ListRow title={item.name} end={seen} {actions} />
		{:else}
			<ListRow empty title={t('sessions.empty')} />
		{/each}
	</RowList>
{/if}
