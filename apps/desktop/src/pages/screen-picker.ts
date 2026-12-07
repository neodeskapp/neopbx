/**
 * Screen and window picker for meeting screen sharing (desktopCapturer) in the
 * Quiet design. Thumbnails load from neopbx-app://pages/thumbnails/ under the
 * page's strict CSP.
 */

import { appApi, setUpTexts, type ScreenPickerPayload, type ScreenSourceView } from './app-api.ts';

const $ = <E extends HTMLElement>(id: string) => document.getElementById(id) as E;

type Filter = 'all' | 'screen' | 'window';

async function main(): Promise<void> {
	let allSources: ScreenSourceView[] = [];
	let filter: Filter = 'all';
	let selectedId: string | null = null;
	let queued: ScreenPickerPayload | null = null;
	let renderPayload: ((payload: ScreenPickerPayload) => void) | null = null;

	appApi.onScreenSources((payload) => {
		queued = payload;
		if (renderPayload) renderPayload(payload);
	});

	const tr = await setUpTexts();

	const renderGrid = () => {
		const grid = $('screen-grid');
		const empty = $('screen-empty');
		const share = $<HTMLButtonElement>('share');
		grid.textContent = '';

		const visible = allSources.filter((s) => filter === 'all' || s.kind === filter);
		if (!visible.length) {
			selectedId = null;
			empty.hidden = false;
			share.disabled = true;
			return;
		}
		empty.hidden = true;
		if (!selectedId || !visible.some((s) => s.id === selectedId)) {
			selectedId = visible[0]!.id;
		}
		share.disabled = !selectedId;

		for (const src of visible) {
			const card = document.createElement('button');
			card.type = 'button';
			card.className = 'screen-card';
			card.setAttribute('role', 'radio');
			card.setAttribute('aria-checked', String(src.id === selectedId));
			card.dataset.sourceId = src.id;

			const img = document.createElement('img');
			img.src = src.thumbnailUrl;
			img.alt = '';

			const label = document.createElement('span');
			label.textContent = src.name;

			card.append(img, label);
			card.onclick = () => {
				selectedId = src.id;
				share.disabled = false;
				for (const item of grid.querySelectorAll<HTMLButtonElement>('.screen-card')) {
					item.setAttribute('aria-checked', String(item.dataset.sourceId === selectedId));
				}
			};
			card.ondblclick = () => {
				selectedId = src.id;
				appApi.pickScreenSource({
					sourceId: src.id,
					shareAudio: $<HTMLInputElement>('share-audio').checked
				});
			};
			grid.append(card);
		}
	};

	const setFilter = (next: Filter) => {
		filter = next;
		$('filter-all').setAttribute('aria-pressed', String(next === 'all'));
		$('filter-screens').setAttribute('aria-pressed', String(next === 'screen'));
		$('filter-windows').setAttribute('aria-pressed', String(next === 'window'));
		renderGrid();
	};

	$('filter-all').onclick = () => setFilter('all');
	$('filter-screens').onclick = () => setFilter('screen');
	$('filter-windows').onclick = () => setFilter('window');

	renderPayload = (payload: ScreenPickerPayload) => {
		document.title = tr('desktop.screen_title');
		$('screen-intro').textContent = tr('desktop.screen_intro', { system: payload.systemName });
		allSources = payload.sources;
		$('audio-row').hidden = !payload.audioSupported;
		$<HTMLInputElement>('share-audio').checked = false;
		setFilter('all');
	};
	if (queued) renderPayload(queued);

	$('cancel').onclick = () => appApi.pickScreenSource(null);
	$('share').onclick = () => {
		if (!selectedId) return;
		appApi.pickScreenSource({
			sourceId: selectedId,
			shareAudio: $<HTMLInputElement>('share-audio').checked
		});
	};
	document.addEventListener('keydown', (e) => {
		if (e.key === 'Escape') appApi.pickScreenSource(null);
	});
}

void main();
