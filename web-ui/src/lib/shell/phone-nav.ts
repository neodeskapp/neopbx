/** The Phone area's navigation, as the web caller's layout reads it */

import type { NavArea, NavEntry } from '#lib/api/console.ts';

/** Personal pages under the Phone area beyond the Quiet web caller itself */
export function phoneMoreEntries(nav: readonly NavArea[]): NavEntry[] {
	const phone = nav.find((a) => a.id === 'phone');
	if (!phone) return [];
	return phone.entries.filter((e) => e.id !== 'phone-caller' && e.id !== 'phone' && e.href !== '/phone');
}
