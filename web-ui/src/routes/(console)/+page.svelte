<!--
  The start page (/), the first page after sign-in. The pages for calls,
  extensions and the rest are built on top of the console kit; until they
  are, this page says so in one sentence.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import { setPageTitle } from '#lib/shell/page.svelte.ts';

	$effect(() => setPageTitle(t('home.title')));
</script>

<div class="page">
	<div class="page-head">
		<h1>{t('home.title')}</h1>
		<p class="page-description">{t('home.empty')}</p>
	</div>
</div>
