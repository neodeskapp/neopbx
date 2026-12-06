<!--
  The flow as an ordered list, in the order a call meets the nodes (depth
  first from the start, each node once, the ones no call reaches last):
  each node with how the list reached it, its problems and where each of
  its outputs leads. It says what the canvas draws, for screen readers and
  for anyone who prefers a list. A node's name selects it; a target's name
  goes to that node.
-->
<script lang="ts">
	import type { Catalogue, Finding } from '#lib/api/callflows.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import type { FlowEditor } from './editor.svelte.ts';
	import { findingsByNode, outline, portsOf, targetOf } from './model.ts';
	import { portLabel, typeName } from './labels.ts';

	interface Props {
		editor: FlowEditor;
		catalogue: Catalogue | null;
		findings: readonly Finding[];
		onselect: (id: string) => void;
	}

	let { editor, catalogue, findings, onselect }: Props = $props();

	const items = $derived(outline(editor.doc, catalogue));
	const byNode = $derived(findingsByNode(findings));
	const byId = $derived(new Map(editor.doc.nodes.map((n) => [n.id, n])));
	const viaPort = (from: string, port: string) => {
		const n = byId.get(from);
		return n ? portLabel(n, port) : port;
	};
	const name = (id: string) => {
		const n = byId.get(id);
		return n ? n.label || typeName(n.type) : id;
	};
</script>

<ol class="outline" aria-label={t('callflows.outline_label')}>
	{#each items as item (item.node.id)}
		{@const n = item.node}
		{@const problems = byNode.get(n.id) ?? []}
		<li class="outline-item" style:padding-inline-start={`${Math.min(item.depth, 8) * 16}px`}>
			<button
				type="button"
				class={['outline-node', editor.selected === n.id && 'is-selected']}
				aria-current={editor.selected === n.id ? 'true' : undefined}
				onclick={() => onselect(n.id)}
			>
				<span class="outline-name">{name(n.id)}</span>
				{#if n.label}<span class="outline-type">{typeName(n.type)}</span>{/if}
			</button>
			<p class="outline-via">
				{#if item.unreached}
					<span class="is-danger">{t('callflows.outline_unreached')}</span>
				{:else if item.via}
					{t('callflows.outline_via', {
						node: name(item.via.from),
						port: viaPort(item.via.from, item.via.port)
					})}
				{:else}
					{t('callflows.outline_first')}
				{/if}
				{#if problems.length}
					<span class="is-danger"
						>{tn('callflows.outline_problems_one', 'callflows.outline_problems_other', problems.length, {
							count: formatNumber(problems.length)
						})}</span
					>
				{/if}
			</p>
			{#if portsOf(n, catalogue).length}
				<ul class="outline-ports">
					{#each portsOf(n, catalogue) as port (port)}
						{@const to = targetOf(editor.doc, n.id, port)}
						<li>
							{#if to}
								{t('callflows.outline_port', { port: portLabel(n, port) })}
								<button type="button" class="outline-target" onclick={() => onselect(to)}>{name(to)}</button>
							{:else}
								<span class="is-danger">{t('callflows.outline_port_open', { port: portLabel(n, port) })}</span
								>
							{/if}
						</li>
					{/each}
				</ul>
			{/if}
		</li>
	{/each}
</ol>

<style>
	.outline {
		list-style: decimal;
		margin: 0;
		padding-inline-start: var(--space-6);
		display: grid;
		gap: var(--space-3);
		max-inline-size: var(--measure);
	}
	.outline-node,
	.outline-target {
		font: inherit;
		color: var(--accent);
		background: none;
		border: none;
		padding: var(--space-1) 0;
		min-block-size: 44px;
		cursor: pointer;
		text-align: start;
		text-decoration: underline;
		text-underline-offset: 2px;
	}
	.outline-node {
		display: inline-flex;
		gap: var(--space-2);
		align-items: baseline;
	}
	.outline-node.is-selected .outline-name {
		font-weight: 600;
	}
	.outline-type,
	.outline-via {
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.outline-via {
		margin: 0;
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
	}
	.outline-ports {
		margin: var(--space-1) 0 0;
		padding-inline-start: var(--space-4);
		font-size: var(--text-sm);
	}
	.outline-ports .outline-target {
		min-block-size: 0;
	}
	@media (pointer: coarse) {
		.outline-ports .outline-target {
			min-block-size: 44px;
		}
	}
	.is-danger {
		color: var(--danger);
	}
</style>
