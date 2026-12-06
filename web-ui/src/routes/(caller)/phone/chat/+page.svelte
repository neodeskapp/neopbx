<!--
  The web caller's chat (/phone/chat): the same conversations as the
  console's Chat page, one column at a time, so it fits a phone.
-->
<script lang="ts">
	import ChatView from '#lib/chat/ChatView.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
</script>

<h1 class="sr-only" tabindex="-1">{t('webcaller.nav.chat')}</h1>
<ChatView base="/phone/chat" compact />
