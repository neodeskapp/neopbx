/**
 * The mini window: the call's small window that stays on top of other
 * windows (320 by 120). In a browser with Document Picture-in-Picture
 * (Chromium) it is that window; in the desktop app it is a window the app
 * keeps on top at a corner of the screen (apps/desktop, frame name
 * "neopbx-mini"). Both are documents of this page's origin, so the page
 * draws the same component into them; elsewhere there is no mini window
 * and the call screen offers none.
 */

/** The frame name the desktop app lets through as its mini window */
export const MINI_FRAME = 'neopbx-mini';
export const MINI_WIDTH = 320;
export const MINI_HEIGHT = 120;

export type MiniKind = 'pip' | 'desktop' | null;

interface PipApi {
	requestWindow(o: { width: number; height: number }): Promise<Window>;
	window: Window | null;
}

/** Which mini window this page can open */
export function miniKind(w: unknown = globalThis, inDesktopApp = false): MiniKind {
	if (inDesktopApp) return 'desktop';
	const pip = (w as { documentPictureInPicture?: Partial<PipApi> }).documentPictureInPicture;
	return pip && typeof pip.requestWindow === 'function' ? 'pip' : null;
}

/** Copies the page's styles, theme, language and direction into the mini window's document */
export function dressDocument(from: Document, to: Document): void {
	const html = to.documentElement;
	for (const a of ['data-theme', 'data-theme-mode', 'lang', 'dir']) {
		const v = from.documentElement.getAttribute(a);
		if (v !== null) html.setAttribute(a, v);
	}
	for (const node of Array.from(from.querySelectorAll('link[rel="stylesheet"], style'))) {
		to.head.appendChild(to.importNode(node, true));
	}
	const title = to.createElement('title');
	title.textContent = from.title;
	to.head.appendChild(title);
	to.body.style.margin = '0';
	to.body.style.background = 'var(--np-bg)';
}

/**
 * Opens the mini window and draws into it with `draw`, which gets the
 * element to mount into and answers the function that removes it. Answers
 * a function that closes the window, or null when none could open. The
 * window closing (by the person or the system) calls `onclosed`.
 */
export async function openMini(
	kind: MiniKind,
	draw: (target: HTMLElement, win: Window) => () => void,
	onclosed: () => void
): Promise<(() => void) | null> {
	let win: Window | null = null;
	if (kind === 'pip') {
		const pip = (window as unknown as { documentPictureInPicture: PipApi }).documentPictureInPicture;
		win = await pip.requestWindow({ width: MINI_WIDTH, height: MINI_HEIGHT });
	} else if (kind === 'desktop') {
		win = window.open('', MINI_FRAME, `popup,width=${MINI_WIDTH},height=${MINI_HEIGHT}`);
	}
	if (!win) return null;
	dressDocument(document, win.document);
	const target = win.document.createElement('div');
	target.className = 'np-mini-root';
	target.style.height = '100vh';
	win.document.body.replaceChildren(target);
	const undraw = draw(target, win);
	let done = false;
	const finish = () => {
		if (done) return;
		done = true;
		undraw();
		onclosed();
	};
	win.addEventListener('pagehide', finish);
	win.addEventListener('unload', finish);
	const opened = win;
	return () => {
		finish();
		opened.close();
	};
}
