/**
 * Audio helpers of the settings: the level of a block of samples for the
 * microphone meter.
 */

/**
 * The level of samples (-1 to 1) on a scale of 0 to 100: the RMS in
 * decibels, from -60 dB (0) to 0 dB (100), so speech moves the meter
 * across its range.
 */
export function levelOf(samples: ArrayLike<number>): number {
	if (!samples.length) return 0;
	let sum = 0;
	for (let i = 0; i < samples.length; i++) {
		const v = samples[i] ?? 0;
		sum += v * v;
	}
	const rms = Math.sqrt(sum / samples.length);
	if (rms <= 0) return 0;
	const db = 20 * Math.log10(rms);
	return Math.round(Math.min(100, Math.max(0, ((db + 60) / 60) * 100)));
}
