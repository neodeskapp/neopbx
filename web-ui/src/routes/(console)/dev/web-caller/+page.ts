// The web caller's test page is a developer page, like the component kit:
// it exists in the dev server and in a build made with NEOPBX_KIT=1 (the
// browser call tests and the owner's dev instance). Any other build
// answers 404 here.
import { dev } from '$app/env';
import { error } from '@sveltejs/kit';

export function load(): void {
	if (!dev && !__NEOPBX_KIT__) error(404, 'Not Found');
}
