/**
 * The start page's logic without a DOM: the words and tones of the link
 * to Asterisk and of a trunk's state, the order of the devices (those not
 * registered first), and which live events make the page load again.
 */

import type { Overview, OverviewDevice, OverviewTrunk } from '#lib/api/calls.ts';

/** The link to Asterisk as a Status and a sentence */
export function linkWords(o: Overview): { key: string; tone: string; textKey: string } {
	switch (o.asterisk) {
		case 'connected':
			return { key: 'home.link_up', tone: 'good', textKey: 'home.link_up_text' };
		case 'disconnected':
			return { key: 'home.link_down', tone: 'danger', textKey: 'home.link_down_text' };
	}
	return { key: 'home.link_off', tone: 'neutral', textKey: 'home.link_off_text' };
}

export const TRUNK_STATE_KEY: Readonly<Record<OverviewTrunk['state'], string>> = {
	up: 'home.trunk_up',
	down: 'home.trunk_down',
	unknown: 'home.trunk_unknown',
	off: 'home.trunk_off'
};

export function trunkTone(state: OverviewTrunk['state']): string {
	switch (state) {
		case 'up':
			return 'good';
		case 'down':
			return 'danger';
		case 'unknown':
			return 'waiting';
	}
	return 'neutral';
}

/** Trunks that are on and up, of those that are on */
export function trunksUp(list: readonly OverviewTrunk[]): { up: number; on: number } {
	const on = list.filter((x) => x.enabled);
	return { up: on.filter((x) => x.state === 'up').length, on: on.length };
}

/**
 * The devices as the page lists them: the ones that are on and not
 * registered first (what needs a look), then the registered ones, then the
 * ones that are off; by extension within each.
 */
export function devicesInOrder(list: readonly OverviewDevice[]): OverviewDevice[] {
	const rank = (d: OverviewDevice) => (!d.enabled ? 2 : d.registered ? 1 : 0);
	return [...list].sort(
		(a, b) =>
			rank(a) - rank(b) ||
			a.extension.localeCompare(b.extension, undefined, { numeric: true }) ||
			a.name.localeCompare(b.name)
	);
}

/** The live events after which the overview loads again */
const RELOAD_TYPES = new Set([
	'call.started',
	'call.ended',
	'device.registration',
	'trunk.state',
	'pbx.link',
	'resync'
]);

export function reloadsOverview(type: string): boolean {
	return RELOAD_TYPES.has(type);
}
