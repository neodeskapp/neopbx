/**
 * Runs in the pages where the person switched numbers on: turns phone
 * numbers in the text into links (detect.ts) and calls through the
 * extension when one is clicked, as it does for tel: links the page has.
 * It changes nothing else on the page and sends nothing anywhere but to
 * the extension's background.
 */

import { numberInSelection } from './detect.ts';
import { Linkifier, MARK } from './linkify.ts';
import { homePlan, PLANS } from './plans.ts';
import { t } from './texts.ts';
import { showToast } from './toast.ts';

const plan = homePlan(navigator.languages);
const links = new Linkifier(document, plan, PLANS, t);

function call(number: string): void {
	chrome.runtime
		.sendMessage({ type: 'neopbx-call', number })
		.then((r: { ok: boolean; text: string } | undefined) => r && showToast(r.text, r.ok))
		.catch(() => showToast(t('extension.call_failed'), false));
}

async function start(): Promise<void> {
	// The server's own pages never get links
	const { server } = (await chrome.storage.local.get('server')) as { server?: string };
	if (server && server === location.origin) return;
	links.scan(document.body);
	document.addEventListener(
		'click',
		(e) => {
			if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
			const a = (e.target as Element | null)?.closest?.('a');
			if (!a) return;
			const href = a.getAttribute('href') ?? '';
			const number =
				a.getAttribute(MARK) ?? (/^tel:/i.test(href) ? numberInSelection(href, plan, PLANS) : null);
			if (!number) return;
			e.preventDefault();
			call(number);
		},
		true
	);
	let pending: Node[] = [];
	let timer: ReturnType<typeof setTimeout> | null = null;
	new MutationObserver((records) => {
		for (const r of records)
			for (const n of r.addedNodes) if (n.nodeType === 1 || n.nodeType === 3) pending.push(n);
		if (timer) return;
		timer = setTimeout(() => {
			timer = null;
			const batch = pending;
			pending = [];
			for (const n of batch) if (n.isConnected) n.nodeType === 3 ? links.text(n as Text) : links.scan(n);
		}, 300);
	}).observe(document.body, { childList: true, subtree: true });
}

const w = window as unknown as { __neopbxClickToCall?: boolean };
if (!w.__neopbxClickToCall) {
	w.__neopbxClickToCall = true;
	void start();
}
