<script lang="ts">
	import { getPushRelay, type Relay } from '#lib/api/mobile-push.ts';
	import { formatDateTime, formatNumber } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { poll } from '#lib/state/live.ts';
	import Facts from '#lib/ui/Facts.svelte';
	import States from '#lib/ui/States.svelte';

	let relay = $state.raw<Relay | null>(null);
	let failed = $state(false);
	async function load() {
		try {
			relay = await getPushRelay();
			failed = false;
		} catch (err) {
			failed = true;
			throw err;
		}
	}
	$effect(() => poll(load, { every: 15000 }));
</script>

<section class="section" aria-labelledby="mobile-delivery-title">
	<h2 id="mobile-delivery-title">{t('mobile_push.title')}</h2>
	{#if failed}
		<States kind="error" message={t('settings.load_failed')} onretry={() => void load().catch(() => {})} />
	{:else if relay}
		<Facts
			items={[
				{
					label: t('mobile_push.relay'),
					value:
						relay.mode === 'off'
							? t('common.off')
							: t(relay.server_id ? 'mobile_push.registered' : 'mobile_push.unregistered')
				},
				{ label: t('mobile_push.sent'), value: formatNumber(relay.delivery.sent) },
				{
					label: t('mobile_push.failed'),
					value: formatNumber(relay.delivery.failed + relay.delivery.dropped)
				},
				{
					label: t('mobile_push.last_failure'),
					value: relay.delivery.last_failure_at ? formatDateTime(relay.delivery.last_failure_at) : null
				}
			]}
		/>
	{:else}
		<States kind="loading" />
	{/if}
</section>
