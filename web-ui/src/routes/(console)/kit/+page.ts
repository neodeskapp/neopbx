// The component kit is a developer page: it exists in the dev server, and in
// a build made with NEOPBX_KIT=1 (for screenshots and the kit's browser
// tests). Any other build answers 404 here, so the page is never reachable.
import { dev } from '$app/env';
import { error } from '@sveltejs/kit';

export function load(): void {
	if (!dev && !__NEOPBX_KIT__) error(404, 'Not Found');
}
