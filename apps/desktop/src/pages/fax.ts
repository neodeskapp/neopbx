/**
 * The fax window: the printed pages, the number (typed, pasted, or picked
 * from the recent fax numbers and the contacts), the phone system and box
 * to send from when there is a choice, a note for a cover page, Send and
 * Cancel. A printout that arrives while the window is open waits behind
 * this one; the window offers to add its pages to this fax.
 */

import type { FaxNumberSuggestion } from '../fax/fax-client.ts';
import { checkFaxNumber, NUMBER_ERROR_KEY, numberFromPaste } from '../fax/fax-numbers.ts';
import type { FaxSendResult, FaxSystemView, FaxWindowView } from '../fax/fax-view.ts';
import { setUpTexts, type Texts } from './app-api.ts';

interface FaxApi {
	texts(): Promise<Texts>;
	onShow(listener: (v: FaxWindowView) => void): void;
	send(v: { printoutId: string; systemId: string; boxId: string; number: string; cover: string }): Promise<FaxSendResult>;
	cancel(printoutId: string): Promise<unknown>;
	join(systemId: string): Promise<{ ok: boolean; message?: string }>;
	signIn(systemId: string): Promise<unknown>;
	system(systemId: string): Promise<{ system: FaxSystemView; recent: FaxNumberSuggestion[] } | null>;
	contacts(systemId: string, q: string): Promise<FaxNumberSuggestion[]>;
}

const api = (window as unknown as { neopbxFax: FaxApi }).neopbxFax;
const $ = <E extends HTMLElement>(id: string) => document.getElementById(id) as E;

async function main(): Promise<void> {
	let view: FaxWindowView | null = null;
	let render: ((v: FaxWindowView) => void) | null = null;
	api.onShow((v) => {
		view = v;
		render?.(v);
	});
	const tr = await setUpTexts(() => api.texts());
	document.title = tr('desktop.fax_title');

	const number = $<HTMLInputElement>('number');
	const list = $('suggestions');
	const system = $<HTMLSelectElement>('system');
	const box = $<HTMLSelectElement>('box');
	const cover = $<HTMLTextAreaElement>('cover');
	const send = $<HTMLButtonElement>('send');
	number.placeholder = tr('desktop.fax_to_placeholder');
	cover.placeholder = tr('desktop.fax_cover_placeholder');

	let recent: FaxNumberSuggestion[] = [];
	let contacts: FaxNumberSuggestion[] = [];
	let active = -1;
	let printoutId = '';
	let pageSources: string[] = [];
	let openViewer: (i: number) => void = () => {};
	let closeViewer: () => void = () => {};
	let sending = false;

	const current = (): FaxSystemView | undefined => view?.systems.find((s) => s.id === system.value);

	const showError = (where: 'number' | 'form', text: string) => {
		$('number-error').textContent = where === 'number' ? text : '';
		$('error').textContent = where === 'form' ? text : '';
		number.setAttribute('aria-invalid', String(where === 'number' && !!text));
	};

	// ---- suggestions

	const items = (): FaxNumberSuggestion[] => {
		const q = number.value.trim();
		const digits = q.replace(/\D/g, '');
		const fromRecent = recent.filter((r) => !q || (digits && r.number.replace(/\D/g, '').includes(digits)) || r.name.toLowerCase().includes(q.toLowerCase()));
		const seen = new Set(fromRecent.map((r) => r.number));
		return [...fromRecent, ...contacts.filter((c) => !seen.has(c.number))].slice(0, 8);
	};

	const closeList = () => {
		list.hidden = true;
		list.textContent = '';
		number.setAttribute('aria-expanded', 'false');
		number.removeAttribute('aria-activedescendant');
		active = -1;
	};

	const pick = (s: FaxNumberSuggestion) => {
		number.value = s.number;
		closeList();
		showError('number', '');
		cover.focus();
	};

	const drawList = () => {
		const rows = items();
		list.textContent = '';
		if (!rows.length || document.activeElement !== number) {
			closeList();
			return;
		}
		rows.forEach((s, i) => {
			const b = document.createElement('button');
			b.type = 'button';
			b.className = 'option-btn';
			b.id = `suggestion-${i}`;
			b.tabIndex = -1;
			b.setAttribute('role', 'option');
			b.setAttribute('aria-selected', String(i === active));
			const name = document.createElement('span');
			name.textContent = s.name || s.number;
			const num = document.createElement('span');
			num.textContent = s.name ? s.number : '';
			b.append(name, num);
			b.onmousedown = (e) => e.preventDefault();
			b.onclick = () => pick(s);
			list.append(b);
		});
		list.hidden = false;
		number.setAttribute('aria-expanded', 'true');
		if (active >= 0) number.setAttribute('aria-activedescendant', `suggestion-${active}`);
		else number.removeAttribute('aria-activedescendant');
	};

	let searchTimer: ReturnType<typeof setTimeout> | null = null;
	number.addEventListener('input', () => {
		showError('number', '');
		active = -1;
		drawList();
		if (searchTimer) clearTimeout(searchTimer);
		const q = number.value.trim();
		// Letters search the contacts; digits find the recent numbers above
		if (!/[^\d\s+()\-/.]/.test(q) || q.length < 2) {
			contacts = [];
			return;
		}
		searchTimer = setTimeout(() => {
			void api.contacts(system.value, q).then((c) => {
				if (number.value.trim() !== q) return;
				contacts = c;
				drawList();
			});
		}, 250);
	});
	number.addEventListener('focus', drawList);
	number.addEventListener('blur', () => setTimeout(closeList, 100));
	number.addEventListener('paste', (e) => {
		const text = e.clipboardData?.getData('text/plain') ?? '';
		if (!text) return;
		e.preventDefault();
		number.value = numberFromPaste(text);
		number.dispatchEvent(new Event('input'));
	});
	number.addEventListener('keydown', (e) => {
		const rows = items();
		if (e.key === 'ArrowDown' && rows.length) {
			e.preventDefault();
			active = (active + 1) % rows.length;
			drawList();
		} else if (e.key === 'ArrowUp' && rows.length) {
			e.preventDefault();
			active = active <= 0 ? rows.length - 1 : active - 1;
			drawList();
		} else if (e.key === 'Enter' && active >= 0 && rows[active]) {
			e.preventDefault();
			pick(rows[active]!);
		} else if (e.key === 'Escape' && !list.hidden) {
			e.preventDefault();
			e.stopPropagation();
			closeList();
		}
	});

	// ---- systems and boxes

	const drawSystem = () => {
		const s = current();
		box.textContent = '';
		for (const b of s?.boxes ?? []) {
			const o = document.createElement('option');
			o.value = b.id;
			o.textContent = b.fax_number ? `${b.name} (${b.fax_number})` : b.name;
			box.append(o);
		}
		if (view && s?.boxes.some((b) => b.id === view!.boxId)) box.value = view.boxId;
		$('box-field').hidden = (s?.boxes.length ?? 0) < 2;
		const line = $('state-line');
		const text = $('state-text');
		const signIn = $<HTMLButtonElement>('sign-in');
		signIn.hidden = s?.state !== 'signed-out';
		const message =
			s?.state === 'signed-out'
				? tr('desktop.fax_signed_out', { system: s.name })
				: s?.state === 'no-box'
					? tr('desktop.fax_no_box', { system: s.name })
					: s?.state === 'offline'
						? tr('desktop.fax_offline', { system: s.name })
						: '';
		text.textContent = message;
		line.hidden = !message;
		send.disabled = sending || s?.state !== 'ready';
	};

	system.addEventListener('change', () => {
		const id = system.value;
		contacts = [];
		void api.system(id).then((r) => {
			if (!r || !view || system.value !== id) return;
			view = { ...view, systems: view.systems.map((s) => (s.id === id ? r.system : s)) };
			recent = r.recent;
			drawSystem();
		});
		drawSystem();
	});

	render = (v) => {
		const fresh = v.printoutId !== printoutId;
		printoutId = v.printoutId;
		const pages = $('pages');
		pages.textContent = '';
		pages.setAttribute('aria-label', tr('desktop.fax_pages', { count: v.pages.length }));
		pageSources = v.pages;
		if (fresh) closeViewer();
		v.pages.forEach((src, i) => {
			const f = document.createElement('figure');
			const open = document.createElement('button');
			open.type = 'button';
			open.dataset.page = String(i);
			const img = document.createElement('img');
			img.src = src;
			img.loading = 'lazy';
			img.decoding = 'async';
			img.alt = tr('desktop.fax_page_of', { page: i + 1, pages: v.pages.length });
			open.append(img);
			open.onclick = () => openViewer(i);
			const cap = document.createElement('figcaption');
			cap.textContent = String(i + 1);
			f.append(open, cap);
			pages.append(f);
		});
		const count = v.pages.length === 1 ? tr('desktop.fax_one_page') : tr('desktop.fax_pages', { count: v.pages.length });
		$('fax-doc').textContent = v.name ? `${v.name}, ${count}` : count;
		// Printed while the person was away: said before anything is sent
		$('fax-waited').textContent = v.waited ?? '';
		$('fax-waited').hidden = !v.waited;

		const keep = fresh ? v.systemId : system.value || v.systemId;
		system.textContent = '';
		for (const s of v.systems) {
			const o = document.createElement('option');
			o.value = s.id;
			o.textContent = s.name;
			system.append(o);
		}
		system.value = v.systems.some((s) => s.id === keep) ? keep : v.systemId;
		$('system-field').hidden = v.systems.length < 2;
		recent = v.recent;
		drawSystem();

		$('waiting-line').hidden = v.waiting === 0;
		$('waiting-text').textContent = v.waiting === 1 ? tr('desktop.fax_waiting_one') : tr('desktop.fax_waiting_other', { count: v.waiting });

		if (fresh) {
			number.value = '';
			cover.value = '';
			showError('form', '');
			showError('number', '');
			sending = false;
			send.textContent = tr('desktop.fax_send');
			drawSystem();
			number.focus();
		}
	};
	if (view) render(view);

	$('sign-in').onclick = () => void api.signIn(system.value);
	$('join').onclick = () => {
		void api.join(system.value).then((r) => {
			if (!r.ok && r.message) showError('form', r.message);
		});
	};
	$('cancel').onclick = () => void api.cancel(printoutId);
	document.addEventListener('keydown', (e) => {
		if (!$('viewer').hidden) {
			if (e.key === 'Escape') closeViewer();
			else if (e.key === 'ArrowRight' || e.key === 'PageDown') showPage(viewerPage + 1);
			else if (e.key === 'ArrowLeft' || e.key === 'PageUp') showPage(viewerPage - 1);
			else return;
			e.preventDefault();
			return;
		}
		if (e.key === 'Escape' && !sending) void api.cancel(printoutId);
	});

	// The page viewer: one page at the window's size, to read what goes out
	const viewer = $('viewer');
	const viewerImg = $<HTMLImageElement>('viewer-img');
	let viewerPage = 0;
	let opener: HTMLElement | null = null;
	const drawZoom = () => {
		$('viewer-zoom').textContent = viewer.classList.contains('whole') ? tr('desktop.fax_view_width') : tr('desktop.fax_view_whole');
	};
	const showPage = (i: number) => {
		if (i < 0 || i >= pageSources.length) return;
		viewerPage = i;
		viewerImg.src = pageSources[i]!;
		viewerImg.alt = tr('desktop.fax_page_of', { page: i + 1, pages: pageSources.length });
		$('viewer-title').textContent = viewerImg.alt;
		$<HTMLButtonElement>('viewer-previous').disabled = i === 0;
		$<HTMLButtonElement>('viewer-next').disabled = i === pageSources.length - 1;
		$('viewer-page').scrollTo(0, 0);
	};
	const toggleZoom = () => {
		viewer.classList.toggle('whole');
		drawZoom();
	};
	openViewer = (i: number) => {
		opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;
		viewer.classList.remove('whole');
		drawZoom();
		viewer.hidden = false;
		showPage(i);
		$('viewer-close').focus();
	};
	closeViewer = () => {
		if (viewer.hidden) return;
		viewer.hidden = true;
		viewerImg.removeAttribute('src');
		opener?.focus();
	};
	$('viewer-previous').onclick = () => showPage(viewerPage - 1);
	$('viewer-next').onclick = () => showPage(viewerPage + 1);
	$('viewer-zoom').onclick = toggleZoom;
	viewerImg.onclick = toggleZoom;
	$('viewer-close').onclick = () => closeViewer();

	$<HTMLFormElement>('form').addEventListener('submit', (e) => {
		e.preventDefault();
		if (sending || !view) return;
		const checked = checkFaxNumber(number.value);
		if (!checked.ok) {
			showError('number', tr(NUMBER_ERROR_KEY[checked.reason]));
			number.focus();
			return;
		}
		sending = true;
		send.disabled = true;
		send.textContent = tr('desktop.fax_sending');
		showError('form', '');
		void api
			.send({ printoutId, systemId: system.value, boxId: box.value, number: number.value, cover: cover.value })
			.then((r) => {
				if (r.ok) return;
				sending = false;
				send.textContent = tr('desktop.fax_send');
				drawSystem();
				if (r.field === 'number') {
					showError('number', r.message);
					number.focus();
				} else showError('form', r.message);
				if (r.signIn) {
					const s = current();
					if (s && view) {
						view = { ...view, systems: view.systems.map((x) => (x.id === s.id ? { ...x, state: 'signed-out' } : x)) };
						drawSystem();
					}
				}
			});
	});
}

void main();
