<!--
  API (/developer, every signed-in account): how a program reaches the
  phone system. It links the OpenAPI description, names the addresses of
  the API, the events socket and the MCP endpoint, lists the catalogue of
  events that webhooks and the socket send with an example of each, and,
  with route.view, the route points whose calls an application decides.
-->
<script lang="ts">
	import { listEventTypes, type EventType } from '#lib/api/webhooks.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import {
		GROUP_KEY,
		apiURL,
		eventsSocketURL,
		groupEvents,
		mcpURL,
		prettyJSON
	} from '#lib/integrations/webhooks.ts';
	import { link } from '#lib/nav.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { can } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CodeBlock from '#lib/ui/CodeBlock.svelte';
	import Disclosure from '#lib/ui/Disclosure.svelte';
	import Facts from '#lib/ui/Facts.svelte';
	import States from '#lib/ui/States.svelte';
	import ValueCopy from '#lib/ui/ValueCopy.svelte';
	import RoutePoints from './RoutePoints.svelte';

	const allowed = $derived(can('token.create') || can('integration.view') || can('server.config'));
	const origin = typeof location === 'undefined' ? '' : location.origin;

	let types = $state.raw<EventType[]>([]);
	let loading = $state(true);
	let loadError = $state<string | null>(null);

	async function load() {
		loading = true;
		try {
			types = await listEventTypes();
			loadError = null;
		} catch (err) {
			loadError = err instanceof Error && err.message ? err.message : t('api_page.events_failed');
		} finally {
			loading = false;
		}
	}

	$effect(() => {
		if (!allowed) return;
		void load();
	});

	const groups = $derived(groupEvents(types));
</script>

{#snippet baseValue()}<ValueCopy value={apiURL(origin)} label={t('api_page.base')} />{/snippet}
{#snippet socketValue()}<ValueCopy value={eventsSocketURL(origin)} label={t('api_page.socket')} />{/snippet}
{#snippet mcpValue()}<ValueCopy value={mcpURL(origin)} label={t('api_page.mcp')} />{/snippet}

{#if !allowed}
	<NoAccess />
{:else}
	<div class="page api-page">
		<div class="page-head">
			<h2 class="settings-pane-title">{t('server.nav.api')}</h2>
			<div class="page-actions">
				<Button class="open-spec" icon="description" href={link('/api/openapi.json')}
					>{t('api_page.open_spec')}</Button
				>
			</div>
		</div>

		<section class="section" aria-labelledby="api-connect">
			<h2 id="api-connect">{t('api_page.connect')}</h2>
			<Facts
				label={t('api_page.connect')}
				items={[
					{ label: t('api_page.base'), value: baseValue },
					{ label: t('api_page.socket'), value: socketValue },
					{ label: t('api_page.mcp'), value: mcpValue }
				]}
			/>
			<p class="section-note">{t('api_page.token_note')}</p>
			{#if can('token.create')}
				<p class="section-note">
					<a href={link('/admin/settings/integrations/tokens')}>{t('api_page.tokens_link')}</a>
				</p>
			{/if}
		</section>

		<section class="section" aria-labelledby="api-events">
			<h2 id="api-events">{t('api_page.events')}</h2>
			<p class="section-note">{t('api_page.events_note')}</p>
			{#if loading && !types.length}
				<States kind="loading" message={t('api_page.events_loading')} />
			{:else if loadError}
				<States kind="error" message={loadError} onretry={() => void load()} />
			{:else if !types.length}
				<States kind="empty" message={t('api_page.events_empty')} />
			{:else}
				{#each groups as g (g.group)}
					<h3 class="group-title">{t(GROUP_KEY[g.group] ?? g.group)}</h3>
					{#each g.types as ev (ev.type)}
						<Disclosure level={4} title={ev.type} meta={ev.description} class="event-type">
							<CodeBlock title={t('api_page.example', { type: ev.type })} code={prettyJSON(ev.example)} />
						</Disclosure>
					{/each}
				{/each}
			{/if}
		</section>

		{#if can('route.view')}
			<RoutePoints />
		{/if}
	</div>
{/if}

<style>
	.group-title {
		margin: var(--space-5) 0 var(--space-2);
		font-size: var(--text-md);
	}
</style>
