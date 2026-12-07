import * as v from 'valibot';
import { api, Ok, wrapped } from '#lib/api/client.ts';
import type { ConsoleEvent } from '#lib/shell/live-events.svelte.ts';

const Enrolment = v.object({ link: v.string(), expires_at: v.string() });
type Enrolment = v.InferOutput<typeof Enrolment>;

const RedeemedEnrolment = v.object({
	session_id: v.string(),
	name: v.string(),
	kind: v.string()
});

export class EnrolmentState {
	current = $state<Enrolment | null>(null);
	busy = $state(false);
	expired = $state(false);
	redeemedName = $state<string | null>(null);
	private timer: ReturnType<typeof setTimeout> | undefined;
	private generation = 0;
	private cancelledGeneration = 0;

	constructor(
		private issue = () => api(wrapped(Enrolment), '/api/me/app-enrolments', { method: 'POST' }),
		private now = Date.now,
		private cancel = () => api(Ok, '/api/me/app-enrolments', { method: 'DELETE' }).then(() => undefined)
	) {}

	async create() {
		if (this.busy) return;
		this.clear();
		this.busy = true;
		const generation = this.generation;
		try {
			const enrolment = await this.issue();
			if (generation !== this.generation) {
				if (this.cancelledGeneration > generation) {
					void this.cancel().catch(() => undefined);
				}
				return;
			}
			const remaining = Date.parse(enrolment.expires_at) - this.now();
			if (remaining <= 0) {
				this.expired = true;
				return;
			}
			this.current = enrolment;
			this.timer = setTimeout(() => {
				this.clear();
				this.expired = true;
			}, remaining);
		} finally {
			if (generation === this.generation) this.busy = false;
		}
	}

	async hide() {
		const hadCode = this.current !== null || this.busy;
		this.clear();
		this.cancelledGeneration = this.generation;
		if (!hadCode) return;
		this.busy = true;
		const generation = this.generation;
		try {
			await this.cancel();
		} finally {
			if (generation === this.generation) this.busy = false;
		}
	}

	onEvent(event: ConsoleEvent): boolean {
		if (event.type !== 'app_enrolment.redeemed') return false;
		const parsed = v.safeParse(RedeemedEnrolment, event.enrolment);
		if (!parsed.success) return false;
		const wasShowing = this.current !== null || this.busy;
		this.clear();
		if (wasShowing) {
			this.redeemedName = parsed.output.name;
		}
		return true;
	}

	clear() {
		clearTimeout(this.timer);
		this.timer = undefined;
		this.generation++;
		this.current = null;
		this.busy = false;
		this.expired = false;
		this.redeemedName = null;
	}
}

export function enrolmentFile(link: string): Blob {
	return new Blob([link + '\n'], { type: 'text/plain;charset=utf-8' });
}
