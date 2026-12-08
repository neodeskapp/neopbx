/**
 * The player of a recording, with the real English strings.
 */
import { render, screen } from '@testing-library/svelte';
import { beforeEach, describe, expect, test } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';
import Player from '../../../src/lib/recordings/Player.svelte';
import { recording } from './fixtures.ts';

type Strings = Parameters<typeof setStrings>[2];

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
});

describe('Player', () => {
	test('streams from the audio route and names the call', () => {
		const { container } = render(Player, { recording: recording() });
		const audio = container.querySelector('audio');
		expect(audio?.getAttribute('src')).toBe('/api/recordings/5eed000000000001/audio');
		expect(audio?.getAttribute('aria-label')).toBe(
			'Recording of Caller from Berlin (+49 30 23125 992) to Mira Novak (+49 30 23125 003)'
		);
		expect(audio?.hasAttribute('controls')).toBe(true);
	});

	test('says which side is on which channel of a stereo file', () => {
		render(Player, { recording: recording() });
		expect(
			screen.getByText(
				'Stereo: Caller from Berlin (+49 30 23125 992) on the left, Mira Novak (+49 30 23125 003) on the right.'
			)
		).toBeTruthy();
	});

	test('lists the paused spans and says nothing of channels for a mixed file', () => {
		render(Player, {
			recording: recording({ stereo: false, channels: 1, pauses: [{ from_ms: 8000, to_ms: 14500 }] })
		});
		expect(screen.queryByText(/^Stereo:/)).toBeNull();
		const list = screen.getByRole('list', { name: 'Paused spans' });
		expect(list.textContent).toContain('Paused from 0:08 to 0:14: no audio');
	});
});
