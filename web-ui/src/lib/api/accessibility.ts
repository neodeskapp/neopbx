/** /api/accessibility: the signed-in account's own accessibility settings */

import { Ok, api } from './client.ts';

/** Store the settings for the account */
export function saveAccessibility(settings: object): Promise<unknown> {
	return api(Ok, '/api/accessibility', { method: 'PUT', body: settings });
}
