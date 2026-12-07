/**
 * The mini window's state: which kind this page can open (mini.ts), whether
 * it is open, and opening it with the live call drawn in (MiniHost). It
 * closes itself when the last call is over.
 */

import { mount, unmount } from 'svelte';
import { desktopBridge } from '#lib/desktop/bridge.ts';
import MiniHost from './MiniHost.svelte';
import { miniKind, openMini, type MiniKind } from './mini.ts';

class Mini {
	kind = $state<MiniKind>(null);
	open = $state(false);
	private close: (() => void) | null = null;

	/** Learns which mini window the page can open; the layout calls it once */
	detect(): void {
		this.kind = miniKind(globalThis, desktopBridge() !== null);
	}

	async show(): Promise<void> {
		if (this.open || !this.kind) return;
		try {
			this.close = await openMini(
				this.kind,
				(target, win) => {
					const app = mount(MiniHost, { target, props: { win } });
					return () => void unmount(app);
				},
				() => {
					this.open = false;
					this.close = null;
				}
			);
			this.open = this.close !== null;
		} catch {
			// The browser refused (no user gesture, a policy): the call screen stays as it is
			this.open = false;
		}
	}

	hide(): void {
		this.close?.();
		this.close = null;
		this.open = false;
	}
}

export const mini = new Mini();
