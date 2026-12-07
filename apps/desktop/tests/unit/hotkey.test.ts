import { describe, expect, it, vi } from 'vitest';
import { canonicalHotkey, registerHotkeys, validateHotkeys, type ShortcutRegistrar } from '../../src/hotkey.ts';

describe('global shortcuts and conflicts', () => {
	it('normalises aliases and modifier order for duplicate checks', () => {
		expect(canonicalHotkey('Ctrl+Shift+d', 'win32')).toBe('Control+Shift+D');
		expect(canonicalHotkey('Shift+Control+D', 'win32')).toBe('Control+Shift+D');
		expect(canonicalHotkey('CommandOrControl+Shift+D', 'win32')).toBe('Control+Shift+D');
		expect(canonicalHotkey('CommandOrControl+Shift+D', 'darwin')).toBe('Command+Shift+D');
		expect(canonicalHotkey('Cmd+Shift+D', 'darwin')).toBe('Command+Shift+D');
		expect(canonicalHotkey('Ctrl+Control+D', 'win32')).toBeNull();
	});

	it('detects duplicate shortcuts across actions and invalid accelerators', () => {
		const dup = validateHotkeys(
			{ dial: 'Ctrl+Shift+D', answer: 'Shift+CommandOrControl+d', hangup: 'Alt+H' },
			'linux'
		);
		expect(dup.ok).toBe(false);
		expect(dup.errors).toEqual({ dial: 'duplicate', answer: 'duplicate' });

		const bad = validateHotkeys({ dial: 'Shift+D', answer: '', hangup: 'Alt+F9' }, 'linux');
		expect(bad.ok).toBe(false);
		expect(bad.errors).toEqual({ dial: 'invalid' });
		expect(bad.hotkeys.hangup).toBe('Alt+F9');
	});

	it('registers valid shortcuts independently and reports OS conflicts', () => {
		const registered = new Map<string, () => void>();
		const registrar: ShortcutRegistrar = {
			unregisterAll: vi.fn(() => registered.clear()),
			register: vi.fn((accel, cb) => {
				if (accel === 'Ctrl+Shift+A') return false;
				registered.set(accel, cb);
				return true;
			})
		};
		const dial = vi.fn();
		const answer = vi.fn();
		const hangup = vi.fn();

		const conflicts = registerHotkeys(
			{ dial: 'Ctrl+Shift+D', answer: 'Ctrl+Shift+A', hangup: 'Ctrl+Shift+H' },
			{ dial, answer, hangup },
			registrar,
			'win32'
		);
		expect(conflicts).toEqual({ answer: 'taken' });
		expect([...registered.keys()]).toEqual(['Ctrl+Shift+D', 'Ctrl+Shift+H']);
		registered.get('Ctrl+Shift+H')?.();
		expect(hangup).toHaveBeenCalledTimes(1);
	});
});
