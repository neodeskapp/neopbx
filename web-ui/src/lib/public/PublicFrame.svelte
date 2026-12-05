<!--
  The frame of the pages without a session (sign-in, setup, password
  link): one narrow column in the middle of the page, a little above its
  centre, with the logo (an uploaded one, else NeoPBX's), the page's
  heading and which server this is (its name from Settings › General, else
  its address); at
  the bottom on the same edge the language menu and the accessibility
  panel, which work before sign-in too.

  The language menu saves the choice in the neopbx_lang cookie (PUT
  /api/console/language, with the CSRF token the page got from
  /api/auth/state) and switches the strings and the direction without a
  reload. The languages come from GET /api/i18n/languages.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import { onMount } from 'svelte';
	import { saveLanguage } from '#lib/api/console.ts';
	import { listLanguages } from '#lib/api/signin.ts';
	import { i18n, switchLanguage, t } from '#lib/i18n/i18n.svelte.ts';
	import BrandLogo from '#lib/shell/BrandLogo.svelte';
	import LanguageMenu from '#lib/shell/LanguageMenu.svelte';
	import { a11y } from '#lib/shell/a11y.svelte.ts';
	import { logoAddress, logoPicture } from '#lib/shell/logo.ts';
	import { theme } from '#lib/state/theme.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import { bootObject } from './boot.svelte.ts';

	interface Props {
		title: string;
		/** Under the heading; the server's address when missing */
		subtitle?: string;
		/** The heading, for pages that move focus to it when their step changes */
		heading?: HTMLElement | null;
		children: Snippet;
	}

	let { title, subtitle, heading = $bindable(null), children }: Props = $props();

	const boot = bootObject();
	const appName = boot?.app_name ?? 'NeoPBX';
	const logo = logoAddress(boot?.logo_url);
	/** Which server this is, for people who sign in to more than one */
	const host = boot?.server_name || (typeof location !== 'undefined' ? location.host : '');
	let languageError = $state('');

	onMount(() => {
		if (i18n.available.length > 0) return;
		listLanguages().then(
			(list) => (i18n.available = list),
			() => {
				/* Without the list the menu shows no languages; the page works in the one it has */
			}
		);
	});

	async function changeLanguage(code: string) {
		languageError = '';
		try {
			await switchLanguage(code, saveLanguage);
		} catch {
			languageError = t('errors.language_change_failed');
		}
	}
</script>

<svelte:head>
	<title>{title} - {appName}</title>
</svelte:head>

<div class="public-root">
	<main class="public-main" id="main">
		<div class="public-box">
			<div class="public-brand">
				{#if logo}
					<img
						class="public-logo"
						src={logoPicture(logo, boot?.logo_dark_url, theme.shown === 'dark')}
						alt={appName}
					/>
				{:else}
					<BrandLogo name={appName} />
				{/if}
			</div>
			<h1 class="public-title" bind:this={heading} tabindex="-1">{title}</h1>
			<p class="public-subtitle">{subtitle ?? host}</p>
			{@render children()}
		</div>
		<footer class="public-footer">
			<div class="public-tools">
				<LanguageMenu trigger="label" align="start" onchoose={changeLanguage} />
				<Button
					variant="ghost"
					size="sm"
					icon="accessibility_new"
					aria-haspopup="dialog"
					onclick={() => (a11y.open = true)}>{t('accessibility.title')}</Button
				>
			</div>
			{#if languageError}<p class="public-language-error" role="alert">{languageError}</p>{/if}
		</footer>
	</main>
</div>

<style>
	.public-root {
		display: flex;
		min-height: 100vh;
		min-height: 100dvh;
	}
	.public-main {
		display: flex;
		flex: 1;
		flex-direction: column;
		align-items: center;
		padding: var(--space-6) var(--space-4) var(--space-5);
	}
	.public-box,
	.public-footer {
		width: 100%;
		max-width: 360px;
	}
	.public-box {
		margin-block: auto;
		padding-block: var(--space-6) 8vh;
	}
	.public-brand {
		width: 148px;
		margin-block-end: calc(var(--space-6) + var(--space-2));
	}
	.public-logo {
		display: block;
		max-width: 100%;
		max-height: 48px;
	}
	.public-title {
		margin: 0 0 var(--space-1);
		font-size: var(--text-xl);
		line-height: 1.2;
	}
	/* Focus lands here when a step changes, to read it, not to act on it */
	.public-title:focus {
		outline: none;
	}
	.public-subtitle {
		margin: 0 0 var(--space-5);
		color: var(--text-muted);
		overflow-wrap: anywhere;
	}
	.public-footer {
		display: flex;
		flex-direction: column;
		gap: var(--space-2);
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.public-tools {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--space-2);
	}
	.public-language-error {
		margin: 0;
		color: var(--danger);
	}
	/* Phones: the form starts near the top, where the keyboard leaves it in view */
	@media (max-width: 640px) {
		.public-box {
			margin-block-start: 0;
			padding-block: var(--space-4) var(--space-6);
		}
	}
</style>
