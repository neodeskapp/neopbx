/**
 * WebHID device chooser in the Quiet design: lets the person pick a headset
 * or call-control device when a configured phone system calls
 * navigator.hid.requestDevice().
 */

import { appApi, setUpTexts, type HidPickerPayload } from './app-api.ts';

const $ = <E extends HTMLElement>(id: string) => document.getElementById(id) as E;

function hex4(n: number): string {
	return n.toString(16).toUpperCase().padStart(4, '0');
}

async function main(): Promise<void> {
	let selectedId: string | null = null;
	let queued: HidPickerPayload | null = null;
	let render: ((payload: HidPickerPayload) => void) | null = null;

	appApi.onHidDevices((payload) => {
		queued = payload;
		if (render) render(payload);
	});

	const tr = await setUpTexts();

	render = (payload: HidPickerPayload) => {
		document.title = tr('desktop.hid_title');
		$('hid-intro').textContent = tr('desktop.hid_intro', { system: payload.systemName });
		const list = $('hid-list');
		list.textContent = '';
		const empty = $('hid-empty');
		const allow = $<HTMLButtonElement>('allow');

		if (!payload.devices.length) {
			selectedId = null;
			empty.hidden = false;
			allow.disabled = true;
			return;
		}
		empty.hidden = true;
		if (!selectedId || !payload.devices.some((d) => d.deviceId === selectedId)) {
			selectedId = payload.devices[0]!.deviceId;
		}
		allow.disabled = !selectedId;

		for (const dev of payload.devices) {
			const btn = document.createElement('button');
			btn.type = 'button';
			btn.className = 'option-btn';
			btn.setAttribute('role', 'radio');
			btn.setAttribute('aria-checked', String(dev.deviceId === selectedId));
			btn.dataset.deviceId = dev.deviceId;

			const copy = document.createElement('div');
			copy.className = 'list-row-copy';
			const name = document.createElement('strong');
			name.textContent = dev.name || `HID ${hex4(dev.vendorId)}:${hex4(dev.productId)}`;
			const meta = document.createElement('span');
			meta.className = 'num';
			meta.textContent = `${hex4(dev.vendorId)}:${hex4(dev.productId)}`;
			copy.append(name, meta);

			const mark = document.createElement('span');
			mark.className = 'check-mark';
			mark.setAttribute('aria-hidden', 'true');
			mark.textContent = dev.deviceId === selectedId ? '✓' : '';

			btn.append(copy, mark);
			btn.onclick = () => {
				selectedId = dev.deviceId;
				allow.disabled = false;
				for (const item of list.querySelectorAll<HTMLButtonElement>('.option-btn')) {
					const active = item.dataset.deviceId === selectedId;
					item.setAttribute('aria-checked', String(active));
					const cm = item.querySelector('.check-mark');
					if (cm) cm.textContent = active ? '✓' : '';
				}
			};
			list.append(btn);
		}
	};

	if (queued) render(queued);
	$('cancel').onclick = () => appApi.pickHidDevice(null);
	$('allow').onclick = () => appApi.pickHidDevice(selectedId);
	document.addEventListener('keydown', (e) => {
		if (e.key === 'Escape') appApi.pickHidDevice(null);
	});
}

void main();
