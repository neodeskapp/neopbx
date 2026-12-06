<!--
  My status and forwarding (/status, every signed-in account): the status
  and forwarding rules of the account's own extension (GET /api/me/status
  finds it), and the PIN the person logs in with at shared desk phones
  (MyDeskPin). An account without an extension reads one sentence that
  says so.
-->
<script lang="ts">
	import { ApiError } from '#lib/api/client.ts';
	import { getMyStatus } from '#lib/api/forwarding.ts';
	import MyDeskPin from '#lib/callfeatures/MyDeskPin.svelte';
	import ForwardingEditor from '#lib/forwarding/ForwardingEditor.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import States from '#lib/ui/States.svelte';

	let extensionId = $state<string | null>(null);
	let missing = $state(false);
	let loadError = $state<string | null>(null);

	async function load() {
		loadError = null;
		try {
			extensionId = (await getMyStatus()).extension_id;
		} catch (err) {
			if (err instanceof ApiError && err.status === 404) missing = true;
			else loadError = err instanceof Error && err.message ? err.message : t('forwarding.load_failed');
		}
	}

	$effect(() => {
		void load();
	});
</script>

<div class="page my-status-page">
	<div class="page-head">
		<h1>{t('server.nav.my_status')}</h1>
		<p class="page-description">{t('forwarding.my_description')}</p>
	</div>
	{#if missing}
		<States kind="empty" message={t('forwarding.no_extension')} />
	{:else if loadError}
		<States kind="error" message={loadError} onretry={() => void load()} />
	{:else if !extensionId}
		<States kind="loading" message={t('forwarding.loading')} />
	{:else}
		<ForwardingEditor {extensionId} writable />
		<MyDeskPin {extensionId} />
	{/if}
</div>
