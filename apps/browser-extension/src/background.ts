/**
 * The extension's background (a service worker in Chromium, an event page
 * in Firefox). It
 *
 * - registers the content script for the sites where numbers become links
 *   (sites.ts) whenever the settings or the granted sites change;
 * - adds "Call the selected number" to the context menu of a selection;
 * - places the calls the content script asks for (calling.ts).
 */

import { numberInSelection } from './detect.ts';
import { homePlan, PLANS } from './plans.ts';
import { scriptMatches } from './sites.ts';
import { load } from './storage.ts';
import { callNumber } from './calling.ts';
import { t } from './texts.ts';
import { showToast } from './toast.ts';

const SCRIPT_ID = 'neopbx-numbers';
const MENU_ID = 'neopbx-call-selection';

/** Registers the content script anew from the settings and the granted sites. */
export async function syncContentScript(): Promise<void> {
	const [s, perms] = await Promise.all([load(), chrome.permissions.getAll()]);
	const plan = scriptMatches(s, perms.origins ?? [], s.server || null);
	const existing = await chrome.scripting.getRegisteredContentScripts({ ids: [SCRIPT_ID] });
	if (existing.length) await chrome.scripting.unregisterContentScripts({ ids: [SCRIPT_ID] });
	if (!plan) return;
	await chrome.scripting.registerContentScripts([
		{
			id: SCRIPT_ID,
			matches: plan.matches,
			excludeMatches: plan.excludeMatches.length ? plan.excludeMatches : undefined,
			js: ['content.js'],
			css: ['content.css'],
			runAt: 'document_idle',
			allFrames: false,
			persistAcrossSessions: true
		}
	]);
}

function createMenu(): void {
	chrome.contextMenus.removeAll(() => {
		chrome.contextMenus.create({ id: MENU_ID, title: t('extension.menu_call'), contexts: ['selection'] });
	});
}

async function toast(tabId: number | undefined, text: string, ok: boolean): Promise<void> {
	if (tabId === undefined || tabId < 0) return;
	try {
		await chrome.scripting.executeScript({ target: { tabId }, func: showToast, args: [text, ok] });
	} catch {
		/* a page the extension may not touch (the browser's own pages) */
	}
}

chrome.runtime.onInstalled.addListener(() => {
	createMenu();
	void syncContentScript();
});
chrome.runtime.onStartup.addListener(() => {
	createMenu();
	void syncContentScript();
});
chrome.permissions.onAdded.addListener(() => void syncContentScript());
chrome.permissions.onRemoved.addListener(() => void syncContentScript());
chrome.storage.onChanged.addListener((changes, area) => {
	if (area === 'local' && ('mode' in changes || 'blocked' in changes || 'server' in changes))
		void syncContentScript();
});

chrome.contextMenus.onClicked.addListener((info, tab) => {
	if (info.menuItemId !== MENU_ID) return;
	const number = numberInSelection(info.selectionText ?? '', homePlan(navigator.languages), PLANS);
	if (!number) {
		void toast(tab?.id, t('extension.no_number'), false);
		return;
	}
	void callNumber(number, t).then((r) => toast(tab?.id, r.text, r.ok));
});

chrome.runtime.onMessage.addListener((msg: unknown, sender, reply) => {
	if (sender.id !== chrome.runtime.id || typeof msg !== 'object' || msg === null) return false;
	const m = msg as { type?: unknown; number?: unknown };
	if (m.type === 'neopbx-call') {
		if (typeof m.number !== 'string' || !/^\+?[0-9*#]{1,32}$/.test(m.number)) {
			reply({ ok: false, text: t('extension.no_number') });
			return false;
		}
		void callNumber(m.number, t).then(reply);
		return true;
	}
	if (m.type === 'neopbx-sync') {
		void syncContentScript().then(() => reply({ ok: true }));
		return true;
	}
	return false;
});
