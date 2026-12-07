import * as v from 'valibot';
import { api, wrapped } from '#lib/api/client.ts';

const Enrolment = v.object({ link: v.string(), expires_at: v.string() });
type Enrolment = v.InferOutput<typeof Enrolment>;

export class EnrolmentState {
	current = $state<Enrolment | null>(null);
	busy = $state(false);
	expired = $state(false);
	private timer: ReturnType<typeof setTimeout> | undefined;
	private generation = 0;

	constructor(
		private issue = () => api(wrapped(Enrolment), '/api/me/app-enrolments', { method: 'POST' }),
		private now = Date.now
	) {}

	async create() {
		if (this.busy) return;
		this.clear();
		this.busy = true;
		const generation = this.generation;
		try {
			const enrolment = await this.issue();
			if (generation !== this.generation) return;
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

	clear() {
		clearTimeout(this.timer);
		this.generation++;
		this.current = null;
		this.busy = false;
		this.expired = false;
	}
}

export function enrolmentFile(link: string): Blob {
	return new Blob([link + '\n'], { type: 'text/plain;charset=utf-8' });
}
