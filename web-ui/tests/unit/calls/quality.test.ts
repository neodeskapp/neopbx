/**
 * The words and numbers of a leg's quality summary in the call log
 * (lib/calls/quality.ts), with the real English strings.
 */
import fs from 'node:fs';
import path from 'node:path';
import { beforeEach, describe, expect, test } from 'vitest';
import type { CallQuality } from '../../../src/lib/api/calls.ts';
import { qualityFacts, qualityLine, qualityTone } from '../../../src/lib/calls/quality.ts';
import { setStrings, t } from '../../../src/lib/i18n/i18n.svelte.ts';

const en = JSON.parse(
	fs.readFileSync(
		path.resolve(__dirname, '../../../../neopbx-server/console/static/files/lang/en.json'),
		'utf8'
	)
);
const answered = JSON.parse(
	fs.readFileSync(path.resolve(__dirname, '../../fixtures/calls/call-answered.json'), 'utf8')
).data;
const q: CallQuality = answered.legs[1].quality;

beforeEach(() => setStrings('en', 'ltr', en));

describe('a quality summary in words', () => {
	test('the level with its reason, and the tone of each level', () => {
		expect(qualityLine(q, t)).toBe('Fair connection: high packet loss');
		expect(qualityLine({ level: 'good', reason: null }, t)).toBe('Good connection');
		expect(qualityLine({ level: 'poor', reason: 'no_audio' }, t)).toBe('Poor connection: no audio arrives');
		expect([qualityTone('good'), qualityTone('fair'), qualityTone('poor')]).toEqual([
			'good',
			'warning',
			'danger'
		]);
	});

	test('the facts: score, means, the worst stretch and the shares', () => {
		const facts = Object.fromEntries(qualityFacts(q, t).map((f) => [f.label, f.value]));
		expect(facts).toMatchObject({
			'Score (MOS, 1 to 4.5)': '3.71',
			'Packets lost': '3.4%',
			'Audio filled in': '4.1%',
			Jitter: '11 ms',
			'Round trip': '39 ms',
			Bitrate: '32 kbit/s',
			Codec: 'opus',
			'Worst 10 seconds': 'From 1:36: score 2.41, high packet loss',
			'Time at each level': 'Good 62%, fair 24%, poor 14%',
			'Times the audio was restored': '1',
			'Through a TURN relay': 'No'
		});
	});

	test('numbers the device did not have stay empty, and a good worst stretch has no reason', () => {
		const sparse: CallQuality = {
			...q,
			average: {
				packets_lost_percent: null,
				jitter_ms: null,
				rtt_ms: null,
				bitrate_kbps: null,
				concealed_percent: null
			},
			worst: { ...q.worst, reason: null, mos: 4.3 },
			relayed: true
		};
		const facts = Object.fromEntries(qualityFacts(sparse, t).map((f) => [f.label, f.value]));
		expect(facts['Packets lost']).toBe('');
		expect(facts.Bitrate).toBe('');
		expect(facts['Worst 10 seconds']).toBe('From 1:36: score 4.3');
		expect(facts['Through a TURN relay']).toBe('Yes');
	});
});
