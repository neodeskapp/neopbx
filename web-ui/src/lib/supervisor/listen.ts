/**
 * Starting a listen-in session from a page: the server rings the person's
 * device, which joins the call once answered. The page says near the row
 * that the phone rings, or why the server refused.
 */

import { ApiError } from '#lib/api/client.ts';
import { startMonitor, type Mode } from '#lib/api/supervisor.ts';
import { t } from '#lib/i18n/i18n.svelte.ts';
import { toast } from '#lib/ui/toasts.svelte.ts';
import { MODE_DONE_KEY } from './forms.ts';

/** Starts a session and says how it went. Resolves with the supervisor's call id, or null */
export async function listenIn(
	callId: string,
	mode: Mode,
	party: string,
	extensionId = ''
): Promise<string | null> {
	try {
		const started = await startMonitor(callId, mode, extensionId);
		toast.success(t(MODE_DONE_KEY[mode], { name: party }));
		return started.call_id;
	} catch (err) {
		toast.error(err instanceof ApiError && err.status !== 500 ? err.message : t('supervisor.listen_failed'));
		return null;
	}
}
