/**
 * The caller's profile picture on the incoming call notification and the
 * incoming call window. The phone system's page names the picture by its
 * address on its own server (/api/users/<id>/avatar?v=...); the app fetches
 * it with that system's session, so the server decides who may see it, and
 * never follows an address anywhere else.
 */

/** The only addresses a page may name: a picture of an account on its own server. */
const PICTURE_PATH = /^\/api\/users\/[0-9]{1,19}\/avatar\?v=[0-9a-f]{1,64}(?:&size=small)?$/;

/** The largest picture the app reads; the server's small copy is a few KiB. */
export const MAX_PICTURE_BYTES = 256 * 1024;

/** How long a notification waits for its picture before it shows without one. */
export const PICTURE_WAIT_MS = 1500;

/** Whether a page's picture address is one the app may fetch. */
export function isPicturePath(v: unknown): v is string {
	return typeof v === 'string' && PICTURE_PATH.test(v);
}

/** The picture's full address on the system's server, or null when the path is not a picture's. */
export function pictureUrl(origin: string, path: string): string | null {
	if (!isPicturePath(path)) return null;
	try {
		const base = new URL(origin);
		const u = new URL(path, base);
		return u.origin === base.origin ? u.toString() : null;
	} catch {
		return null;
	}
}

type Fetcher = (
	url: string
) => Promise<{
	ok: boolean;
	headers: { get(name: string): string | null };
	arrayBuffer(): Promise<ArrayBuffer>;
}>;

/**
 * Fetches a picture as bytes: only a JPEG or PNG answer of at most
 * MAX_PICTURE_BYTES; null for anything else, so the notification keeps the
 * app's icon.
 */
export async function fetchPicture(
	fetcher: Fetcher,
	origin: string,
	path: string
): Promise<Uint8Array | null> {
	const url = pictureUrl(origin, path);
	if (!url) return null;
	try {
		const res = await fetcher(url);
		const type = res.headers.get('content-type') ?? '';
		if (!res.ok || !/^image\/(jpeg|png)$/.test(type)) return null;
		const body = new Uint8Array(await res.arrayBuffer());
		return body.length > 0 && body.length <= MAX_PICTURE_BYTES ? body : null;
	} catch {
		return null;
	}
}

/** A data address of picture bytes for the incoming call window. */
export function pictureDataUrl(bytes: Uint8Array): string {
	const png = bytes[0] === 0x89 && bytes[1] === 0x50;
	return `data:${png ? 'image/png' : 'image/jpeg'};base64,${Buffer.from(bytes).toString('base64')}`;
}
