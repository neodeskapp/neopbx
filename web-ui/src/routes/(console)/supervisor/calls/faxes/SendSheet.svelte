<!--
  Send a fax (POST /api/faxes): the box it goes out from, the number, the
  recipient's name and a subject, a cover page with a note, and the file
  (a PDF or an image, within the limits of GET /api/fax/limits). The server
  turns the file into fax pages before it stores anything and answers a
  refused file at once; the fax then waits in the queue, or arrives at once
  in another box of the server.

  With mail to fax on, the sheet also shows the address the person writes
  to instead (GET /api/fax/mail-to-fax/me), with their secret, and makes a
  new secret on request.
-->
<script lang="ts">
	import { untrack } from 'svelte';
	import {
		getMyFaxMail,
		renewMyFaxMailSecret,
		sendFax,
		type Fax,
		type FaxBox,
		type FaxLimits,
		type FaxMailMe
	} from '#lib/api/fax.ts';
	import { fileAccept, fileProblem } from '#lib/fax/fax.ts';
	import { formatBytes, formatNumber, formatPhone } from '#lib/i18n/format.ts';
	import { t } from '#lib/i18n/i18n.svelte.ts';
	import Button from '#lib/ui/Button.svelte';
	import Checkbox from '#lib/ui/Checkbox.svelte';
	import Field from '#lib/ui/Field.svelte';
	import FilePicker from '#lib/ui/FilePicker.svelte';
	import FormSection from '#lib/ui/FormSection.svelte';
	import Input from '#lib/ui/Input.svelte';
	import Select from '#lib/ui/Select.svelte';
	import Sheet from '#lib/ui/Sheet.svelte';
	import ShowWhen from '#lib/ui/ShowWhen.svelte';
	import Textarea from '#lib/ui/Textarea.svelte';
	import { createForm } from '#lib/ui/form.svelte.ts';
	import { toast } from '#lib/ui/toasts.svelte.ts';
	import { ICONS } from '#lib/util/display.ts';

	interface Props {
		boxes: readonly FaxBox[];
		/** The box to start with, '' for the first */
		box: string;
		limits: FaxLimits | null;
		onclose: () => void;
		onsent: (f: Fax) => void;
	}

	let { boxes, box, limits, onclose, onsent }: Props = $props();

	// Mail to fax: the person's address, when they may send by mail.
	let byMail = $state.raw<FaxMailMe | null>(null);
	let renewing = $state(false);
	$effect(() => {
		untrack(() => {
			getMyFaxMail()
				.then((m) => (byMail = m.enabled && m.can_send ? m : null))
				.catch(() => (byMail = null));
		});
	});

	async function renewAddress() {
		if (renewing) return;
		renewing = true;
		try {
			byMail = await renewMyFaxMailSecret();
			toast.success(t('fax.mail_renewed'));
		} catch {
			toast.error(t('fax.action_failed'));
		} finally {
			renewing = false;
		}
	}

	let files = $state<FileList | null>(null);
	const file = $derived(files?.[0] ?? null);
	const boxOptions = $derived(
		boxes.map((b) => ({
			value: b.id,
			label: b.fax_number ? `${b.name} (${formatPhone(b.fax_number)})` : b.name
		}))
	);

	const form = createForm({
		initial: untrack(() => ({
			box_id: box || boxes[0]?.id || '',
			number: '',
			recipient_name: '',
			subject: '',
			cover: false,
			note: '',
			/** The file is outside the values (a FileList); this holds its error */
			file: ''
		})),
		validate: (v) => {
			const problem = fileProblem(file, limits);
			return {
				number: /[0-9]/.test(v.number) ? undefined : t('fax.send_to_required'),
				file: problem
					? t(problem, { size: formatBytes(limits?.max_upload_bytes ?? 0) })
					: !file && !v.cover
						? t('fax.file_required')
						: undefined
			};
		},
		submit: async (v) => {
			const sent = await sendFax({
				box_id: v.box_id,
				number: v.number.trim(),
				recipient_name: v.recipient_name.trim(),
				subject: v.subject.trim(),
				note: v.cover ? v.note.trim() : '',
				cover: v.cover,
				file
			});
			if (sent.status === 'sent') {
				const target = sent.remote_number;
				toast.success(t('fax.sent_delivered', { number: target }));
			} else {
				toast.success(t('fax.sent_queued'));
			}
			onsent(sent);
			onclose();
		}
	});

	const fileHint = $derived(
		limits
			? t(limits.pdf ? 'fax.file_hint' : 'fax.file_hint_images', {
					size: formatBytes(limits.max_upload_bytes),
					pages: formatNumber(limits.max_pages)
				})
			: ''
	);
</script>

<Sheet
	class="fax-send-sheet"
	title={t('fax.send_title')}
	status={form.status.message}
	statusTone={form.status.state === 'error' ? 'error' : 'neutral'}
	beforeclose={() => !form.busy}
	{onclose}
>
	<form id={form.id} onsubmit={form.onsubmit} novalidate>
		<Field label={t('fax.send_from')} hint={t('fax.send_from_hint')} width="medium">
			{#snippet children(f)}<Select
					{...f}
					class="fax-send-box"
					options={boxOptions}
					bind:value={form.values.box_id}
				/>{/snippet}
		</Field>
		<Field
			label={t('fax.send_to')}
			hint={t('fax.send_to_hint')}
			error={form.errors.number}
			width="medium"
			required
		>
			{#snippet children(f)}<Input
					{...f}
					class="fax-send-number"
					type="tel"
					autocomplete="off"
					data-autofocus
					bind:value={form.values.number}
				/>{/snippet}
		</Field>
		<Field label={t('fax.recipient_name')} width="medium">
			{#snippet children(f)}<Input
					{...f}
					class="fax-send-name"
					maxlength={80}
					bind:value={form.values.recipient_name}
				/>{/snippet}
		</Field>
		<Field label={t('fax.subject')}>
			{#snippet children(f)}<Input
					{...f}
					class="fax-send-subject"
					maxlength={120}
					bind:value={form.values.subject}
				/>{/snippet}
		</Field>
		<FormSection title={t('fax.file')}>
			<Field label={t('fax.file')} hint={fileHint} error={form.errors.file}>
				{#snippet children(f)}<FilePicker
						id={f.id}
						describedby={f.describedby}
						invalid={f.invalid}
						class="fax-send-file"
						accept={fileAccept(limits)}
						bind:files
					/>{/snippet}
			</Field>
			<Checkbox
				class="fax-send-cover"
				label={t('fax.cover')}
				hint={t('fax.cover_hint')}
				bind:checked={form.values.cover}
				aria-controls="fax-cover-note"
			/>
			<ShowWhen id="fax-cover-note" when={form.values.cover}>
				<Field label={t('fax.note')}>
					{#snippet children(f)}<Textarea
							{...f}
							class="fax-send-note"
							rows={4}
							maxlength={2000}
							bind:value={form.values.note}
						/>{/snippet}
				</Field>
			</ShowWhen>
		</FormSection>
		{#if byMail}
			<FormSection title={t('fax.mail_title')}>
				<Field
					label={t('fax.mail_address')}
					hint={t(byMail.number_in === 'subject' ? 'fax.mail_hint_subject' : 'fax.mail_hint_address', {
						box: byMail.box_name
					})}
				>
					{#snippet children(f)}<Input
							{...f}
							class="fax-mail-address"
							readonly
							spellcheck={false}
							value={byMail?.personal_address ?? ''}
						/>{/snippet}
				</Field>
				<div>
					<Button class="fax-mail-renew" busy={renewing} onclick={() => void renewAddress()}
						>{t('fax.mail_renew')}</Button
					>
				</div>
			</FormSection>
		{/if}
	</form>
	{#snippet footer()}
		<Button class="sheet-footer-start" onclick={onclose}>{t('common.cancel')}</Button>
		<Button variant="primary" type="submit" form={form.id} busy={form.busy} icon={ICONS.send}
			>{t('fax.send_button')}</Button
		>
	{/snippet}
</Sheet>
