/**
 * A clock that ticks every second while something reads it: the call
 * timers, on hold, reconnecting and recording. Reading secondNow() inside
 * markup or $derived subscribes to it; it stops when nothing reads it.
 */

import { createSubscriber } from 'svelte/reactivity';

let now = Date.now();

const subscribe = createSubscriber((update) => {
	now = Date.now();
	const timer = setInterval(() => {
		now = Date.now();
		update();
	}, 1000);
	return () => clearInterval(timer);
});

export function secondNow(): number {
	subscribe();
	return now;
}
