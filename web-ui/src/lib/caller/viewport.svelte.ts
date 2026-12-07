/**
 * Which layout the caller draws, from the width of the window:
 *
 *   phone   below 720 px: one column with the tab bar at the bottom
 *   split   720 to 1099 px: the dial pad beside one column
 *   wide    from 1100 px: dial pad, the lists, and the call or a detail
 *
 * The desktop app's window and a browser tab follow the same widths.
 */

export type CallerLayout = 'phone' | 'split' | 'wide';

export const SPLIT_FROM_PX = 720;
export const WIDE_FROM_PX = 1100;

export function layoutFor(width: number): CallerLayout {
	if (width >= WIDE_FROM_PX) return 'wide';
	if (width >= SPLIT_FROM_PX) return 'split';
	return 'phone';
}

class Viewport {
	layout = $state<CallerLayout>('phone');
	private stop: (() => void) | null = null;

	/** Follows the window's width until the returned function is called */
	watch(): () => void {
		if (typeof window === 'undefined') return () => undefined;
		const read = () => (this.layout = layoutFor(window.innerWidth));
		read();
		const split = window.matchMedia(`(min-width: ${SPLIT_FROM_PX}px)`);
		const wide = window.matchMedia(`(min-width: ${WIDE_FROM_PX}px)`);
		split.addEventListener('change', read);
		wide.addEventListener('change', read);
		this.stop = () => {
			split.removeEventListener('change', read);
			wide.removeEventListener('change', read);
		};
		return () => {
			this.stop?.();
			this.stop = null;
		};
	}

	/** Sheets rise from the bottom on a phone and open beside their control elsewhere */
	get sheetMode(): 'bottom' | 'popover' {
		return this.layout === 'phone' ? 'bottom' : 'popover';
	}
}

export const viewport = new Viewport();
