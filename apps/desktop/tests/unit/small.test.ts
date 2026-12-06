import path from 'node:path';
import { describe, expect, it } from 'vitest';
import { autostartEntry, autostartFile } from '../../src/autostart.ts';
import { readHotkey } from '../../src/hotkey.ts';
import { trayStatus } from '../../src/tray-model.ts';
import { strings } from '../../sources.ts';

describe('the shortcut', () => {
	it('needs a modifier and one key', () => {
		expect(readHotkey('CommandOrControl+Shift+D')).toBe('CommandOrControl+Shift+D');
		expect(readHotkey('ctrl+shift+d')).toBeNull();
		expect(readHotkey('Ctrl+Alt+d')).toBe('Ctrl+Alt+D');
		expect(readHotkey('Alt+F9')).toBe('Alt+F9');
		expect(readHotkey('D')).toBeNull();
		expect(readHotkey('Shift+D')).toBeNull();
		expect(readHotkey('Ctrl+Ctrl+D')).toBeNull();
		expect(readHotkey('Ctrl+Hyper+D')).toBeNull();
	});
});

describe('starting at sign-in on Linux', () => {
	it('writes an XDG autostart entry that starts the app in the tray', () => {
		expect(autostartFile({}, '/home/ben')).toBe(
			path.join('/home/ben', '.config', 'autostart', 'neopbx.desktop')
		);
		expect(autostartFile({ XDG_CONFIG_HOME: '/srv/cfg' }, '/home/ben')).toBe(
			path.join('/srv/cfg', 'autostart', 'neopbx.desktop')
		);
		expect(autostartFile({ XDG_CONFIG_HOME: 'relative' }, '/home/ben')).toBe(
			path.join('/home/ben', '.config', 'autostart', 'neopbx.desktop')
		);
		const entry = autostartEntry('/home/ben/Apps/NeoPBX 1.AppImage');
		expect(entry).toContain('Exec="/home/ben/Apps/NeoPBX 1.AppImage" --hidden\n');
		expect(entry.startsWith('[Desktop Entry]\nType=Application\n')).toBe(true);
	});
});

describe('the tray', () => {
	it('says what the phone does', () => {
		expect(trayStatus(null)).toBe('offline');
		expect(trayStatus({ registration: 'registered', in_call: false, ringing: [] })).toBe('ready');
		expect(trayStatus({ registration: 'reconnecting', in_call: false, ringing: [] })).toBe('connecting');
		expect(trayStatus({ registration: 'registered', in_call: true, ringing: [] })).toBe('in_call');
		expect(
			trayStatus({
				registration: 'registered',
				in_call: true,
				ringing: [{ call_id: 'a', number: '1', name: '' }]
			})
		).toBe('ringing');
		expect(trayStatus({ registration: 'failed', in_call: false, ringing: [] })).toBe('offline');
	});
});

describe('the texts', () => {
	it('come from the server’s 26 language files, every key in every language', () => {
		const all = strings();
		expect(Object.keys(all)).toHaveLength(26);
		const keys = Object.keys(all.en!).sort();
		expect(keys).toContain('desktop.incoming_answer');
		expect(keys).toContain('apps.err_not_neopbx');
		for (const [lang, texts] of Object.entries(all)) expect(Object.keys(texts).sort(), lang).toEqual(keys);
	});
});
