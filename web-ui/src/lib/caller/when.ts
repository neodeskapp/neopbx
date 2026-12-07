/**
 * How the caller writes when something happened: the day as a word for
 * today and yesterday, else the date, and the time ("Today, 09:42").
 * Everything goes through the formats helper.
 */

import { dayKey, formatDate, formatTime } from '#lib/i18n/format.ts';
import { t } from '#lib/i18n/i18n.svelte.ts';

/** The day group of a time: "Today", "Yesterday" or the date */
export function dayWord(at: string, now = new Date()): string {
	const key = dayKey(at);
	if (key === dayKey(now)) return t('caller.day.today');
	if (key === dayKey(new Date(now.getTime() - 86_400_000))) return t('caller.day.yesterday');
	return formatDate(at);
}

/** "Today, 09:42" */
export function whenText(at: string, now = new Date()): string {
	return t('caller.day.at', { day: dayWord(at, now), time: formatTime(at) });
}
