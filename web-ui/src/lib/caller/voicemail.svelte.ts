/**
 * The person's voicemail messages for the Voicemail tab: their own box
 * (GET /api/voicemail/my-boxes), its messages newest first, all, new or
 * heard ones. Playing a message marks it heard; Delete removes it.
 */

import { ApiError } from '#lib/api/client.ts';
import { listMessages, listMyBoxes, type Message, type MyBox } from '#lib/api/voicemail.ts';
import { t } from '#lib/i18n/i18n.svelte.ts';
import { pickBox } from '#lib/voicemail/voicemail.ts';

export type VoicemailFilter = '' | 'new' | 'heard';

class Voicemail {
	box = $state.raw<MyBox | null>(null);
	messages = $state.raw<Message[]>([]);
	total = $state(0);
	filter = $state<VoicemailFilter>('');
	state = $state<'loading' | 'ready' | 'error' | 'none'>('loading');
	error = $state('');
	private gen = 0;

	async load(): Promise<void> {
		const my = ++this.gen;
		if (!this.messages.length) this.state = 'loading';
		try {
			if (!this.box) this.box = pickBox((await listMyBoxes()).items, null);
			const box = this.box;
			if (!box) {
				this.state = 'none';
				return;
			}
			const page = await listMessages(box.id, { heard: this.filter, limit: 100, offset: 0 });
			if (my !== this.gen) return;
			this.messages = page.items;
			this.total = page.total;
			this.state = 'ready';
		} catch (err) {
			if (my !== this.gen) return;
			this.error = err instanceof ApiError && err.message ? err.message : t('caller.voicemail.load_failed');
			this.state = 'error';
		}
	}

	show(filter: VoicemailFilter): void {
		this.filter = filter;
		void this.load();
	}

	replace(m: Message): void {
		this.messages = this.messages.map((x) => (x.id === m.id ? m : x));
	}

	remove(id: string): void {
		this.messages = this.messages.filter((x) => x.id !== id);
		this.total = Math.max(0, this.total - 1);
	}
}

export const voicemail = new Voicemail();
