/**
 * The server address: what people type, and the check that it is a
 * NeoPBX server (GET /api/health answers product "neopbx").
 */

/**
 * The origin of a server address as people type it: "pbx.example.com"
 * gets https://. Plain http only for this computer (localhost, 127.x,
 * ::1), where the browser's secure context and the microphone still work.
 */
export function serverOrigin(input: string): string | null {
	const t = input.trim();
	if (!t || t.length > 2048) return null;
	let u: URL;
	try {
		u = new URL(/^[a-z][a-z0-9+.-]*:\/\//i.test(t) ? t : `https://${t}`);
	} catch {
		return null;
	}
	if (u.username || u.password) return null;
	const loopback =
		u.hostname === 'localhost' || /^127(?:\.\d{1,3}){3}$/.test(u.hostname) || u.hostname === '[::1]';
	if (u.protocol === 'https:' || (u.protocol === 'http:' && loopback)) return u.origin;
	return null;
}

export type CheckResult =
	| { ok: true; origin: string; version: string }
	| { ok: false; error: 'address' | 'unreachable' | 'not_neopbx' };

/** Checks an address: its form, then the server's health answer. */
export async function checkServer(input: string, f: typeof fetch, timeoutMs = 10_000): Promise<CheckResult> {
	const origin = serverOrigin(input);
	if (!origin) return { ok: false, error: 'address' };
	let res: Response;
	try {
		res = await f(`${origin}/api/health`, {
			credentials: 'omit',
			redirect: 'error',
			signal: AbortSignal.timeout(timeoutMs)
		});
	} catch {
		return { ok: false, error: 'unreachable' };
	}
	try {
		const body = (await res.json()) as { success?: unknown; data?: { product?: unknown; version?: unknown } };
		if (body.success === true && body.data?.product === 'neopbx' && typeof body.data.version === 'string')
			return { ok: true, origin, version: body.data.version };
	} catch {
		/* not JSON */
	}
	return { ok: false, error: 'not_neopbx' };
}
