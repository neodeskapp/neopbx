import { describe, expect, it } from 'vitest';
import { audioDevices } from '#lib/softphone/media.ts';

const d = (kind: MediaDeviceKind, deviceId: string, label = '') => ({ kind, deviceId, label });

describe('audioDevices', () => {
	it('leaves out devices without an id, as Firefox lists them before the microphone is allowed', () => {
		const all = [d('audioinput', ''), d('audioinput', ''), d('audiooutput', '')];
		expect(audioDevices(all, 'audioinput')).toEqual([]);
		expect(audioDevices(all, 'audiooutput')).toEqual([]);
	});

	it('names each id once, so a list keyed by id never holds a key twice', () => {
		const all = [
			d('audioinput', 'a', 'Headset'),
			d('audioinput', 'a', 'Headset'),
			d('audioinput', 'b', 'Webcam')
		];
		const got = audioDevices(all, 'audioinput');
		expect(got).toEqual([
			{ id: 'a', label: 'Headset' },
			{ id: 'b', label: 'Webcam' }
		]);
		expect(new Set(got.map((x) => x.id)).size).toBe(got.length);
	});

	it("keeps the kinds apart and drops the browser's own default entries", () => {
		const all = [
			d('audioinput', 'default', 'Default'),
			d('audioinput', 'communications', 'Communications'),
			d('audioinput', 'mic', 'Microphone'),
			d('audiooutput', 'out', 'Speakers'),
			d('videoinput', 'cam', 'Camera')
		];
		expect(audioDevices(all, 'audioinput')).toEqual([{ id: 'mic', label: 'Microphone' }]);
		expect(audioDevices(all, 'audiooutput')).toEqual([{ id: 'out', label: 'Speakers' }]);
	});
});
