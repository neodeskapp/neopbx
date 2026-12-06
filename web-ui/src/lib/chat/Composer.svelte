<!--
  The composer under a thread: the text (Enter sends, Shift+Enter makes a
  new line, Escape ends a reply or an edit), files to attach in team chat,
  quick replies in a conversation with a contact, and Send. Emoji come from
  the system's own picker, which every text field takes; the hint under
  the field says how to open it. It says near the field why a message did
  not go out.
-->
<script lang="ts">
	import { uploadFile, type ChatFile, type ChatMessage, type ChatQuickReply } from '#lib/api/chat.ts';
	import { formatBytes } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import FormStatus from '#lib/ui/FormStatus.svelte';
	import IconButton from '#lib/ui/IconButton.svelte';
	import MenuButton from '#lib/ui/MenuButton.svelte';
	import MenuItem from '#lib/ui/MenuItem.svelte';
	import Textarea from '#lib/ui/Textarea.svelte';

	interface Props {
		/** The field's name for screen readers: "Message to Ben Schulz" */
		label: string;
		/** Files may be attached (team chat; channels carry text only) */
		files: boolean;
		/** The file extensions the server takes, for the picker */
		accept?: string;
		maxRunes: number;
		quickReplies?: ChatQuickReply[];
		replyTo?: ChatMessage | null;
		editing?: ChatMessage | null;
		disabled?: boolean;
		onsend: (body: string, fileIds: string[]) => Promise<void>;
		onedit?: (m: ChatMessage, body: string) => Promise<void>;
		oncancel?: () => void;
		ontype?: () => void;
	}

	let {
		label,
		files: allowFiles,
		accept = '',
		maxRunes,
		quickReplies = [],
		replyTo = null,
		editing = null,
		disabled = false,
		onsend,
		onedit,
		oncancel,
		ontype
	}: Props = $props();

	const hintId = `composer-hint-${Math.random().toString(36).slice(2, 8)}`;
	let text = $state('');
	let attached = $state.raw<ChatFile[]>([]);
	let busy = $state(false);
	let uploading = $state(false);
	let error = $state('');
	let field = $state<HTMLTextAreaElement | null>(null);
	let picker = $state<HTMLInputElement | null>(null);

	// An edit starts with the message's text
	let lastEdit: string | null = null;
	$effect(() => {
		const id = editing?.id ?? null;
		if (id !== lastEdit) {
			lastEdit = id;
			if (editing) {
				text = editing.body;
				field?.focus();
			}
		}
	});
	$effect(() => {
		if (replyTo) field?.focus();
	});

	const runes = $derived([...text].length);
	const tooLong = $derived(runes > maxRunes);
	const empty = $derived(text.trim() === '' && attached.length === 0);

	async function submit() {
		if (busy || disabled || empty || tooLong) return;
		busy = true;
		error = '';
		try {
			if (editing && onedit) await onedit(editing, text);
			else
				await onsend(
					text,
					attached.map((f) => f.id)
				);
			text = '';
			attached = [];
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('chat.send_failed');
		} finally {
			busy = false;
			field?.focus();
		}
	}

	function keydown(e: KeyboardEvent) {
		if (e.key === 'Enter' && !e.shiftKey && !e.isComposing) {
			e.preventDefault();
			void submit();
		} else if (e.key === 'Escape' && (replyTo || editing)) {
			e.preventDefault();
			if (editing) text = '';
			oncancel?.();
		}
	}

	async function pick() {
		const list = picker?.files;
		if (!list?.length) return;
		uploading = true;
		error = '';
		try {
			for (const f of Array.from(list)) attached = [...attached, await uploadFile(f)];
		} catch (err) {
			error = err instanceof Error && err.message ? err.message : t('chat.upload_failed');
		} finally {
			uploading = false;
			if (picker) picker.value = '';
		}
	}

	function insert(q: ChatQuickReply) {
		text = text ? text.replace(/\s*$/, '\n') + q.body : q.body;
		field?.focus();
	}
</script>

<form
	class="composer"
	onsubmit={(e) => {
		e.preventDefault();
		void submit();
	}}
>
	{#if replyTo || editing}
		<div class="context">
			<span class="context-text">
				{#if editing}{t('chat.editing')}{:else if replyTo}{t('chat.replying_to', {
						name: replyTo.author.name || t('chat.someone')
					})}{/if}
			</span>
			<IconButton
				icon="close"
				label={editing ? t('chat.cancel_edit') : t('chat.cancel_reply')}
				onclick={() => {
					if (editing) text = '';
					oncancel?.();
				}}
			/>
		</div>
	{/if}
	{#if attached.length}
		<ul class="attached" aria-label={t('chat.attached_files')}>
			{#each attached as f (f.id)}
				<li>
					<span>{f.name}</span>
					<span class="size">{formatBytes(f.size_bytes)}</span>
					<IconButton
						icon="close"
						label={t('chat.remove_file', { name: f.name })}
						onclick={() => (attached = attached.filter((x) => x.id !== f.id))}
					/>
				</li>
			{/each}
		</ul>
	{/if}
	<div class="row">
		<Textarea
			bind:element={field}
			bind:value={text}
			class="composer-input"
			rows={2}
			aria-label={label}
			describedby={hintId}
			invalid={tooLong}
			{disabled}
			onkeydown={keydown}
			oninput={() => ontype?.()}
		/>
		<div class="tools">
			{#if allowFiles && !editing}
				<input
					bind:this={picker}
					type="file"
					class="sr-only"
					tabindex="-1"
					aria-label={t('chat.attach')}
					multiple
					{accept}
					onchange={() => void pick()}
				/>
				<IconButton
					icon="attach_file"
					label={t('chat.attach')}
					disabled={disabled || uploading}
					onclick={() => picker?.click()}
				/>
			{/if}
			{#if quickReplies.length && !editing}
				<MenuButton label={t('chat.quick_replies')} icon="quickreply" variant="ghost" align="end" {disabled}>
					{#each quickReplies as q (q.id)}
						<MenuItem hint={q.category} onselect={() => insert(q)}>{q.title}</MenuItem>
					{/each}
				</MenuButton>
			{/if}
			<Button
				type="submit"
				variant="primary"
				icon="send"
				busy={busy || uploading}
				disabled={disabled || empty || tooLong}>{editing ? t('chat.save_edit') : t('chat.send')}</Button
			>
		</div>
	</div>
	<p class="hint" id={hintId}>
		{#if tooLong}{t('chat.too_long', { max: maxRunes })}{:else}{t('chat.composer_hint')}{/if}
	</p>
	{#if error}<FormStatus tone="error" message={error} />{/if}
</form>

<style>
	.composer {
		display: flex;
		flex-direction: column;
		gap: var(--space-1);
		padding: var(--space-3);
		border-top: 1px solid var(--rule);
		background: var(--bg);
	}
	.row {
		display: flex;
		align-items: flex-end;
		gap: var(--space-2);
	}
	.row :global(.composer-input) {
		flex: 1;
		min-width: 0;
		min-height: 44px;
		max-height: 12rem;
	}
	.tools {
		display: flex;
		align-items: center;
		gap: var(--space-1);
	}
	.hint {
		margin: 0;
		font-size: var(--text-xs);
		color: var(--text-muted);
	}
	.context {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-2);
		font-size: var(--text-sm);
		color: var(--text-muted);
	}
	.attached {
		display: flex;
		flex-wrap: wrap;
		gap: var(--space-2);
		margin: 0;
		padding: 0;
		list-style: none;
		font-size: var(--text-sm);
	}
	.attached li {
		display: inline-flex;
		align-items: center;
		gap: var(--space-2);
		padding-inline-start: var(--space-2);
		border: 1px solid var(--rule);
		border-radius: var(--radius);
	}
	.size {
		color: var(--text-muted);
	}
	@media (max-width: 599px) {
		.row {
			flex-direction: column;
			align-items: stretch;
		}
		.tools {
			justify-content: flex-end;
		}
	}
</style>
