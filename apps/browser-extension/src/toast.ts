/**
 * The line a page shows after a click: "Your phone rings..." or why not.
 * It lives in a shadow root, so the page's styles do not reach it. The function stands alone (no imports,
 * no outer names): the background also runs it in a tab through
 * scripting.executeScript, which sends only its source.
 */
export function showToast(text: string, ok: boolean): void {
	const ID = 'neopbx-click-to-call-toast';
	document.getElementById(ID)?.remove();
	const host = document.createElement('div');
	host.id = ID;
	const root = host.attachShadow({ mode: 'open' });
	const style = document.createElement('style');
	style.textContent = `
		:host { all: initial; }
		div { position: fixed; z-index: 2147483647; inset-block-end: 16px; inset-inline-end: 16px; max-width: min(360px, calc(100vw - 32px));
			padding: 12px 16px; border-radius: 4px; font: 14px/1.4 system-ui, sans-serif; color: #fff; background: ${ok ? '#14532d' : '#7f1d1d'};
			box-shadow: 0 2px 8px rgb(0 0 0 / 25%); }`;
	const box = document.createElement('div');
	box.setAttribute('role', ok ? 'status' : 'alert');
	box.textContent = text;
	root.append(style, box);
	(document.body ?? document.documentElement).append(host);
	setTimeout(() => host.remove(), 6000);
}
