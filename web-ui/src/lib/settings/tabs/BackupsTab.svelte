<!--
  Settings › Backups (backup.view; changes need backup.run, and a download
  with keys, an upload or a restore backup.restore): the server's
  backups with what runs now, the schedule and the targets backups are
  copied to (docs/backup.md).

  Back up now opens the sheet (BackupSheet); the backup runs on the server
  and the page follows it (GET /api/backups/status every two seconds while
  something runs), then says how it went. A row's menu downloads, restores
  (RestoreDialog) or deletes a backup. Download, upload and restore ask for
  the password again when the server wants a step-up (StepUpHost). A
  restore makes the server restart; every session ends then, and the
  console goes to the sign-in page by itself.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import { ApiError } from '#lib/api/client.ts';
	import {
		backupDownloadHref,
		checkBackupDownload,
		deleteBackup,
		getBackupStatus,
		listBackups,
		uploadBackup,
		type Backup,
		type BackupOperation,
		type BackupStatus
	} from '#lib/api/backups.ts';
	import BackupSheet from '#lib/backups/BackupSheet.svelte';
	import RestoreDialog from '#lib/backups/RestoreDialog.svelte';
	import ScheduleGroup from '#lib/backups/ScheduleGroup.svelte';
	import TargetsGroup from '#lib/backups/TargetsGroup.svelte';
	import { KIND_KEY, groupKey, operationFailed, operationLine } from '#lib/backups/backups.ts';
	import { formatBytes } from '#lib/i18n/format.ts';
	import { pluralKey, t } from '#lib/i18n/i18n.svelte.ts';
	import { link } from '#lib/nav.ts';
	import StepUpHost from '#lib/people/StepUpHost.svelte';
	import { failureText, withStepUp } from '#lib/people/step-up.svelte.ts';
	import { poll } from '#lib/state/live.ts';
	import { canWrite } from '#lib/state/session.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import CountLine from '#lib/ui/CountLine.svelte';
	import Dialog from '#lib/ui/Dialog.svelte';
	import FilePicker from '#lib/ui/FilePicker.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Notice from '#lib/ui/Notice.svelte';
	import Status from '#lib/ui/Status.svelte';
	import Table from '#lib/ui/Table.svelte';
	import Time from '#lib/ui/Time.svelte';
	import SettingsBody from '#lib/ui/settings/SettingsBody.svelte';
	import SettingsGroup from '#lib/ui/settings/SettingsGroup.svelte';
	import { confirm } from '#lib/ui/dialogs.svelte.ts';
	import type { Column } from '#lib/ui/table.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';

	const canRun = canWrite('backup.run');
	// Keys, uploads and restores are the owner's by default (backup.restore)
	const canRestore = canWrite('backup.restore');

	let rows = $state.raw<Backup[]>([]);
	let total = $state(0);
	let status = $state.raw<BackupStatus | null>(null);
	let loading = $state(true);
	let loadError = $state<string | null>(null);
	let generation = 0;

	async function load() {
		const gen = ++generation;
		loading = true;
		try {
			const [page, st] = await Promise.all([listBackups({ limit: 200, offset: 0 }), getBackupStatus()]);
			if (gen !== generation) return;
			rows = page.items;
			total = page.total;
			status = st;
			loadError = null;
		} catch (err) {
			if (gen !== generation) return;
			loadError = err instanceof ApiError && err.status === 403 ? err.message : t('backups.list_failed');
		} finally {
			if (gen === generation) loading = false;
		}
	}

	$effect(() => {
		untrack(() => void load());
	});

	/** The operation this page watches: it says how it went once it ends */
	let watching = $state<string | null>(null);
	const running = $derived(status?.running ?? null);

	async function refreshStatus() {
		const st = await getBackupStatus();
		const was = watching;
		status = st;
		if (was && (!st.running || st.running.id !== was)) {
			watching = null;
			const last = st.last;
			if (last && last.id === was) finished(last);
			void load();
		}
	}

	function finished(op: BackupOperation) {
		if (op.state === 'failed') {
			toast.error(op.error ?? t('backups.failed'));
		} else if (op.kind === 'backup' && operationFailed(op)) {
			toast.warning(t('backups.done_copy_failed'));
		} else if (op.kind === 'backup') {
			toast.success(t('backups.done'));
		}
	}

	$effect(() => {
		if (!running) return;
		if (!watching) untrack(() => (watching = running.id));
		return poll(refreshStatus, { every: 2000, immediate: false, essential: true });
	});

	let creating = $state(false);
	let restoring = $state<Backup | null>(null);

	function started(op: BackupOperation) {
		watching = op.id;
		status = status ? { ...status, running: op } : status;
		if (op.kind === 'restore') return;
		toast.info(t('backups.started'));
	}

	async function download(b: Backup) {
		try {
			await withStepUp(() => checkBackupDownload(b.id));
			location.assign(link(backupDownloadHref(b.id)));
		} catch (err) {
			const message = failureText(err, t('backups.download_failed'));
			if (message) toast.error(message);
		}
	}

	async function remove(b: Backup) {
		const ok = await confirm({
			title: t('backups.delete_title'),
			message: t('backups.delete_confirm', { name: b.name || b.id }),
			confirmLabel: t('backups.delete'),
			confirmIcon: ICONS.delete,
			danger: true
		});
		if (!ok) return;
		try {
			await deleteBackup(b.id);
			toast.success(t('backups.deleted'));
			void load();
		} catch (err) {
			toast.error(failureText(err, t('backups.delete_failed')) ?? t('backups.delete_failed'));
		}
	}

	let uploadOpen = $state(false);
	let uploadFiles = $state<FileList | null>(null);
	let uploading = $state(false);
	let uploadMessage = $state('');

	async function upload() {
		const file = uploadFiles?.[0];
		if (!file) {
			uploadMessage = t('backups.upload_pick');
			return;
		}
		if (status && file.size > status.upload_max_bytes) {
			uploadMessage = t('backups.upload_too_large', { size: formatBytes(status.upload_max_bytes) });
			return;
		}
		uploading = true;
		uploadMessage = t('backups.uploading');
		try {
			const b = await withStepUp(() => uploadBackup(file));
			uploadOpen = false;
			uploadFiles = null;
			uploadMessage = '';
			toast.success(t('backups.uploaded', { name: b.name || b.id }));
			void load();
		} catch (err) {
			uploadMessage = failureText(err, t('backups.upload_failed')) ?? '';
		} finally {
			uploading = false;
		}
	}

	const columns = $derived<Column<Backup>[]>([
		{ id: 'created', label: t('backups.col_backup'), cell: nameCell, primary: true, minWidth: '14rem' },
		{ id: 'kind', label: t('backups.col_kind'), cell: kindCell, class: 'col-nowrap' },
		{ id: 'keys', label: t('backups.col_keys'), cell: keysCell, class: 'col-nowrap' },
		{ id: 'size', label: t('backups.col_size'), cell: sizeCell, align: 'num' as const },
		{
			id: 'actions',
			label: t('backups.col_actions'),
			labelHidden: true,
			cell: actionsCell,
			align: 'actions' as const
		}
	]);

	const contents = $derived(
		(status?.contents ?? []).map((g) => ({ ...g, key: groupKey(g.group) })).filter((g) => g.key !== null)
	);
</script>

{#snippet nameCell(b: Backup)}<Time value={b.created_at} kind="dateTime" /><span class="cell-sub"
		>{b.name || t('backups.unnamed')}</span
	>{/snippet}
{#snippet kindCell(b: Backup)}{t(KIND_KEY[b.kind])}{/snippet}
{#snippet keysCell(b: Backup)}<Status
		tone={b.encrypted ? 'good' : 'neutral'}
		label={b.encrypted ? t('backups.with_keys') : t('backups.without_keys')}
		title={b.encrypted ? t('backups.with_keys_hint') : t('backups.without_keys_hint')}
	/>{/snippet}
{#snippet sizeCell(b: Backup)}{formatBytes(b.size_bytes)}{/snippet}
{#snippet actionsCell(b: Backup)}
	{#if canRun}
		<MenuButton kebab label={t('backups.actions_for', { name: b.name || b.id })}>
			{#if canRestore || !b.encrypted}
				<MenuItem icon={ICONS.download} onselect={() => void download(b)}>{t('backups.download')}</MenuItem>
			{/if}
			{#if canRestore}
				<MenuItem icon={ICONS.history} haspopup="dialog" onselect={() => (restoring = b)}
					>{t('backups.restore_menu')}</MenuItem
				>
			{/if}
			<MenuItem class="act-delete" icon={ICONS.delete} danger onselect={() => void remove(b)}
				>{t('backups.delete_menu')}</MenuItem
			>
		</MenuButton>
	{/if}
{/snippet}

<SettingsBody saveModel="none">
	{#if running}
		{@const line = operationLine(running)}
		<Notice tone="info" title={t(line.title)} class="op-running">
			{#if line.step}<p class="notice-text"><Status tone="waiting" label={t(line.step)} /></p>{/if}
			{#if running.kind === 'restore'}<p class="notice-text">{t('backups.restore_running_note')}</p>{/if}
		</Notice>
	{/if}
	{#if status?.last_restore}
		{@const lr = status.last_restore}
		{#if lr.restart_pending}
			<Notice
				tone="warning"
				title={t('backups.restore_pending_title')}
				message={t('backups.restore_pending_text')}
			/>
		{:else}
			<Notice tone="ok" title={t('backups.restored_title')}>
				<p class="notice-text">
					{t('backups.restored_text', { by: lr.requested_by || t('backups.someone') })}
					<Time value={lr.restored_at} kind="dateTime" />
				</p>
				{#if lr.safety_backup_id}<p class="notice-text">
						{t('backups.restored_safety', { id: lr.safety_backup_id })}
					</p>{/if}
				{#if lr.restored_env_file}<p class="notice-text">
						{t('backups.restored_env', { path: lr.restored_env_file })}
					</p>{/if}
			</Notice>
		{/if}
	{/if}

	<SettingsGroup id="backups-list" title={t('backups.list_title')} description={t('backups.list_desc')}>
		{#snippet actions()}
			{#if canRestore}
				<Button class="upload-backup" icon={ICONS.upload} onclick={() => (uploadOpen = true)}
					>{t('backups.upload')}</Button
				>
			{/if}
			{#if canRun}
				<Button
					class="backup-now"
					variant="primary"
					icon={ICONS.add}
					disabled={!!running}
					onclick={() => (creating = true)}>{t('backups.backup_now')}</Button
				>
			{/if}
		{/snippet}
		<div class="group-body">
			{#if status}
				<p class="note">
					{#if status.free_bytes !== null}
						{t('backups.folder_free', { folder: status.folder, free: formatBytes(status.free_bytes) })}
					{:else}
						{t('backups.folder', { folder: status.folder })}
					{/if}
				</p>
			{/if}
			{#if !loading && !loadError && total > 0}
				<div class="list-count" aria-live="polite">
					<CountLine
						text={t(pluralKey('backups.count_one', 'backups.count_other', total))}
						values={{ count: total }}
					/>
				</div>
			{/if}
			<div class="backups-table">
				<Table
					{rows}
					{columns}
					key={(b) => b.id}
					label={t('backups.list_title')}
					loading={loading && !rows.length}
					loadingText={t('backups.loading')}
					error={loadError}
					onretry={() => void load()}
					emptyText={t('backups.empty')}
				/>
			</div>
			{#if contents.length}
				<dl class="contents">
					<dt>{t('backups.contents_title')}</dt>
					{#each contents as g (g.group)}
						<dd>
							{t(g.key ?? '')}{#if g.size_bytes !== null}: {formatBytes(g.size_bytes)}{/if}
							{#if g.group === 'keys'}<span class="key-note">({t('backups.keys_need_passphrase')})</span>{/if}
						</dd>
					{/each}
				</dl>
			{/if}
		</div>
	</SettingsGroup>

	<ScheduleGroup minPassphrase={status?.passphrase_min_length ?? 12} />
	<TargetsGroup />
</SettingsBody>

{#if creating && status}
	<BackupSheet {status} onclose={() => (creating = false)} onstarted={started} />
{/if}
{#if restoring}
	<RestoreDialog backup={restoring} onclose={() => (restoring = null)} onstarted={started} />
{/if}
<Dialog
	open={uploadOpen}
	title={t('backups.upload_title')}
	onclose={() => (uploadOpen = false)}
	beforeclose={() => !uploading}
>
	<p class="note">{t('backups.upload_note')}</p>
	<label class="file-label" for="backup-file">{t('backups.upload_file')}</label>
	<FilePicker id="backup-file" accept=".tar,application/x-tar" bind:files={uploadFiles} />
	<FormStatus message={uploadMessage} tone={uploading ? 'neutral' : 'error'} />
	{#snippet footer()}
		<Button onclick={() => (uploadOpen = false)} disabled={uploading}>{t('common.cancel')}</Button>
		<Button variant="primary" icon={ICONS.upload} busy={uploading} onclick={() => void upload()}
			>{t('backups.upload_go')}</Button
		>
	{/snippet}
</Dialog>
<StepUpHost />

<style>
	.group-body {
		padding-inline: var(--row-pad-x);
	}
	.note {
		margin: 0 0 var(--space-3);
		max-width: var(--measure);
		color: var(--text-muted);
		overflow-wrap: anywhere;
	}
	.notice-text {
		margin: 0 0 var(--space-2);
		overflow-wrap: anywhere;
	}
	.backups-table :global(.cell-sub) {
		display: block;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.backups-table :global(td.col-nowrap) {
		white-space: nowrap;
	}
	.contents {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-1) var(--space-3);
		margin: var(--space-3) 0 0;
		color: var(--text-muted);
		font-size: var(--text-sm);
	}
	.contents dt {
		flex-basis: 100%;
		font-weight: 600;
		color: var(--text);
	}
	.contents dd {
		margin: 0;
	}
	.key-note {
		margin-inline-start: var(--space-1);
	}
	.file-label {
		display: block;
		margin-block-end: var(--space-1);
		font-weight: 600;
	}
</style>
