/**
 * Join, the attended transfer and Record find the engine's call by the
 * device this browser registered as (every browser is a device of its
 * own); the favourites stay on the person's web device, the same in every
 * browser.
 */
import { afterEach, expect, test } from 'vitest';
import { caller } from '../../../src/lib/webcaller/caller.svelte.ts';

afterEach(() => {
	caller.phone = null;
	caller.profile = null;
});

test("calls are matched by the device this browser registered as, favourites by the person's web device", () => {
	caller.profile = { web_device_id: '2' } as never;
	caller.phone = { snapshot: { device_id: '25' } } as never;
	expect(caller.deviceId).toBe('25');
	expect(caller.favouritesDeviceId).toBe('2');
	// Before this browser registered, only the profile names a device
	caller.phone = { snapshot: { device_id: null } } as never;
	expect(caller.deviceId).toBe('2');
});
