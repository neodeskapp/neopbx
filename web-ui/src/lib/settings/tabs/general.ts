/**
 * Settings › General: the check of the console address before the server
 * sees it (no DOM, unit tested). The server checks it again.
 */

/** '' for an empty or fitting address, else the key of the sentence that says why not */
export function checkPublicUrl(raw: string): string {
	const text = raw.trim();
	if (text === '') return '';
	let u: URL;
	try {
		u = new URL(text);
	} catch {
		return 'settings.public_url_invalid';
	}
	if (u.protocol !== 'http:' && u.protocol !== 'https:') return 'settings.public_url_invalid';
	if (u.username || u.password || u.search || u.hash || (u.pathname !== '/' && u.pathname !== '')) {
		return 'settings.public_url_invalid';
	}
	return '';
}
