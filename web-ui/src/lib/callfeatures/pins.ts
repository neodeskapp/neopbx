/**
 * The rule for PINs people dial (server package pinhash): 4 to 12 digits,
 * not one digit repeated and not a run up or down. The server checks it
 * too; the sheets say it before they send.
 */
export type PinProblem = 'digits' | 'simple' | null;

export function pinProblem(pin: string): PinProblem {
	if (!/^[0-9]{4,12}$/.test(pin)) return 'digits';
	let same = true;
	let up = true;
	let down = true;
	for (let i = 1; i < pin.length; i++) {
		const d = pin.charCodeAt(i) - pin.charCodeAt(i - 1);
		same &&= d === 0;
		up &&= d === 1 || d === -9;
		down &&= d === -1 || d === 9;
	}
	return same || up || down ? 'simple' : null;
}

/** The language key of a PIN problem */
export const PIN_PROBLEM_KEY: Readonly<Record<'digits' | 'simple', string>> = {
	digits: 'api_errors.pin_invalid',
	simple: 'api_errors.pin_too_simple'
};

/** A dial code: * or # and up to seven more of 0-9, * and # (or empty to turn it off) */
export function codeValid(code: string): boolean {
	return code === '' || /^[*#][0-9*#]{1,7}$/.test(code);
}
