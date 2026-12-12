/**
 * A fax being written: the documents (several become one fax, in order),
 * the number or a contact with a fax number, the box it goes from, an
 * optional cover page with a note. Every change asks the server for the
 * pages as the recipient gets them (POST /api/faxes/preview), which
 * refuses what sending would, before anything is dialled; the refusal
 * says why and what to do.
 */

import { ApiError } from '#lib/api/client.ts';
import { getLimits, previewFax, sendFax, type Fax, type FaxLimits, type FaxPreview } from '#lib/api/fax.ts';
import { listPhonebook } from '#lib/api/phonebook.ts';
import { formatPhone } from '#lib/i18n/format.ts';
import { t } from '#lib/i18n/i18n.svelte.ts';
import type { FaxDraft, FaxStore } from './store.svelte.ts';

/** A contact's fax number, for the To field */
export interface FaxContact {
	name: string;
	number: string;
}

let limitsOnce: Promise<FaxLimits | null> | null = null;

function limits(): Promise<FaxLimits | null> {
	limitsOnce ??= getLimits().catch(() => null);
	return limitsOnce;
}

function megabytes(bytes: number): string {
	return `${Math.round(bytes / 1_048_576)} MB`;
}

export class FaxSend {
	files = $state.raw<File[]>([]);
	/** What the person typed: a number, or a name to look up */
	to = $state('');
	/** The contact picked for To */
	contact = $state.raw<FaxContact | null>(null);
	boxId = $state('');
	cover = $state(false);
	note = $state('');
	preview = $state.raw<FaxPreview | null>(null);
	previewing = $state(false);
	/** Why the fax would be refused and what to do, empty when it would go */
	problem = $state('');
	sending = $state(false);
	/** The fax the server took, once sent */
	sent = $state.raw<Fax | null>(null);
	matches = $state.raw<FaxContact[]>([]);
	limits = $state.raw<FaxLimits | null>(null);
	private timer: ReturnType<typeof setTimeout> | undefined;
	private abort: AbortController | null = null;
	private searchGen = 0;

	/** The list the sent fax joins, and the boxes one may send from */
	constructor(
		draft: FaxDraft,
		readonly store: FaxStore
	) {
		this.boxId = draft.boxId;
		// Documents the opening page handed in (a printout) are in the fax from the start
		if (draft.files.length) this.files = [...draft.files];
		if (draft.number) {
			this.contact = draft.name ? { name: draft.name, number: draft.number } : null;
			this.to = draft.name ? '' : formatPhone(draft.number);
		}
		void limits().then((l) => {
			this.limits = l;
			this.schedule(0);
		});
	}

	/** The number that is dialled */
	get number(): string {
		return this.contact?.number ?? this.to.trim();
	}

	get pages(): number {
		return this.preview?.pages ?? 0;
	}

	get ready(): boolean {
		return !!this.number && !!this.preview && !this.problem && !this.previewing && !this.sending;
	}

	addFiles(list: FileList | File[] | null | undefined): void {
		const add = Array.from(list ?? []);
		if (!add.length) return;
		this.files = [...this.files, ...add];
		this.schedule(0);
	}

	removeFile(i: number): void {
		this.files = this.files.filter((_, j) => j !== i);
		this.schedule(0);
	}

	moveFile(i: number, by: -1 | 1): void {
		const j = i + by;
		if (j < 0 || j >= this.files.length) return;
		const next = [...this.files];
		const [moved] = next.splice(i, 1);
		if (moved) next.splice(j, 0, moved);
		this.files = next;
		this.schedule(0);
	}

	pick(c: FaxContact | null): void {
		this.contact = c;
		this.matches = [];
		if (c) this.to = '';
		this.schedule(0);
	}

	/** Typing in To: a name looks up contacts with a fax number */
	typed(): void {
		this.contact = null;
		const q = this.to.trim();
		const my = ++this.searchGen;
		if (q.length < 2 || /^[\d\s+()/-]+$/.test(q)) {
			this.matches = [];
		} else {
			listPhonebook({ search: q, limit: 20 })
				.then((page) => {
					if (my !== this.searchGen) return;
					this.matches = page.items.flatMap((e) =>
						e.numbers.filter((n) => n.kind === 'fax').map((n) => ({ name: e.display_name, number: n.number }))
					);
				})
				.catch(() => undefined);
		}
		this.schedule();
	}

	/** Asks for the preview again after a pause in typing */
	schedule(wait = 450): void {
		clearTimeout(this.timer);
		this.timer = setTimeout(() => void this.refresh(), wait);
	}

	/** What the files break before they go up: the size limit and the formats */
	private localProblem(): string {
		const l = this.limits;
		if (!l) return '';
		const size = this.files.reduce((n, f) => n + f.size, 0);
		if (size > l.max_upload_bytes)
			return t('caller.fax.refuse.too_large', { size: megabytes(l.max_upload_bytes) });
		const pdf = this.files.some((f) => f.type === 'application/pdf' || f.name.toLowerCase().endsWith('.pdf'));
		if (pdf && !l.pdf) return t('caller.fax.refuse.pdf');
		return '';
	}

	refuse(err: unknown): string {
		const code = err instanceof ApiError ? err.code : '';
		const l = this.limits;
		switch (code) {
			case 'fax_recipient_invalid':
				return t('caller.fax.refuse.number');
			case 'fax_upload_too_large':
				return t('caller.fax.refuse.too_large', { size: megabytes(l?.max_upload_bytes ?? 0) });
			case 'fax_upload_too_many_pages':
				return t('caller.fax.refuse.too_many_pages', { pages: l?.max_pages ?? 0 });
			case 'fax_upload_unsupported':
				return t('caller.fax.refuse.unsupported');
			case 'fax_upload_corrupt':
				return t('caller.fax.refuse.corrupt');
			case 'fax_pdf_unsupported':
				return t('caller.fax.refuse.pdf');
			case 'fax_no_extension':
				return t('caller.fax.refuse.no_extension');
			default:
				return err instanceof Error && err.message ? err.message : t('caller.fax.refuse.failed');
		}
	}

	async refresh(): Promise<void> {
		this.abort?.abort();
		const local = this.localProblem();
		if (local) {
			this.problem = local;
			this.preview = null;
			return;
		}
		if (!this.boxId) return;
		if (!this.number || (!this.files.length && !this.cover)) {
			// Pages need a file or the cover; the number is checked with them
			this.preview = null;
			this.problem = '';
			return;
		}
		const abort = new AbortController();
		this.abort = abort;
		this.previewing = true;
		try {
			this.preview = await previewFax(this.fields(), 640, abort.signal);
			this.problem = '';
		} catch (err) {
			if (abort.signal.aborted) return;
			if (err instanceof ApiError && err.code === 'fax_upload_missing') {
				this.problem = '';
			} else {
				this.problem = this.refuse(err);
			}
			this.preview = null;
		} finally {
			if (this.abort === abort) this.previewing = false;
		}
	}

	private fields() {
		return {
			box_id: this.boxId,
			number: this.number,
			recipient_name: this.contact?.name ?? '',
			subject: '',
			note: this.cover ? this.note : '',
			cover: this.cover,
			file: null,
			files: this.files
		};
	}

	/** Sends the fax; true when the server took it */
	async send(): Promise<boolean> {
		if (!this.ready) return false;
		this.sending = true;
		try {
			const f = await sendFax(this.fields());
			this.sent = f;
			this.store.add(f);
			return true;
		} catch (err) {
			this.problem = this.refuse(err);
			return false;
		} finally {
			this.sending = false;
		}
	}

	stop(): void {
		clearTimeout(this.timer);
		this.abort?.abort();
	}
}
