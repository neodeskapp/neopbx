<!--
  /phone/team: the colleagues with their presence and the favourites
  (lib/caller/TeamList).
-->
<script lang="ts">
	import TeamList from '#lib/caller/TeamList.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
</script>

<h1 class="sr-only" tabindex="-1">{t('caller.tabs.team')}</h1>
<TeamList />
