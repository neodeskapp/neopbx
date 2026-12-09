<!--
  Something that needs attention, as a plain row on the page
  (design/console/README.md, "Flat"): a mark that carries the severity (its
  shape and colour, and a word for screen readers), one sentence that says
  what is wrong, at most one more line that says what to do, and the one
  action at the end as a text button. No background, no frame, no bar.

  tone: critical (red, an outage) or warning (amber). The action is a link
  (`href`) or a button (`onclick`); `action` holds its words. Put rows in a
  list (`<ul class="attention-list">`) where there are several; the list
  draws the hairlines between them.
-->
<script lang="ts">
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from './Button.svelte';
	import Icon from './Icon.svelte';

	interface Props {
		tone: 'critical' | 'warning';
		title: string;
		detail?: string;
		action?: string;
		href?: string;
		onclick?: () => void;
		class?: string;
	}

	let { tone, title, detail, action, href, onclick, class: cls = '' }: Props = $props();
</script>

<div class={['attention-row', `is-${tone}`, cls]}>
	<span class="attention-mark"
		><Icon name={tone === 'critical' ? 'error' : 'warning'} class="attention-icon" /></span
	>
	<div class="attention-text">
		<p class="attention-title">
			<span class="sr-only">{t(tone === 'critical' ? 'common.error' : 'common.warning')}:</span>
			{title}
		</p>
		{#if detail}<p class="attention-detail">{detail}</p>{/if}
	</div>
	{#if action && (href || onclick)}
		<Button class="attention-action" {href} {onclick}>{action}</Button>
	{/if}
</div>

<style>
	.attention-row {
		display: grid;
		grid-template-columns: auto minmax(0, 1fr) auto;
		align-items: start;
		gap: var(--space-1) var(--space-3);
		padding-block: var(--space-3);
	}
	.attention-mark {
		display: flex;
		align-items: center;
		height: 1lh;
	}
	.attention-mark > :global(.attention-icon) {
		font-size: 20px;
	}
	.is-critical :global(.attention-icon) {
		color: var(--danger);
	}
	.is-warning :global(.attention-icon) {
		color: var(--warning);
	}
	.attention-text {
		display: flex;
		flex-direction: column;
		gap: 2px;
		min-width: 0;
	}
	.attention-text p {
		margin: 0;
		max-width: var(--measure);
		overflow-wrap: anywhere;
	}
	.attention-title {
		color: var(--text);
		font-weight: 600;
	}
	.attention-detail {
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	/* The text button's own inset hangs outside the column, so its words end at the column's edge */
	.attention-row > :global(.attention-action) {
		margin-block: calc((1lh - var(--control-h)) / 2);
		margin-inline-end: calc(-1 * var(--control-pad-x));
	}
	@media (max-width: 599px) {
		.attention-row {
			grid-template-columns: auto minmax(0, 1fr);
		}
		.attention-row > :global(.attention-action) {
			grid-column: 2;
			justify-self: start;
			margin: 0 calc(-1 * var(--control-pad-x));
		}
	}
	/* Several rows: one hairline between them */
	:global(.attention-list) {
		margin: 0;
		padding: 0;
		list-style: none;
	}
	:global(.attention-list > li + li) {
		border-top: 1px solid var(--rule);
	}
</style>
