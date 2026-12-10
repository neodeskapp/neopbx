<!--
  One line per live chat widget that holds as many chats nobody answered as
  it may, above the chat list of those who see its chats: "Website: 20
  visitors are waiting. New visitors are asked to try later." It asks the
  server again every half minute while the list is open, and whenever the
  list's `version` changes.
-->
<script lang="ts">
	import { listBusyWidgets, type BusyWidget } from '#lib/api/livechat.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';

	interface Props {
		/** Changes when the list changed, so the lines are asked for again */
		version?: unknown;
		class?: string;
	}

	let { version, class: klass = '' }: Props = $props();

	let busy = $state.raw<BusyWidget[]>([]);

	async function load(signal?: AbortSignal) {
		try {
			busy = (await listBusyWidgets(signal)).items;
		} catch {
			// A line that cannot be loaded is left out; the list still works.
		}
	}

	$effect(() => {
		void version;
		const ac = new AbortController();
		void load(ac.signal);
		const timer = setInterval(() => void load(ac.signal), 30_000);
		return () => {
			ac.abort();
			clearInterval(timer);
		};
	});
</script>

{#each busy as b (b.widget_id)}
	<p class="busy-widget {klass}" role="status">
		{t('chat.web_busy', { widget: b.widget_name, count: formatNumber(b.waiting) })}
	</p>
{/each}

<style>
	.busy-widget {
		margin: 0;
		padding: var(--space-2, 8px) 0;
		color: var(--text-muted, inherit);
		font-size: var(--text-sm, 0.875rem);
	}
</style>
