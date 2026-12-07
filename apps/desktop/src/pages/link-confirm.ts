/**
 * Confirmation dialog for incoming tel:, callto: and sip: links.
 * Never places a call automatically: the person confirms with Call, puts the
 * number into the dial pad, or cancels (Escape). When several phone systems
 * exist, lets the person pick which system to use.
 */

import { appApi, setUpTexts, type LinkPromptPayload } from './app-api.ts';

const $ = <E extends HTMLElement>(id: string) => document.getElementById(id) as E;

async function main(): Promise<void> {
	let currentPromptId = '';
	let selectedSystemId = '';
	let hasRenderedOnce = false;
	let armTimer: ReturnType<typeof setTimeout> | null = null;
	let queued: LinkPromptPayload | null = null;
	let renderPrompt: ((payload: LinkPromptPayload) => void) | null = null;

	// Subscribe before awaiting texts so the payload sent on did-finish-load is never missed
	appApi.onLinkPrompt((payload) => {
		queued = payload;
		if (renderPrompt) renderPrompt(payload);
	});

	const tr = await setUpTexts();

	const renderSystems = (payload: LinkPromptPayload) => {
		const container = $('system-picker');
		const list = $('system-options');
		list.textContent = '';
		selectedSystemId = payload.targetSystemId;
		if (payload.systems.length <= 1) {
			container.hidden = true;
			return;
		}
		container.hidden = false;
		for (const sys of payload.systems) {
			const btn = document.createElement('button');
			btn.type = 'button';
			btn.className = 'option-btn';
			btn.setAttribute('role', 'radio');
			btn.setAttribute('aria-checked', String(sys.id === selectedSystemId));
			btn.dataset.systemId = sys.id;
			const label = document.createElement('span');
			label.textContent = sys.name;
			const mark = document.createElement('span');
			mark.className = 'check-mark';
			mark.setAttribute('aria-hidden', 'true');
			mark.textContent = sys.id === selectedSystemId ? '✓' : '';
			btn.append(label, mark);
			btn.onclick = () => {
				selectedSystemId = sys.id;
				for (const item of list.querySelectorAll<HTMLButtonElement>('.option-btn')) {
					const active = item.dataset.systemId === selectedSystemId;
					item.setAttribute('aria-checked', String(active));
					const cm = item.querySelector('.check-mark');
					if (cm) cm.textContent = active ? '✓' : '';
				}
			};
			list.append(btn);
		}
	};

	renderPrompt = (payload) => {
		const replaced = hasRenderedOnce && payload.promptId !== currentPromptId;
		hasRenderedOnce = true;
		currentPromptId = payload.promptId;
		document.title = tr('desktop.link_title');
		$('link-from').textContent = tr('desktop.link_from', { scheme: `${payload.scheme}:` });
		$('link-number').textContent = payload.formatted || payload.number;
		$('emergency-warning').hidden = !payload.emergency;
		$<HTMLInputElement>('remember-default').checked = false;
		renderSystems(payload);
		const callBtn = $<HTMLButtonElement>('call');
		const prefillBtn = $<HTMLButtonElement>('prefill');
		if (armTimer) {
			clearTimeout(armTimer);
			armTimer = null;
		}
		if (replaced) {
			// Guard against a second link swapping the number right under a click
			callBtn.disabled = true;
			prefillBtn.disabled = true;
			armTimer = setTimeout(() => {
				callBtn.disabled = false;
				prefillBtn.disabled = false;
				armTimer = null;
			}, 400);
		} else {
			callBtn.disabled = false;
			prefillBtn.disabled = false;
		}
		// Emergency calls focus Cancel first so Enter cannot confirm accidentally
		(payload.emergency || replaced ? $('cancel') : prefillBtn).focus();
	};
	if (queued) renderPrompt(queued);

	const send = (action: 'call' | 'prefill' | 'cancel') => {
		if (!currentPromptId) return;
		appApi.linkDecision({
			promptId: currentPromptId,
			action,
			systemId: selectedSystemId,
			rememberDefault: $<HTMLInputElement>('remember-default').checked
		});
	};

	$('cancel').onclick = () => send('cancel');
	$('prefill').onclick = () => send('prefill');
	$('call').onclick = () => send('call');
	document.addEventListener('keydown', (e) => {
		if (e.key === 'Escape') send('cancel');
	});
}

void main();
