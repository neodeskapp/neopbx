<!--
  One sentence on the departments pages: whether multi-company mode is on,
  with a link to where it is switched (Settings, General). Only for people
  with server.config, who can read the setting; the parent passes it.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';

	let { on }: { on: boolean } = $props();
</script>

<p class="multi-company-line">
	{on ? t('departments.multi_on') : t('departments.multi_off')}
	<a href={link('/admin/settings/server#multi-company')}>{t('departments.multi_change')}</a>
</p>

<style>
	p {
		margin: 0;
		color: var(--text-muted);
		max-width: var(--measure);
	}
</style>
