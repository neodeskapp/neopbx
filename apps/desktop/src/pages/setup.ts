/**
 * The app's first start (type the server's address; it is checked with
 * GET /api/health), its settings, and the page that says the server does
 * not answer. ?mode=first|settings|offline, &address= fills the field and
 * connects at once (an address given with --server at the install).
 */

import { appApi, setUpTexts, type CheckResult } from './app-api.ts';

const $ = <E extends HTMLElement>(id: string) => document.getElementById(id) as E;
const params = new URLSearchParams(location.search);

function say(id: string, text: string, tone: 'ok' | 'error' | '' = ''): void {
	const el = $(id);
	el.textContent = text;
	el.className = `status ${tone}`.trim();
}

const ERROR_KEY: Record<Exclude<CheckResult, { ok: true }>['error'], string> = {
	address: 'apps.err_address',
	unreachable: 'apps.err_unreachable',
	not_neopbx: 'apps.err_not_neopbx'
};

async function main(): Promise<void> {
	const t = await setUpTexts();
	const mode = params.get('mode') ?? 'first';

	const showFirst = () => {
		$('first').hidden = false;
		$('offline').hidden = true;
		$('settings').hidden = true;
		document.title = t('desktop.setup_title');
		$('address').focus();
	};

	const connect = async (address: string) => {
		const input = $<HTMLInputElement>('address');
		const button = $<HTMLButtonElement>('connect');
		input.removeAttribute('aria-invalid');
		say('address-status', t('desktop.setup_checking'));
		button.disabled = true;
		try {
			const r = await appApi.check(address);
			if (!r.ok) {
				input.setAttribute('aria-invalid', 'true');
				say('address-status', t(ERROR_KEY[r.error]), 'error');
				input.focus();
				return;
			}
			say('address-status', t('desktop.setup_connecting', { server: new URL(r.origin).host }), 'ok');
			await appApi.connect(r.origin);
		} finally {
			button.disabled = false;
		}
	};

	$<HTMLFormElement>('server-form').onsubmit = (e) => {
		e.preventDefault();
		void connect($<HTMLInputElement>('address').value);
	};

	if (mode === 'offline') {
		const s = await appApi.settings();
		$('offline').hidden = false;
		$('offline-server').textContent = s.server;
		document.title = t('desktop.offline_title');
		$('retry').onclick = () => void connect(s.server);
		$('offline-change').onclick = showFirst;
		$<HTMLInputElement>('address').value = s.server;
		return;
	}

	if (mode === 'settings') {
		const s = await appApi.settings();
		$('settings').hidden = false;
		document.title = t('desktop.settings_title');
		$('current-server').textContent = s.server;
		$('version').textContent = t('desktop.settings_version', { version: s.version });
		$('hotkey-hint').textContent = t(
			s.selection ? 'desktop.settings_hotkey_hint_select' : 'desktop.settings_hotkey_hint_copy'
		);
		$('change-server').onclick = () => {
			$<HTMLInputElement>('address').value = s.server;
			showFirst();
		};
		const launch = $<HTMLInputElement>('launch');
		const protocols = $<HTMLInputElement>('protocols');
		const hotkey = $<HTMLInputElement>('hotkey');
		launch.checked = s.launchAtLogin;
		protocols.checked = s.protocols;
		hotkey.value = s.hotkey;
		const saved = async (v: Parameters<typeof appApi.saveSettings>[0]) => {
			const r = await appApi.saveSettings(v);
			if (r.ok) say('settings-status', t('desktop.settings_saved'), 'ok');
			else
				say(
					'settings-status',
					t(
						r.error === 'hotkey_taken'
							? 'desktop.settings_hotkey_taken'
							: r.error === 'call_page_invalid'
								? 'desktop.settings_call_page_invalid'
								: 'desktop.settings_hotkey_invalid'
					),
					'error'
				);
			return r;
		};
		const callPage = $<HTMLInputElement>('call-page');
		callPage.value = s.callPage;
		$<HTMLFormElement>('call-page-form').onsubmit = async (e) => {
			e.preventDefault();
			const r = await saved({ callPage: callPage.value });
			if (r.ok && r.callPage !== undefined) callPage.value = r.callPage;
		};
		launch.onchange = () => void saved({ launchAtLogin: launch.checked });
		protocols.onchange = () => void saved({ protocols: protocols.checked });
		$<HTMLFormElement>('hotkey-form').onsubmit = async (e) => {
			e.preventDefault();
			const r = await saved({ hotkey: hotkey.value });
			if (r.ok && r.hotkey !== undefined) hotkey.value = r.hotkey;
		};
		return;
	}

	showFirst();
	const preset = params.get('address');
	if (preset) {
		$<HTMLInputElement>('address').value = preset;
		void connect(preset);
	}
}

void main();
