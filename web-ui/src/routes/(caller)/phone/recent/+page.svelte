<!--
  /phone/recent: the calls of one's own extension (lib/caller/RecentList).
-->
<script lang="ts">
	import RecentList from '#lib/caller/RecentList.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
</script>

<h1 class="sr-only" tabindex="-1">{t('caller.tabs.recent')}</h1>
<RecentList />
