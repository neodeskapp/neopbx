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

/** One muted sentence describing a device in Your devices. */
export function deviceDetail(
	d: Pick<OwnDevice, 'kind' | 'client_kind' | 'registered' | 'last_seen_at' | 'own'>,
	isThis: boolean,
	translate: (key: string, params?: Record<string, string>) => string,
	formatTime: (iso: string) => string
): string {
	const sentences: string[] = [];
	if (isThis) sentences.push(translate('own_devices.this_device'));
	const kind = translate(kindKey(d));
	if (d.registered === true) sentences.push(translate('own_devices.detail_connected', { kind }));
	else if (d.registered === false) sentences.push(translate('own_devices.detail_not_connected', { kind }));
	else sentences.push(kind);
	if (d.last_seen_at)
		sentences.push(translate('own_devices.last_seen', { time: formatTime(d.last_seen_at) }));
	if (!d.own) sentences.push(translate('own_devices.managed'));
	return `${sentences.join('. ')}.`;
}
