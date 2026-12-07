/**
 * The confirmation window (confirm.html): the number the extension parsed,
 * the site that asked, and Cancel (focused) or Call. It is the extension's
 * own page, so no web page can restyle, cover or click it.
 */

import type { T } from './strings.ts';

export interface AskView {
	number: string;
	site: string;
	emergency: boolean;
}

/** The host of an origin, for the line that says where the call comes from. */
export function siteName(origin: string): string {
	try {
		return new URL(origin).host || origin;
	} catch {
		return origin;
	}
}

/** Fills the page for a pending call, or says it has ended when view is null. */
export function renderAsk(
	doc: Document,
	view: AskView | null,
	t: T,
	onAnswer: (approve: boolean) => void
): void {
	const $ = (id: string) => doc.getElementById(id) as HTMLElement;
	const call = $('call') as HTMLButtonElement;
	const cancel = $('cancel') as HTMLButtonElement;
	if (!view) {
		$('title').textContent = t('extension.ask_ended');
		for (const id of ['number', 'site', 'emergency', 'actions']) $(id).hidden = true;
		return;
	}
	doc.title = $('title').textContent = t(
		view.emergency ? 'extension.ask_title_emergency' : 'extension.ask_title'
	);
	$('number').textContent = view.number;
	$('site').textContent = view.site ? t('extension.ask_from', { site: siteName(view.site) }) : '';
	$('site').hidden = !view.site;
	$('emergency').textContent = view.emergency ? t('extension.ask_emergency') : '';
	$('emergency').hidden = !view.emergency;
	call.textContent = t('extension.popup_call');
	cancel.textContent = t('extension.ask_cancel');
	let answered = false;
	const done = (approve: boolean) => {
		if (answered) return;
		answered = true;
		call.disabled = cancel.disabled = true;
		onAnswer(approve);
	};
	call.addEventListener('click', () => done(true));
	cancel.addEventListener('click', () => done(false));
	doc.addEventListener('keydown', (e) => {
		if (e.key === 'Escape') done(false);
	});
	cancel.focus();
}
