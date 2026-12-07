<!--
  The web caller's chat (/phone/chat): the same conversations as the
  console's Chat page, one column at a time. Inside the caller the chat
  takes the caller's colours and type (lib/caller/tokens.css).
-->
<script lang="ts">
	import ChatView from '#lib/chat/ChatView.svelte';
	import { t } from '#lib/i18n/i18n.svelte.ts';
</script>

<h1 class="sr-only" tabindex="-1">{t('caller.tabs.chat')}</h1>
<div class="np-chat"><ChatView base="/phone/chat" settingsHref="/admin/messaging" compact /></div>

<style>
	.np-chat {
		display: flex;
		flex-direction: column;
		height: 100%;
		padding: var(--np-space-3) var(--np-space-4);
	}
	.np-chat :global(.chat-view) {
		flex: 1;
		height: auto;
		min-height: 0;
		border: 0;
	}
</style>
