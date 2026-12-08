<!--
  The call flow designer (/call-flows/<id>, callflow.view; changes need
  callflow.edit):

  - The canvas: nodes placed and connected with the mouse, and with the
    keyboard (Canvas.svelte says how); the outline view shows the same flow
    as an ordered list. The properties panel edits the selected node, its
    outputs included.
  - The server checks the draft as it changes; problems show on the
    nodes, in the panel and in the list of problems.
  - Save draft (the one primary action), Publish (the draft becomes the
    version calls run), Test run (the debugger, its path drawn on the
    canvas), and under More: the flow's settings, details, versions with
    rollback, secrets, import and export of the JSON, and Delete, apart.
  - Undo and redo; leaving with unsaved changes asks first.
-->
<script lang="ts">
	import { onDestroy, untrack } from 'svelte';
	import { page } from '$app/state';
	import { beforeNavigate, goto } from '$app/navigation';
	import { ApiError } from '#lib/api/client.ts';
	import {
		checkDocument,
		deleteFlow,
		getCatalogue,
		getFlow,
		publishFlow,
		saveDraft,
		type CallFlowDetail,
		type Catalogue,
		type Finding,
		type FlowDocument,
		type Run
	} from '#lib/api/callflows.ts';
	import { allDepartments, type Department } from '#lib/api/departments.ts';
	import { allExtensions } from '#lib/api/extensions.ts';
	import { allSchedules } from '#lib/api/schedules.ts';
	import Canvas from '#lib/callflows/Canvas.svelte';
	import DetailsSheet from '#lib/callflows/DetailsSheet.svelte';
	import DocumentSheet from '#lib/callflows/DocumentSheet.svelte';
	import { FlowEditor } from '#lib/callflows/editor.svelte.ts';
	import NodePanel from '#lib/callflows/NodePanel.svelte';
	import Outline from '#lib/callflows/Outline.svelte';
	import SecretsSheet from '#lib/callflows/SecretsSheet.svelte';
	import TestSheet from '#lib/callflows/TestSheet.svelte';
	import VersionsSheet from '#lib/callflows/VersionsSheet.svelte';
	import { CATEGORY_KEY, textOf, typeName } from '#lib/callflows/labels.ts';
	import {
		addNode,
		CATEGORIES,
		exportName,
		exportText,
		parseImport,
		placeFor,
		removeNode
	} from '#lib/callflows/model.ts';
	import { formatNumber } from '#lib/i18n/format.ts';
	import { t, tn } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import NoAccess from '#lib/shell/NoAccess.svelte';
	import { setPageTitle } from '#lib/shell/page.svelte.ts';
	import { can, canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import Disclosure from '#lib/ui/Disclosure.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import Input from '#lib/ui/Input.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuGroup from '#lib/ui/MenuGroup.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import States from '#lib/ui/States.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Tabs from '#lib/ui/Tabs.svelte';
	import { announce } from '#lib/ui/announce.svelte.ts';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';

	const allowed = can('callflow.view');
	const canEdit = canWrite('callflow.edit');
	const id = $derived(page.params.id ?? '');

	const editor = new FlowEditor();
	let flow = $state.raw<CallFlowDetail | null>(null);
	let catalogue = $state.raw<Catalogue | null>(null);
	let findings = $state.raw<Finding[]>([]);
	let loadError = $state<string | null>(null);
	let notFound = $state(false);
	let departments = $state.raw<Department[]>([]);
	let extensions = $state.raw<{ value: string; label: string }[]>([]);
	let schedules = $state.raw<{ value: string; label: string }[]>([]);
	let view = $state<'canvas' | 'outline'>('canvas');
	let status = $state('');
	let tone = $state<'ok' | 'error'>('ok');
	let saving = $state(false);
	let lastRun = $state.raw<Run | null>(null);
	let canvas = $state<ReturnType<typeof Canvas> | null>(null);
	let sheet = $state<'' | 'test' | 'versions' | 'secrets' | 'document' | 'details'>('');
	let publishing = $state(false);
	let note = $state('');
	let importInput = $state<HTMLInputElement | null>(null);

	$effect(() => {
		if (flow) setPageTitle(flow.name);
	});

	async function load() {
		try {
			const [f, cat] = await Promise.all([
				getFlow(id),
				catalogue ? Promise.resolve(catalogue) : getCatalogue()
			]);
			flow = f;
			catalogue = cat;
			editor.load(f.draft);
			findings = f.findings;
			loadError = null;
		} catch (err) {
			if (err instanceof ApiError && err.status === 404) notFound = true;
			else
				loadError = err instanceof ApiError && err.status === 403 ? err.message : t('callflows.load_failed');
		}
	}

	$effect(() => {
		if (!allowed) return;
		void id;
		untrack(() => void load());
	});

	$effect(() => {
		if (!allowed) return;
		const ctrl = new AbortController();
		if (can('department.view'))
			allDepartments(ctrl.signal).then(
				(d) => (departments = d),
				() => (departments = [])
			);
		if (can('extension.view'))
			allExtensions({}, ctrl.signal).then(
				(list) =>
					(extensions = list.map((x) => ({
						value: x.id,
						label: t('callflows.extension_option', { number: x.number, name: x.name })
					}))),
				() => (extensions = [])
			);
		if (can('officehours.view'))
			allSchedules(ctrl.signal).then(
				(list) => (schedules = list.map((s) => ({ value: s.id, label: s.name }))),
				() => (schedules = [])
			);
		return () => ctrl.abort();
	});

	// The server checks the draft as it changes, half a second after the
	// last edit; a slow answer never overwrites a newer one.
	let checkTimer: ReturnType<typeof setTimeout> | undefined;
	let checkGen = 0;
	$effect(() => {
		const doc = editor.doc;
		if (!flow || !editor.dirty) return;
		clearTimeout(checkTimer);
		const gen = ++checkGen;
		const flowId = flow.id;
		checkTimer = setTimeout(() => {
			checkDocument(doc, { flowId }).then(
				(fs) => {
					if (gen === checkGen) findings = fs;
				},
				() => {}
			);
		}, 500);
	});
	onDestroy(() => clearTimeout(checkTimer));

	const errors = $derived(findings.filter((f) => f.severity === 'error'));
	const errorCount = (fs: readonly Finding[]) => fs.filter((f) => f.severity === 'error').length;
	const nodeName = (nodeId: string) => {
		const n = editor.doc.nodes.find((x) => x.id === nodeId);
		return n ? n.label || typeName(n.type) : nodeId;
	};

	function say(message: string, ok = true) {
		tone = ok ? 'ok' : 'error';
		status = message;
	}

	async function save(): Promise<boolean> {
		if (!flow) return false;
		saving = true;
		try {
			const detail = await saveDraft(flow.id, editor.doc);
			flow = detail;
			findings = detail.findings;
			editor.markSaved(editor.doc);
			say(
				detail.findings.some((f) => f.severity === 'error')
					? tn(
							'callflows.saved_with_problems_one',
							'callflows.saved_with_problems_other',
							errorCount(detail.findings),
							{
								count: formatNumber(errorCount(detail.findings))
							}
						)
					: t('callflows.saved_done')
			);
			return true;
		} catch (err) {
			say(err instanceof ApiError ? err.message : t('callflows.action_failed'), false);
			return false;
		} finally {
			saving = false;
		}
	}

	async function publish() {
		if (!flow) return;
		if (editor.dirty && !(await save())) return;
		try {
			const version = await publishFlow(flow.id, note.trim());
			publishing = false;
			note = '';
			flow = await getFlow(flow.id);
			findings = flow.findings;
			say(t('callflows.published_done', { version: formatNumber(version) }));
			toast.success(t('callflows.published_done', { version: formatNumber(version) }));
		} catch (err) {
			publishing = false;
			say(err instanceof ApiError ? err.message : t('callflows.action_failed'), false);
		}
	}

	function add(type: string) {
		const comp = catalogue?.components.find((c) => c.type === type);
		if (!comp) return;
		const { doc, id: newId } = addNode(editor.doc, comp, placeFor(editor.doc, editor.selected));
		editor.apply(doc);
		editor.selected = newId;
		announce(t('callflows.added_node', { name: typeName(type) }));
		if (view === 'canvas') canvas?.show(newId);
	}

	async function removeNodeAsk(nodeId: string) {
		const n = editor.doc.nodes.find((x) => x.id === nodeId);
		if (!n || n.type === 'start') return;
		if (
			!(await confirm({
				title: t('callflows.delete_node_title', { name: nodeName(nodeId) }),
				message: t('callflows.delete_node_message'),
				confirmLabel: t('callflows.delete_node_confirm'),
				danger: true
			}))
		)
			return;
		editor.apply(removeNode(editor.doc, nodeId));
		editor.selected = null;
		announce(t('callflows.deleted_node', { name: n.label || typeName(n.type) }));
	}

	function select(nodeId: string) {
		editor.selected = nodeId;
		if (view === 'canvas') canvas?.show(nodeId);
	}

	function openPanel(nodeId: string) {
		editor.selected = nodeId;
		requestAnimationFrame(() =>
			document.querySelector<HTMLInputElement>('.node-label input, input.node-label')?.focus()
		);
	}

	function exportFile() {
		if (!flow) return;
		const blob = new Blob([exportText(editor.doc)], { type: 'application/json' });
		const url = URL.createObjectURL(blob);
		const a = document.createElement('a');
		a.href = url;
		a.download = exportName(flow.number, flow.name);
		a.click();
		setTimeout(() => URL.revokeObjectURL(url), 1000);
		say(t('callflows.exported_done'));
	}

	async function importFile(file: File | undefined) {
		if (!file || !flow) return;
		if (file.size > 512 * 1024) {
			say(t('callflows.import_too_large'), false);
			return;
		}
		const doc = parseImport(await file.text());
		if (!doc) {
			say(t('callflows.import_invalid'), false);
			return;
		}
		if (
			!(await confirm({
				title: t('callflows.import_title'),
				message: t('callflows.import_message'),
				confirmLabel: t('callflows.import_confirm')
			}))
		)
			return;
		try {
			findings = await checkDocument(doc, { flowId: flow.id });
		} catch (err) {
			say(err instanceof ApiError ? err.message : t('callflows.import_invalid'), false);
			return;
		}
		editor.apply(doc as FlowDocument);
		editor.selected = null;
		say(t('callflows.imported_done'));
	}

	async function removeFlow() {
		if (!flow) return;
		if (
			!(await confirm({
				title: t('callflows.delete_title', { name: flow.name }),
				message: t('callflows.delete_message', { number: flow.number }),
				confirmLabel: t('callflows.delete_confirm'),
				danger: true
			}))
		)
			return;
		try {
			await deleteFlow(flow.id);
			editor.markSaved(editor.doc);
			toast.success(t('callflows.deleted_done', { name: flow.name }));
			// eslint-disable-next-line svelte/no-navigation-without-resolve
			await goto(link('/admin/incoming-calls/call-flows'));
		} catch (err) {
			say(err instanceof ApiError ? err.message : t('callflows.action_failed'), false);
		}
	}

	beforeNavigate((nav) => {
		if (!editor.dirty || nav.type === 'leave') return;
		nav.cancel();
		void confirm({
			title: t('callflows.leave_title'),
			message: t('callflows.leave_message'),
			confirmLabel: t('callflows.leave_confirm'),
			danger: true
		}).then((ok) => {
			if (ok && nav.to) {
				editor.markSaved(editor.doc);
				// eslint-disable-next-line svelte/no-navigation-without-resolve
				void goto(nav.to.url);
			}
		});
	});

	$effect(() => {
		const warn = (e: BeforeUnloadEvent) => {
			if (editor.dirty) e.preventDefault();
		};
		window.addEventListener('beforeunload', warn);
		return () => window.removeEventListener('beforeunload', warn);
	});

	const statusLine = $derived(
		flow
			? [
					t('callflows.number_is', { number: flow.number }),
					flow.published_version
						? t('callflows.runs_version', { version: formatNumber(flow.published_version) })
						: t('callflows.runs_nothing'),
					editor.dirty
						? t('callflows.unsaved')
						: flow.draft_changed && flow.published_version
							? t('callflows.draft_not_published')
							: ''
				].filter(Boolean)
			: []
	);

	const tabs = $derived([
		{ id: 'canvas', label: t('callflows.view_canvas') },
		{ id: 'outline', label: t('callflows.view_outline') }
	]);
</script>

{#if !allowed}
	<NoAccess />
{:else if notFound}
	<div class="page">
		<h1>{t('callflows.not_found_title')}</h1>
		<p>{t('callflows.not_found')}</p>
		<Button href={link('/admin/incoming-calls/call-flows')}>{t('callflows.back_to_list')}</Button>
	</div>
{:else if loadError}
	<div class="page"><States kind="error" message={loadError} onretry={() => void load()} /></div>
{:else if !flow}
	<div class="page"><States kind="loading" message={t('callflows.loading_one')} /></div>
{:else}
	<div class="page page-wide designer-page">
		<div class="page-head">
			<h1>{flow.name}</h1>
			<div class="page-actions">
				{#if canEdit}
					<Button
						variant="primary"
						class="save-draft"
						icon={ICONS.save}
						busy={saving}
						disabled={!editor.dirty}
						onclick={() => void save()}>{t('callflows.save_draft')}</Button
					>
					<Button class="publish" icon="publish" onclick={() => (publishing = true)}
						>{t('callflows.publish')}</Button
					>
					<Button class="test-run" icon={ICONS.start} onclick={() => (sheet = 'test')}
						>{t('callflows.test')}</Button
					>
				{/if}
				<MenuButton label={t('callflows.more')} class="more-menu">
					<MenuItem icon={ICONS.settings} haspopup="dialog" onselect={() => (sheet = 'document')}
						>{t('callflows.document_title')}</MenuItem
					>
					{#if canEdit}
						<MenuItem icon={ICONS.edit} haspopup="dialog" onselect={() => (sheet = 'details')}
							>{t('callflows.details_title')}</MenuItem
						>
					{/if}
					<MenuItem icon={ICONS.history} haspopup="dialog" onselect={() => (sheet = 'versions')}
						>{t('callflows.versions_title')}</MenuItem
					>
					<MenuItem icon={ICONS.password} haspopup="dialog" onselect={() => (sheet = 'secrets')}
						>{t('callflows.secrets_title')}</MenuItem
					>
					{#if canEdit}
						<MenuItem icon={ICONS.import} onselect={() => importInput?.click()}
							>{t('callflows.import')}</MenuItem
						>
					{/if}
					<MenuItem icon={ICONS.export} onselect={exportFile}>{t('callflows.export')}</MenuItem>
					{#if canEdit}
						<MenuGroup label={t('callflows.danger_group')}>
							<MenuItem icon={ICONS.delete} danger onselect={() => void removeFlow()}
								>{t('callflows.delete')}</MenuItem
							>
						</MenuGroup>
					{/if}
				</MenuButton>
			</div>
			<p class="page-description">
				{#if flow.description}<span class="flow-about">{flow.description}</span>{/if}
				{statusLine.join(' ')}
			</p>
		</div>
		<div class="designer-tools">
			<input
				bind:this={importInput}
				class="sr-only"
				type="file"
				accept="application/json,.json"
				tabindex="-1"
				aria-hidden="true"
				onchange={(e) => {
					void importFile(e.currentTarget.files?.[0]);
					e.currentTarget.value = '';
				}}
			/>

			{#if canEdit && catalogue}
				<MenuButton label={t('callflows.add_component')} icon={ICONS.add} class="add-component">
					{#each CATEGORIES as cat (cat)}
						{@const comps = catalogue.components.filter((c) => c.category === cat && c.type !== 'start')}
						{#if comps.length}
							<MenuGroup label={textOf(CATEGORY_KEY, cat)}>
								{#each comps as c (c.type)}
									<MenuItem onselect={() => add(c.type)}>{typeName(c.type)}</MenuItem>
								{/each}
							</MenuGroup>
						{/if}
					{/each}
				</MenuButton>
				<Button size="sm" icon="undo" disabled={!editor.canUndo} onclick={() => editor.undo()}
					>{t('callflows.undo')}</Button
				>
				<Button size="sm" disabled={!editor.canRedo} onclick={() => editor.redo()}
					>{t('callflows.redo')}</Button
				>
			{/if}
			<Tabs
				{tabs}
				value={view}
				label={t('callflows.view_label')}
				onchange={(v) => (view = v as 'canvas' | 'outline')}
			/>
			<div class="designer-status" aria-live="polite"><FormStatus message={status} {tone} /></div>
		</div>

		<div class="page-cols">
			<div class="designer-main">
				{#if view === 'canvas'}
					<Canvas
						bind:this={canvas}
						{editor}
						{catalogue}
						{findings}
						path={lastRun?.path ?? []}
						readonly={!canEdit}
						onopen={openPanel}
						ondelete={(nodeId) => void removeNodeAsk(nodeId)}
						describedby="canvas-keys"
					/>
					<p id="canvas-keys" class="canvas-keys">{t('callflows.canvas_keys')}</p>
				{:else}
					<Outline {editor} {catalogue} {findings} onselect={select} />
				{/if}
				{#if lastRun}
					<p class="run-line">
						<Status
							tone="neutral"
							label={t('callflows.run_shown', { count: formatNumber(lastRun.path.length) })}
						/>
						<Button size="sm" variant="ghost" onclick={() => (lastRun = null)}
							>{t('callflows.run_clear')}</Button
						>
					</p>
				{/if}
				<section class="section problems" aria-labelledby="problems-title">
					<h2 id="problems-title">
						{findings.length
							? tn('callflows.problems_one', 'callflows.problems_other', findings.length, {
									count: formatNumber(findings.length)
								})
							: t('callflows.problems_none_title')}
					</h2>
					{#if !findings.length}
						<p class="muted">{t('callflows.problems_none')}</p>
					{:else}
						<ul class="problem-list">
							{#each findings as f, i (i)}
								<li class={f.severity === 'error' ? 'is-error' : 'is-warning'}>
									{#if f.node_id}
										<Button size="sm" variant="link" onclick={() => select(f.node_id)}
											>{nodeName(f.node_id)}</Button
										>
									{:else}
										<span class="whole">{t('callflows.whole_flow')}</span>
									{/if}
									<span>{f.message}</span>
								</li>
							{/each}
						</ul>
					{/if}
				</section>
				<Disclosure title={t('callflows.keys_title')} level={2}>
					<ul class="key-help">
						<li>{t('callflows.keys_tab')}</li>
						<li>{t('callflows.keys_arrows')}</li>
						<li>{t('callflows.keys_move')}</li>
						<li>{t('callflows.keys_enter')}</li>
						<li>{t('callflows.keys_delete')}</li>
						<li>{t('callflows.keys_undo')}</li>
						<li>{t('callflows.keys_connect')}</li>
						<li>{t('callflows.keys_mouse')}</li>
					</ul>
				</Disclosure>
			</div>
			<aside class="page-side">
				<NodePanel
					{editor}
					{catalogue}
					{findings}
					{extensions}
					{schedules}
					departmentId={flow.department_id}
					readonly={!canEdit}
					ondelete={(nodeId) => void removeNodeAsk(nodeId)}
					headingId="panel-title"
				/>
			</aside>
		</div>
	</div>

	{#if publishing}
		<Dialog title={t('callflows.publish_title')} onclose={() => (publishing = false)}>
			<p>
				{errors.length
					? tn('callflows.publish_blocked_one', 'callflows.publish_blocked_other', errors.length, {
							count: formatNumber(errors.length)
						})
					: t('callflows.publish_message')}
			</p>
			{#if !errors.length}
				<Field label={t('callflows.note')} hint={t('callflows.note_hint')}>
					{#snippet children(f)}<Input {...f} data-autofocus maxlength={200} bind:value={note} />{/snippet}
				</Field>
			{/if}
			{#snippet footer()}
				<Button onclick={() => (publishing = false)}>{t('common.cancel')}</Button>
				{#if !errors.length}
					<Button variant="primary" onclick={() => void publish()}>{t('callflows.publish_confirm')}</Button>
				{/if}
			{/snippet}
		</Dialog>
	{/if}
	{#if sheet === 'test'}
		<TestSheet
			flowId={flow.id}
			doc={editor.saved}
			published={flow.published_version > 0}
			dirty={editor.dirty}
			onclose={() => (sheet = '')}
			onrun={(r) => {
				lastRun = r;
				announce(t('callflows.run_done', { count: formatNumber(r.path.length) }));
			}}
		/>
	{:else if sheet === 'versions'}
		<VersionsSheet
			flowId={flow.id}
			current={flow.published_version}
			dirty={editor.dirty}
			{canEdit}
			onclose={() => (sheet = '')}
			onrestored={(d) => {
				flow = d;
				editor.load(d.draft);
				findings = d.findings;
			}}
			onpublished={() => void load()}
		/>
	{:else if sheet === 'secrets'}
		<SecretsSheet
			flowId={flow.id}
			{canEdit}
			onclose={() => (sheet = '')}
			onchanged={() =>
				checkDocument(editor.doc, { flowId: flow?.id }).then(
					(fs) => (findings = fs),
					() => {}
				)}
		/>
	{:else if sheet === 'document'}
		<DocumentSheet
			doc={editor.doc}
			{catalogue}
			departmentId={flow.department_id}
			readonly={!canEdit}
			onclose={() => (sheet = '')}
			onapply={(d) => editor.apply(d)}
		/>
	{:else if sheet === 'details'}
		<DetailsSheet
			{flow}
			{departments}
			onclose={() => (sheet = '')}
			onsaved={(d) => {
				if (flow) flow = { ...d, draft: flow.draft };
			}}
		/>
	{/if}
{/if}

<style>
	.flow-about {
		display: block;
	}
	.designer-status {
		flex: 1 1 16rem;
	}
	.designer-tools {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		align-items: center;
		margin-block-end: var(--space-3);
	}
	.designer-main {
		min-inline-size: 0;
	}
	.canvas-keys {
		color: var(--text-muted);
		font-size: var(--text-sm);
		margin: var(--space-2) 0 0;
	}
	.run-line {
		display: flex;
		gap: var(--space-2);
		align-items: center;
		margin: var(--space-2) 0 0;
	}
	.problems {
		margin-block-start: var(--space-5);
	}
	.problems h2 {
		font-size: var(--text-md);
	}
	.problem-list {
		margin: 0;
		padding: 0;
		list-style: none;
		display: grid;
		gap: var(--space-1);
	}
	.problem-list li {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		align-items: baseline;
		padding-inline-start: var(--space-3);
		border-inline-start: 3px solid var(--warning);
	}
	.problem-list li.is-error {
		border-inline-start-color: var(--danger);
	}
	.whole {
		font-weight: 600;
	}
	.muted {
		color: var(--text-muted);
	}
	.key-help {
		margin: 0;
		padding-inline-start: var(--space-5);
		max-inline-size: var(--measure);
	}
</style>
