/**
 * The facts of a leg's quality summary for the call log's detail
 * (docs/call-quality.md): the level and its reason, the score, the means,
 * the worst ten seconds and the share of each level. Text only; the sheet
 * puts it into Facts.
 */

import type { CallQuality } from '#lib/api/calls.ts';
import {
	formatBitRate,
	formatClock,
	formatMilliseconds,
	formatNumber,
	formatPercent
} from '#lib/i18n/format.ts';
import { QUALITY_REASON_KEY } from '#lib/softphone/labels.ts';

type T = (key: string, vars?: Record<string, string>) => string;

export interface QualityFact {
	label: string;
	value: string;
}

/** The status tone of a level. */
export function qualityTone(level: CallQuality['level']): 'good' | 'warning' | 'danger' {
	return level === 'good' ? 'good' : level === 'fair' ? 'warning' : 'danger';
}

export { qualityLine } from '#lib/softphone/labels.ts';

const pct = (v: number | null) => (v === null ? '' : formatPercent(v, { digits: 1 }));
const ms = (v: number | null) => (v === null ? '' : formatMilliseconds(v));

export function qualityFacts(q: CallQuality, t: T): QualityFact[] {
	const a = q.average;
	const w = q.worst;
	return [
		{
			label: t('calls.quality_mos'),
			value: formatNumber(q.mos, { minimumFractionDigits: 1, maximumFractionDigits: 2 })
		},
		{ label: t('calls.quality_loss'), value: pct(a.packets_lost_percent) },
		{ label: t('calls.quality_concealed'), value: pct(a.concealed_percent) },
		{ label: t('calls.quality_jitter'), value: ms(a.jitter_ms) },
		{ label: t('calls.quality_rtt'), value: ms(a.rtt_ms) },
		{
			label: t('calls.quality_bitrate'),
			value: a.bitrate_kbps === null ? '' : formatBitRate(a.bitrate_kbps * 1000)
		},
		{ label: t('calls.quality_codec'), value: q.codec ?? '' },
		{
			label: t('calls.quality_worst'),
			value: w.reason
				? t('calls.quality_worst_value', {
						start: formatClock(Math.floor(w.offset_ms / 1000)),
						score: formatNumber(w.mos, { minimumFractionDigits: 1, maximumFractionDigits: 2 }),
						reason: t(QUALITY_REASON_KEY[w.reason])
					})
				: t('calls.quality_worst_plain', {
						start: formatClock(Math.floor(w.offset_ms / 1000)),
						score: formatNumber(w.mos, { minimumFractionDigits: 1, maximumFractionDigits: 2 })
					})
		},
		{
			label: t('calls.quality_shares'),
			value: t('calls.quality_shares_value', {
				good: formatPercent(q.levels_percent.good),
				fair: formatPercent(q.levels_percent.fair),
				poor: formatPercent(q.levels_percent.poor)
			})
		},
		{ label: t('calls.quality_recoveries'), value: formatNumber(q.recoveries) },
		{
			label: t('calls.quality_relayed'),
			value: t(q.relayed ? 'calls.quality_relayed_yes' : 'calls.quality_relayed_no')
		}
	];
}
