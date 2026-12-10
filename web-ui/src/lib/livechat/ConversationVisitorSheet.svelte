<!--
  The website visitor of a chat conversation on the channel "web", for the
  agent in the console's chat: what the visitor typed into the widget and
  the page they are on (GET /api/live-chat/conversations/{id}/visitor).
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { conversationVisitor, type Visitor } from '#lib/api/livechat.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import States from '#lib/ui/States.svelte';
	import VisitorFacts from './VisitorFacts.svelte';

	interface Props {
		conversationId: string;
		onclose: () => void;
	}

	let { conversationId, onclose }: Props = $props();

	let visitor = $state.raw<Visitor | null>(null);
	let error = $state('');

	async function load(ac?: AbortController) {
		error = '';
		try {
			visitor = await conversationVisitor(conversationId, ac?.signal);
		} catch (err) {
			if (ac?.signal.aborted) return;
			error = err instanceof Error && err.message ? err.message : t('live_chat.visitor_failed');
		}
	}

	$effect(() => {
		const ac = new AbortController();
		untrack(() => void load(ac));
		return () => ac.abort();
	});
</script>

<Sheet
	class="conversation-visitor"
	title={visitor?.name || t('live_chat.facts_label')}
	subtitle={visitor?.widget_name ?? ''}
	{onclose}
>
	{#if visitor}
		<VisitorFacts {visitor} />
	{:else if error}
		<States kind="error" message={error} onretry={() => void load()} />
	{:else}
		<States kind="loading" message={t('live_chat.visitor_loading')} />
	{/if}
	{#snippet footer()}
		<Button onclick={onclose}>{t('common.close')}</Button>
	{/snippet}
</Sheet>
