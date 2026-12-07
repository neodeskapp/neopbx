/**
 * One's own status (the statuses part, GET /api/me/status): read once
 * when the caller starts, changed from the status sheet. The words of the
 * two own statuses come from the server's names when it has them.
 */

import { ApiError } from '#lib/api/client.ts';
import { getMyStatus, setStatus, type ExtensionStatus, type StatusValue } from '#lib/api/forwarding.ts';
import { t } from '#lib/i18n/i18n.svelte.ts';

const KEY: Record<StatusValue, string> = {
	available: 'webcaller.status.available',
	away: 'webcaller.lamp.away',
	dnd: 'webcaller.lamp.dnd',
	custom_1: 'webcaller.status.custom_1',
	custom_2: 'webcaller.status.custom_2'
};

class MyStatus {
	current = $state.raw<ExtensionStatus | null>(null);
	failed = $state(false);

	async load(): Promise<void> {
		try {
			this.current = await getMyStatus();
			this.failed = false;
		} catch {
			this.failed = true;
		}
	}

	word(s: StatusValue): string {
		const names = this.current?.names;
		if (s === 'custom_1' && names?.custom_1) return names.custom_1;
		if (s === 'custom_2' && names?.custom_2) return names.custom_2;
		return t(KEY[s]);
	}

	/** Sets the status; answers the sentence that says what happened */
	async choose(extensionId: string, s: StatusValue): Promise<string> {
		try {
			this.current = await setStatus(extensionId, { status: s, message: '' });
			return t('webcaller.status.changed', { status: this.word(s) });
		} catch (err) {
			return err instanceof ApiError && err.message ? err.message : t('webcaller.status.change_failed');
		}
	}
}

export const myStatus = new MyStatus();
