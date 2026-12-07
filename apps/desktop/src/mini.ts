/**
 * The mini window: the web caller opens it with window.open('',
 * 'neopbx-mini') and draws the call into it (web-ui/src/lib/caller/mini.ts).
 * The app lets exactly that through from its main window, keeps it on top
 * of other windows, places it where it was last, or at the bottom corner
 * of the main screen, and remembers where it was moved to.
 */

/** The frame name the web caller asks for */
export const MINI_FRAME = 'neopbx-mini';
export const MINI_WIDTH = 320;
export const MINI_HEIGHT = 120;
/** Space between the window and the screen's edge */
const MARGIN = 16;

export interface Rect {
	x: number;
	y: number;
	width: number;
	height: number;
}

export interface Point {
	x: number;
	y: number;
}

/** Whether a window.open of the main window is the mini window */
export function isMiniRequest(url: string, frameName: string, fromMain: boolean): boolean {
	return fromMain && frameName === MINI_FRAME && (url === '' || url === 'about:blank');
}

/** A remembered place, if it is a pair of whole numbers */
export function readPoint(v: unknown): Point | null {
	if (!v || typeof v !== 'object') return null;
	const { x, y } = v as Record<string, unknown>;
	return Number.isInteger(x) && Number.isInteger(y) ? { x: x as number, y: y as number } : null;
}

/**
 * Where the mini window opens: the remembered place when the whole window
 * is still on one of the screens' work areas (a screen may be gone), else
 * the bottom end corner of the main screen (left in right-to-left
 * languages).
 */
export function miniBounds(saved: Point | null, areas: readonly Rect[], primary: Rect, rtl = false): Rect {
	const size = { width: MINI_WIDTH, height: MINI_HEIGHT };
	if (saved) {
		const fits = areas.some(
			(a) =>
				saved.x >= a.x &&
				saved.y >= a.y &&
				saved.x + MINI_WIDTH <= a.x + a.width &&
				saved.y + MINI_HEIGHT <= a.y + a.height
		);
		if (fits) return { ...saved, ...size };
	}
	const x = rtl ? primary.x + MARGIN : primary.x + primary.width - MINI_WIDTH - MARGIN;
	const y = primary.y + primary.height - MINI_HEIGHT - MARGIN;
	return { x, y, ...size };
}
