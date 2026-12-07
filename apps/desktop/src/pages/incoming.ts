/**
 * The incoming call window: who calls, Answer and Decline. It shows the
 * newest call that rings; the web caller in the main window takes the
 * call, so this window only passes the button on.
 */

import { appApi, setUpTexts, type RingingCall } from './app-api.ts';

const $ = <E extends HTMLElement>(id: string) => document.getElementById(id) as E;

async function main(): Promise<void> {
	const t = await setUpTexts();
	let current: RingingCall | null = null;
	appApi.onRinging((calls) => {
		current = calls[calls.length - 1] ?? null;
		if (!current) return;
		$('who').textContent = current.name || current.number || t('desktop.incoming_unknown');
		$('number').textContent = current.name ? current.number : '';
		document.title = t('desktop.incoming_title');
		$('answer').focus();
	});
	$('answer').onclick = () => current && appApi.callAction({ action: 'answer', call_id: current.call_id });
	$('decline').onclick = () => current && appApi.callAction({ action: 'decline', call_id: current.call_id });
	document.addEventListener('keydown', (e) => {
		if (e.key === 'Escape' && current) appApi.callAction({ action: 'decline', call_id: current.call_id });
	});
}

void main();
