/**
 * Words for the person's own devices (docs/own-devices.md).
 */

import type { OwnDevice } from '#lib/api/owndevices.ts';

/** The language key of a device's kind: what made it, else what it is. */
export function kindKey(d: Pick<OwnDevice, 'kind' | 'client_kind'>): string {
	switch (d.client_kind) {
		case 'web':
			return 'own_devices.kind_web';
		case 'desktop':
			return 'own_devices.kind_desktop';
		case 'mobile':
			return 'own_devices.kind_app';
	}
	switch (d.kind) {
		case 'desk_phone':
			return 'own_devices.kind_desk_phone';
		case 'web':
			return 'own_devices.kind_web';
		case 'app':
			return 'own_devices.kind_app';
	}
	return 'own_devices.kind_other';
}
