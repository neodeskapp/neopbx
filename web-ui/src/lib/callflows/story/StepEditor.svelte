<!--
  The settings of one step, opened in place under its sentence: the few
  settings that make the step work first, the rest under More settings,
  then what the step can do (add a step after it, copy, cut, remove).
  A variable named in a setting is made when the flow lacks it. Problems
  show at the setting they are about (FieldEditor).
-->
<script lang="ts">
	import type { Catalogue, Field as CatalogueField, Finding, FlowNode } from '#lib/api/callflows.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Disclosure from '#lib/ui/Disclosure.svelte';
	import Field from '#lib/ui/Field.svelte';
	import Input from '#lib/ui/Input.svelte';
	import { ICONS } from '#lib/util/display.ts';
	import type { FlowEditor } from '../editor.svelte.ts';
	import FieldEditor from '../FieldEditor.svelte';
	import { componentOf, findingsOfField, pruneEdges, updateNode } from '../model.ts';
	import { ensureVariable } from '../story.ts';

	interface Option {
		value: string;
		label: string;
	}

	interface Props {
		node: FlowNode;
		editor: FlowEditor;
		catalogue: Catalogue | null;
		findings: readonly Finding[];
		extensions: readonly Option[];
		schedules: readonly Option[];
		promptOptions: Option[];
		departmentId: string;
		readonly?: boolean;
		/** The step has one way on, so a step can be added after it */
		canAddAfter: boolean;
		onaddafter: () => void;
		oncopy: () => void;
		oncut: () => void;
		onremove: () => void;
		onclose: () => void;
	}

	let {
		node,
		editor,
		catalogue,
		findings,
		extensions,
		schedules,
		promptOptions,
		departmentId,
		readonly = false,
		canAddAfter,
		onaddafter,
		oncopy,
		oncut,
		onremove,
		onclose
	}: Props = $props();

	/** The settings each step needs to work; the rest are under More settings */
	const NEEDED: Readonly<Record<string, readonly string[]>> = {
		play: ['prompts'],
		menu: ['prompts', 'options'],
		input: ['prompts', 'variable', 'min_digits', 'max_digits'],
		record: ['prompts', 'variable', 'max_seconds'],
		transfer: ['target', 'destination', 'number'],
		disconnect: ['prompts'],
		speech_input: ['prompts', 'variable'],
		condition: ['branches'],
		date_time: ['times', 'dates'],
		office_hours: ['schedule_id'],
		set: ['assignments'],
		loop: ['count'],
		log: ['message'],
		http_request: ['method', 'url', 'extract'],
		lookup: ['number', 'name_variable'],
		email: ['to', 'subject', 'body'],
		make_call: ['extension_id', 'number', 'when'],
		extension_status: ['extension_id', 'variable'],
		set_language: ['language']
	};

	const comp = $derived(componentOf(catalogue, node.type));
	const shown = (f: CatalogueField) =>
		!(node.type === 'transfer' && f.name === 'destination' && node.config.target !== 'destination') &&
		!(node.type === 'transfer' && f.name === 'number' && node.config.target !== 'number');
	const needed = $derived(
		(comp?.fields ?? []).filter((f) => (NEEDED[node.type] ?? []).includes(f.name) && shown(f))
	);
	const more = $derived(
		(comp?.fields ?? []).filter((f) => !(NEEDED[node.type] ?? []).includes(f.name) && shown(f))
	);
	const moreHasProblem = $derived(more.some((f) => findingsOfField(findings, node.id, f.name).length > 0));
	const variableType = (name: string) => (node.type === 'loop' && name === 'variable' ? 'number' : 'string');

	function setField(field: CatalogueField, value: unknown) {
		let next = updateNode(editor.doc, node.id, { config: { ...node.config, [field.name]: value } });
		if (field.kind === 'variable' && typeof value === 'string' && value)
			next = ensureVariable(next, value, variableType(field.name));
		if ((field.kind === 'assignments' || field.kind === 'extracts') && Array.isArray(value))
			for (const row of value as { variable?: string }[])
				if (row?.variable) next = ensureVariable(next, row.variable);
		editor.apply(pruneEdges(next, catalogue), `cfg:${node.id}:${field.name}`);
	}

	function setLabel(label: string) {
		editor.apply(updateNode(editor.doc, node.id, { label }), `label:${node.id}`);
	}
</script>

{#snippet fieldOf(field: CatalogueField)}
	<FieldEditor
		{node}
		{field}
		value={node.config[field.name]}
		variables={editor.doc.variables}
		providers={catalogue?.providers ?? []}
		{extensions}
		{schedules}
		{findings}
		{departmentId}
		{promptOptions}
		newVariables
		disabled={readonly}
		onchange={(v) => setField(field, v)}
	/>
{/snippet}

<div class="step-editor">
	{#each needed as field (field.name)}{@render fieldOf(field)}{/each}
	{#if more.length || node.type !== 'start'}
		<Disclosure title={t('callflows.story.more_settings')} level={4} open={moreHasProblem}>
			<Field label={t('callflows.label')} hint={t('callflows.story.label_hint')}>
				{#snippet children(f)}<Input
						{...f}
						value={node.label}
						maxlength={80}
						disabled={readonly}
						oninput={(e) => setLabel(e.currentTarget.value)}
					/>{/snippet}
			</Field>
			{#each more as field (field.name)}{@render fieldOf(field)}{/each}
		</Disclosure>
	{/if}
	<div class="step-actions">
		{#if !readonly}
			{#if canAddAfter}
				<Button size="sm" variant="ghost" icon={ICONS.add} onclick={onaddafter}
					>{t('callflows.story.add_after')}</Button
				>
			{/if}
			{#if node.type !== 'start'}
				<Button size="sm" variant="ghost" icon={ICONS.copy} onclick={oncopy}
					>{t('callflows.story.copy')}</Button
				>
				<Button size="sm" variant="ghost" onclick={oncut}>{t('callflows.story.cut')}</Button>
				<Button size="sm" variant="danger-quiet" icon={ICONS.delete} onclick={onremove}
					>{t('callflows.story.remove')}</Button
				>
			{/if}
		{/if}
		<Button size="sm" variant="link" class="step-done" onclick={onclose}>{t('callflows.story.done')}</Button>
	</div>
</div>

<style>
	.step-editor {
		display: grid;
		gap: var(--space-3);
		padding-block: var(--space-3) var(--space-4);
		max-inline-size: 40rem;
	}
	.step-actions {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		align-items: center;
	}
	.step-actions :global(.step-done) {
		margin-inline-start: auto;
	}
</style>
