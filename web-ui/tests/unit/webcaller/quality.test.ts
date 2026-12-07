/**
 * The developer page's call quality bars (lib/webcaller/QualityBars.svelte),
 * used on /dev/web-caller.
 */
import { render, screen } from '@testing-library/svelte';
import { beforeEach, describe, expect, test } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import type { Quality } from '../../../src/lib/softphone/types.ts';
import QualityBars from '../../../src/lib/webcaller/QualityBars.svelte';

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => setStrings('en', 'ltr', en as unknown as Strings));

describe('QualityBars', () => {
	const q = (level: Quality['level'], reason: Quality['reason']): Quality => ({
		rtt_ms: 40,
		jitter_ms: 5,
		packets_lost_percent: 0,
		concealed_percent: 0,
		bitrate_kbps: 32,
		codec: 'opus',
		relayed: false,
		mos: 4.3,
		level,
		reason
	});

	test.each([
		['good', null, 3, 'Good connection'],
		['fair', 'latency', 2, 'Fair connection: long delay'],
		['poor', 'packet_loss', 1, 'Poor connection: high packet loss']
	] as const)('%s lights %i bars and says "%s"', (level, reason, bars, text) => {
		const { container } = render(QualityBars, { quality: q(level, reason) });
		const p = screen.getByTestId('call-quality');
		expect(p).toHaveAttribute('data-level', level);
		expect(p).toHaveTextContent(text);
		expect(container.querySelectorAll('.bar.on')).toHaveLength(bars);
		// The bars are decoration; the words carry the meaning
		expect(container.querySelector('.bars')).toHaveAttribute('aria-hidden', 'true');
	});

	test('nothing before the first stretch was measured', () => {
		render(QualityBars, { quality: null });
		expect(screen.queryByTestId('call-quality')).toBeNull();
	});
});
