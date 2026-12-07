/**
 * Shown inside a phone system's window when that server cannot be reached or
 * fails TLS certificate validation. Counts down the next automatic retry with
 * backoff and never offers a certificate click-through.
 */

import { retrySecondsRemaining } from '../backoff.ts';
import { offlineApi, setUpTexts, type OfflineInfoPayload } from './app-api.ts';

const $ = <E extends HTMLElement>(id: string) => document.getElementById(id) as E;

async function main(): Promise<void> {
	const tr = await setUpTexts(() => offlineApi.texts());
	let latest: OfflineInfoPayload | null = null;

	const render = (info: OfflineInfoPayload) => {
		latest = info;
		$('system-name').textContent = info.systemName || 'NeoPBX';
		$('offline-host').textContent = info.host;
		if (info.certError) {
			$('offline-heading').textContent = tr('desktop.offline_cert_title');
			$('offline-body').hidden = true;
			$('cert-warning').hidden = false;
			document.title = tr('desktop.offline_cert_title');
		} else {
			$('offline-heading').textContent = tr('desktop.offline_title');
			$('offline-body').hidden = false;
			$('cert-warning').hidden = true;
			document.title = tr('desktop.offline_title');
		}
		updateCountdown();
	};

	const updateCountdown = () => {
		if (!latest) return;
		const status = $('retry-status');
		const button = $<HTMLButtonElement>('retry-now');
		if (latest.checking) {
			status.textContent = tr('desktop.offline_checking');
			button.disabled = true;
			return;
		}
		button.disabled = false;
		const secs = retrySecondsRemaining(latest.nextRetryAt, Date.now());
		status.textContent = secs > 0 ? tr('desktop.offline_retrying', { seconds: secs }) : '';
	};

	offlineApi.onInfo(render);
	render(await offlineApi.info());
	setInterval(updateCountdown, 500);

	$('retry-now').onclick = async () => {
		$<HTMLButtonElement>('retry-now').disabled = true;
		$('retry-status').textContent = tr('desktop.offline_checking');
		await offlineApi.retryNow();
	};
	$('open-settings').onclick = () => offlineApi.openSettings();
}

void main();
